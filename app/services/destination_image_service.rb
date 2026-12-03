class DestinationImageService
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
      return nil
    end

    image = results[:images_results]&.first

    image&.dig(:thumbnail)
  rescue StandardError => e
    Rails.logger.warn("DestinationImageService: #{e.message}")
    nil
  end
end
