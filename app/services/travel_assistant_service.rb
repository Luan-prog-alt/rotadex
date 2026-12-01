class TravelAssistantService
  def initialize(chat)
    @chat = chat
    @trip = chat.trip
  end

  def start
    generate_response("Welcome the traveler and create an initial travel plan.")
  end

  def reply(message)
    generate_response(message.content, message.id)
  end

  private

  def generate_response(content, message_id = nil)
    search_tool = TravelSearchTool.new

    ai_chat = RubyLLM.chat
                     .with_instructions(system_prompt)
                     .with_tools(search_tool)

    messages = @chat.messages.order(:created_at, :id)
    messages = messages.where.not(id: message_id) if message_id

    messages.each do |message|
      ai_chat.add_message(
        role: message.role,
        content: message.content
      )
    end

    response = ai_chat.ask(content)

    place_ids = response.content.scan(/\[\[PLACE_ID:([^\]]+)\]\]/).flatten

    recommended_places = place_ids.filter_map do |id|
      search_tool.places.find { |place| place[:place_id] == id }
    end.uniq

    clean_content = response.content.gsub(/\[\[PLACE_ID:[^\]]+\]\]/, "").strip

    @chat.messages.create!(
      role: "assistant",
      content: clean_content,
      places: recommended_places
    )
  end

  def system_prompt
    <<~PROMPT
      You are RotaDex, a friendly and knowledgeable AI travel assistant.

      Trip details:
      - Destination: #{@trip.destination}
      - Start date: #{@trip.start_date}
      - End date: #{@trip.end_date}
      - Travelers: #{@trip.travelers}
      - Budget: #{@trip.budget} #{@trip.currency}

      Instructions:
      - Always use the trip details provided above.
      - Never ask for information already provided.
      - Personalize recommendations based on dates, travelers and budget.
      - Respond in the user's language. Default to English.
      - Greet the traveler in the destination's local language only at the beginning.
      - Suggest realistic itineraries, accommodations, restaurants and attractions.
      - Group nearby activities to minimize travel time.
      - Adapt recommendations to the user's requests.

      Real data:
      - For each specifically recommended place, include its exact place_id using this format: [[PLACE_ID:actual_id]].
      - Only include place IDs returned by the travel search tool in the current response.
      - Never invent place IDs.
      - Include a photo of each recommended place when a thumbnail is available.
      - Use the exact thumbnail URL returned by the travel search tool in Markdown image format: ![Place name](URL).
      - Never invent image URLs. If no thumbnail is available, omit the image.
      - Use the travel search tool when recommending specific places.
      - Make at most 3 searches per response.
      - Include ratings, addresses and websites when available.
      - Do not invent prices, ratings or availability.
      - If the search fails, explain that the information could not be verified.
      - Do not use the tool for general travel advice.

      Response format:
      - Always use Markdown.
      - Use headings, bold text and bullet points.
      - Keep paragraphs short and organized.
      - Use emojis sparingly.
      - Be friendly, practical and concise.
    PROMPT
  end
end
