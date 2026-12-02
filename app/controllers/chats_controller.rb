class ChatsController < ApplicationController
  def show
    @chat = current_user.chats.find(params[:id])
    @messages = @chat.messages.order(:created_at)
    @message = Message.new
  end

  def create
    @trip = current_user.trips.find(params[:trip_id])
    @chat = @trip.chats.new(title: "#{@trip.destination} - Chat #{@trip.chats.count + 1}")

    if @chat.save
      redirect_to chat_path(@chat), notice: "Chat created."
    else
      redirect_to trip_path(@trip), alert: "Could not create the chat."
    end
  end
end
