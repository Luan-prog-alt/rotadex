require "net/http"
require "json"

class TravelSearchService
  def self.call(query)
    client = SerpApi::Client.new(engine: "google_maps", api_key: ENV["SERPAPI_API_KEY"])
    results = client.search(type: "search", q: query, hl: "en")
    places = results[:local_results] || []

    places.first(5).map do |place|
      {
        name: place[:title],
        type: place[:type],
        rating: place[:rating],
        reviews: place[:reviews],
        address: place[:address],
        website: place[:website]
      }
    end
  end
end
