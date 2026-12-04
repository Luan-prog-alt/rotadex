class FlightsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_trip

  def index
    @from = params[:from].to_s.strip.upcase
    @to = params[:to].to_s.strip.upcase

    @flight_search_ready =
      @trip.dates_defined? &&
      @trip.travelers.present? &&
      @trip.currency.present?

    @searched =
      @flight_search_ready &&
      @from.present? &&
      @to.present?

    @invalid_airport_codes =
      @searched &&
      (
        ![@from, @to].all? { |code| code.match?(/\A[A-Z]{3}\z/) } ||
        @from == @to
      )

    @flights =
      if @searched && !@invalid_airport_codes
        FlightSearchService.call(@trip, from: @from, to: @to)
      else
        []
      end
  end

  def create
    saved_place = @trip.saved_places.find_or_initialize_by(
      place_id: flight_params[:place_id]
    )

    saved_place.assign_attributes(
      name: flight_params[:name],
      category: "flight",
      address: flight_params[:details],
      website: flight_params[:link],
      thumbnail: flight_params[:thumbnail],
      estimated_cost: flight_params[:price],
      price_source: "Google Flights",
      price_source_url: flight_params[:link],
      price_checked_at: Time.current,
      included_in_budget: true
    )

    if saved_place.save
      redirect_to trip_saved_places_path(@trip),
                  notice: "Flight added to your plan.",
                  status: :see_other
    else
      redirect_back fallback_location: trip_flights_path(@trip),
                    alert: saved_place.errors.full_messages.to_sentence,
                    status: :see_other
    end
  end

  private

  def set_trip
    @trip = current_user.trips.find(params[:trip_id])
  end

  def flight_params
    params.require(:flight).permit(
      :place_id, :name, :details, :price, :thumbnail, :link
    )
  end
end
