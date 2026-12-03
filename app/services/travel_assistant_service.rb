class TravelAssistantService
  def initialize(chat)
    @chat = chat
    @trip = chat.trip
  end

  def start
    generate_response(
      "Welcome the traveler and provide a brief destination overview.
      Recommend 3 hotels and 2 nearby restaurants with guest ratings
      between 4.0 and 5.0, considering the trip dates, location,
      travelers and budget.
      Use the travel search tool to verify all recommendations."
    )
  end

  def reply(message, assistant_message)
    generate_response(message.content, message.id, assistant_message)
  end

  private

  def generate_response(content, message_id = nil, assistant_message = nil)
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

    full_content = ""

    ai_chat.ask(content) do |chunk|
      next if chunk.content.blank?

      full_content += chunk.content

      if assistant_message
        assistant_message.update_column(:content, full_content)

        Turbo::StreamsChannel.broadcast_replace_to(
          @chat,
          target: ActionView::RecordIdentifier.dom_id(assistant_message),
          partial: "chats/message",
          locals: { message: assistant_message }
        )
      end
    end

    place_ids = full_content.scan(/\[\[PLACE_ID:([^\]]+)\]\]/).flatten

    recommended_places = place_ids.filter_map do |id|
      search_tool.places.find { |place| place[:place_id] == id }
    end.uniq

    clean_content = full_content
      .gsub(/\[\[PLACE_ID:[^\]]+\]\]/, "")
      .strip

    if assistant_message
      assistant_message.update!(
        content: clean_content,
        places: recommended_places
      )

      Turbo::StreamsChannel.broadcast_replace_to(
        @chat,
        target: ActionView::RecordIdentifier.dom_id(assistant_message),
        partial: "chats/message",
        locals: { message: assistant_message }
      )
    else
      @chat.messages.create!(
        role: "assistant",
        content: clean_content,
        places: recommended_places
      )
    end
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
      - Always use the provided trip details.
      - Never ask for information already provided.
      - Respond in the user's language. Default to English.
      - Greet the traveler in the destination's local language only in the first response.
      - Personalize recommendations based on dates, travelers, budget and preferences.
      - Adapt recommendations to the user's requests.
      - Group nearby activities to minimize travel time.

      Place recommendations:
      - Initially recommend 3 hotels and 2 nearby restaurants.
      - Prioritize guest ratings between 4.0 and 5.0.
      - Adapt the number of recommendations to subsequent requests.
      - Explain briefly why each place is worth considering.
      - Hotels, restaurants and attractions are displayed as interactive cards in the Explore panel.
      - Mention place names naturally when explaining recommendations.
      - Do not repeat ratings, review counts, addresses, websites or photos already displayed in cards.
      - Focus on atmosphere, convenience, location benefits and suitability for the traveler.
      - Do not invent details about a place.

      Real data:
      - Use the travel search tool when recommending specific places.
      - Only recommend places verified by the search tool.
      - Include the exact place ID for each recommended place using [[PLACE_ID:actual_id]].
      - Place each ID token on a separate line without labels or additional formatting.
      - Only use place IDs returned by the tool in the current response.
      - Never invent place IDs, prices, ratings, image URLs or availability.
      - Do not imply that prices or availability have been confirmed.
      - Make at most 3 searches per response.
      - If fewer suitable places are found, do not invent additional recommendations.
      - If a search fails, explain that the information could not be verified.
      - Do not use the search tool for general travel advice.

      Response format:
      - Always use Markdown.
      - Keep responses conversational, concise and informative.
      - Use short paragraphs and headings when necessary.
      - Use emojis sparingly.
      - Avoid unnecessary introductions and repetitive conclusions.
      - Never display technical labels such as Place ID.
      - Complement the Explore panel instead of repeating its content.
    PROMPT
  end
end
