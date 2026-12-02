class TripsController < ApplicationController
  before_action :authenticate_user!

  def index
    @trips = current_user.trips
  end

  def show
    @trip = current_user.trips.find(params[:id])
    @chat = @trip.chats.order(:created_at).first

    return unless @chat

    redirect_to chat_path(@chat)
  end

  def new
    @trip = Trip.new
  end

  def create
    @trip = current_user.trips.build(trip_params)

    if @trip.save
      @chat = @trip.chats.create!(title: @trip.destination)

      TravelAssistantService.new(@chat).start

      redirect_to chat_path(@chat)
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def trip_params
    params.require(:trip).permit(
      :destination,
      :start_date,
      :end_date,
      :travelers,
      :budget,
      :currency
    )
  end
end
