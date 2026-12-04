class MessagesController < ApplicationController
  before_action :authenticate_user!

  def create
    @chat = current_user.chats.find(params[:chat_id])

    if @chat.messages.where(role: "user").count >= 3
      redirect_to chat_path(@chat),
                  alert: "You have reached the 3-message limit.",
                  status: :see_other
      return
    end

    @message = @chat.messages.new(message_params)
    @message.role = "user"

    if @message.save
      # Show the user's message immediately
      Turbo::StreamsChannel.broadcast_append_to(
        @chat,
        target: "messages",
        partial: "chats/message",
        locals: { message: @message }
      )

      # Create an empty assistant message that will be filled progressively
      @assistant_message = @chat.messages.create(
        role: "assistant",
        content: ""
      )

      Turbo::StreamsChannel.broadcast_append_to(
        @chat,
        target: "messages",
        partial: "chats/message",
        locals: { message: @assistant_message }
      )

      TravelAssistantService.new(@chat).reply(@message, @assistant_message)

      begin
        TripMemoryWriter.new(@chat).call
      rescue StandardError => e
        Rails.logger.error("Trip memory extraction failed: #{e.message}")
      end

      respond_to do |format|
        format.html { redirect_to chat_path(@chat) }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to chat_path(@chat), alert: "Message can't be blank." }
        format.turbo_stream { redirect_to chat_path(@chat), alert: "Message can't be blank." }
      end
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
