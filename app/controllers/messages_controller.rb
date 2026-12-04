class MessagesController < ApplicationController
  before_action :authenticate_user!

  def create
    @chat = current_user.chats.find(params[:chat_id])

    if @chat.messages.where(role: "user").count >= 10
      redirect_to chat_path(@chat),
                  alert: "You have reached the 10-message limit.",
                  status: :see_other
      return
    end

    @message = @chat.messages.new(message_params)
    @message.role = "user"

    if @message.save
      Turbo::StreamsChannel.broadcast_remove_to(
        @chat,
        target: "chat_empty_state"
      )

      Turbo::StreamsChannel.broadcast_append_to(
        @chat,
        target: "chat_message_list",
        partial: "chats/message",
        locals: { message: @message }
      )

      @assistant_message = @chat.messages.create!(
        role: "assistant",
        content: ""
      )

      Turbo::StreamsChannel.broadcast_append_to(
        @chat,
        target: "chat_message_list",
        partial: "chats/message",
        locals: { message: @assistant_message }
      )

      TravelAssistantService.new(@chat).reply(
        @message,
        @assistant_message
      )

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
        format.html do
          redirect_to chat_path(@chat),
                      alert: "Message can't be blank.",
                      status: :see_other
        end

        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "new_message_container",
            partial: "chats/form",
            locals: { chat: @chat, message: @message }
          ), status: :unprocessable_entity
        end
      end
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
