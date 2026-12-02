class TravelSearchTool < RubyLLM::Tool
  description "Searches Google Maps for real hotels, restaurants and attractions. " \
              "Returns up to 5 places with IDs, names, ratings, addresses, websites, photos and coordinates."

  parameter :query, description: "What to search for, including the city, e.g. 'budget hotels in Lisbon'"

  attr_reader :places

  def initialize
    super
    @places = []
  end

  def execute(query:)
    results = TravelSearchService.call(query)

    @places.concat(results)
    @places.uniq! { |place| place[:place_id] || place[:name] }

    results
  rescue StandardError
    { error: "The place search is unavailable right now. Answer without it." }
  end
end
