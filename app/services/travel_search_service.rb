require "net/http"
require "json"

class TravelSearchService
  def self.call(query)
    client = SerpApi::Client.new(
      engine: "google_maps",
      api_key: ENV.fetch("SERPAPI_API_KEY", nil)
    )

    results = client.search(
      type: "search",
      q: query,
      hl: "en"
    )

    if results[:error].present?
      Rails.logger.warn("SerpApi search error: #{results[:error]}")
      return []
    end

    places = results[:local_results] || []

    if places.empty? && results[:place_results].present?
      places = [results[:place_results]]
    end

    places.first(5).map do |place|
      {
        place_id: place[:place_id],
        name: place[:title],
        type: place[:type],
        rating: place[:rating],
        reviews: place[:reviews],
        address: place[:address],
        website: place[:website],
        thumbnail: place[:thumbnail],
        latitude: place.dig(:gps_coordinates, :latitude),
        longitude: place.dig(:gps_coordinates, :longitude)
      }
    end
  end
end
