class TripsController < ApplicationController
  before_action :authenticate_user!

  def index
    @trips = current_user.trips
  end

  def show
    @trip = current_user.trips.find(params[:id])
  end

  def new
    @trip = Trip.new(
      destination: params[:destination]
    )

    duration = params[:duration].to_i
    @suggested_duration = duration if duration.between?(1, 30)
  end

  def create
    @trip = current_user.trips.build(trip_params)

    if @trip.save(context: :complete_trip)
      DestinationImageJob.perform_later(@trip.id)

      @chat = @trip.chats.create!(title: @trip.destination)

      TravelAssistantService.new(@chat).start

      redirect_to chat_path(@chat)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @trip = current_user.trips.find(params[:id])

    if @trip.destroy
      redirect_to trips_path,
                  notice: "Trip deleted successfully.",
                  status: :see_other
    else
      redirect_to trips_path,
                  alert: "Could not delete the trip.",
                  status: :see_other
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
