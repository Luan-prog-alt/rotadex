class MessagesController < ApplicationController
  def create
    @chat = current_user.chats.find(params[:chat_id])
    @message = @chat.messages.new(message_params)
    @message.role = "user"

    if @message.save
      response = RubyLLM.chat.with_instructions(system_prompt).with_tools(TravelSearchTool).ask(@message.content)
      @chat.messages.create(role: "assistant", content: response.content)
      redirect_to chat_path(@chat)
    else
      redirect_to chat_path(@chat), alert: "Message can't be blank."
    end
  end

  private

  def system_prompt
  trip = @chat.trip

    <<~PROMPT
      You are RotaDex, a friendly and knowledgeable AI travel assistant.

    Trip details:
    - Destination: #{trip.destination}
    - Start date: #{trip.start_date}
    - End date: #{trip.end_date}
    - Travelers: #{trip.travelers}
    - Budget: #{trip.budget} #{trip.currency}

    Instructions:
    - Always use the trip details provided above.
    - Never ask for information already provided.
    - Personalize recommendations based on dates, travelers and budget.
    - Respond in the user's language.
    - Start the conversation with a greeting in the destination's local language.
    - Suggest realistic itineraries, accommodations, restaurants and attractions.
    - Group nearby activities to minimize travel time.
    - Adapt recommendations to the user's requests.

    Real data:
    - Use the travel search tool when recommending specific places.
    - Make at most 3 searches per response.
    - Include ratings, addresses and websites when available.
    - Do not invent prices, ratings or availability.
    - If the search fails, clearly explain that the information could not be verified.
    - Do not use the tool for general travel advice.

    Response format:
    - Always use Markdown.
    - Use headings, bold text and bullet points.
    - Keep paragraphs short and organized.
    - Use emojis sparingly.
    - Be friendly, practical and concise.
    PROMPT
  end

  def message_params
    params.require(:message).permit(:content)
  end
end
