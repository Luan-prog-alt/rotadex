class ChatsController < ApplicationController
  def create
    @trip = current_user.trips.find(params[:trip_id])
    @chat = @trip.chats.new(title: "New chat")

    if @chat.save
      redirect_to trip_path(@trip), notice: "Chat created."
    else
      redirect_to trip_path(@trip), alert: "Could not create the chat."
    end
  end
end
