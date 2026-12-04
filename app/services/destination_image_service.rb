class DestinationImageService
  class TemporaryError < StandardError; end

  def self.call(destination)
    client = SerpApi::Client.new(
      engine: "google_images",
      api_key: ENV.fetch("SERPAPI_API_KEY", nil)
    )

    results = client.search(
      q: "#{destination} iconic landmark travel photography",
      hl: "en"
    )

    if results[:error].present?
      Rails.logger.warn("Destination image error: #{results[:error]}")

      if temporary_error?(results[:error])
        raise TemporaryError, results[:error]
      end

      return nil
    end

    image = results[:images_results]&.first

    image&.dig(:thumbnail)

  rescue TemporaryError
    raise

  rescue StandardError => e
    Rails.logger.warn("DestinationImageService: #{e.message}")

    if temporary_error?(e.message)
      raise TemporaryError, e.message
    end

    nil
  end

  def self.temporary_error?(message)
    message.to_s.match?(
      /\b(500|502|503|504)\b|timeout|timed out|temporarily unavailable|try again later/i
    )
  end
end
