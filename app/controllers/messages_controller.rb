class MessagesController < ApplicationController
  before_action :authenticate_user!

  def create
    @chat = current_user.chats.find(params[:chat_id])
    @message = @chat.messages.new(message_params)
    @message.role = "user"

    if @message.save
      TravelAssistantService.new(@chat).reply(@message)
      redirect_to chat_path(@chat)
    else
      redirect_to chat_path(@chat), alert: "Message can't be blank."
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
