class TravelSearchTool < RubyLLM::Tool
  description "Searches Google Maps for real hotels, restaurants and attractions. " \
              "Returns up to 5 places with name, type, rating, reviews, address and website."

  parameter :query, description: "What to search for, including the city, e.g. 'budget hotels in Lisbon'"

  def execute(query:)
    TravelSearchService.call(query)
  rescue StandardError
    { error: "The place search is unavailable right now. Answer without it." }
  end
end
