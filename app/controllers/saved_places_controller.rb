class SavedPlacesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_trip

  def index
    @saved_places = @trip.saved_places.order(created_at: :desc)
  end

  def create
    place = @trip.recommended_places.find do |recommendation|
      recommendation["place_id"].present? &&
        recommendation["place_id"] == params[:place_id]
    end

    unless place
      redirect_back fallback_location: trip_path(@trip),
                    alert: "Place not found.",
                    status: :see_other
      return
    end

    @saved_place = @trip.saved_places.find_or_initialize_by(
      place_id: place["place_id"]
    )

    @saved_place.assign_attributes(
      place.slice(
        "name",
        "category",
        "address",
        "rating",
        "reviews",
        "website",
        "thumbnail",
        "latitude",
        "longitude"
      )
    )

    if @saved_place.save
      fetch_place_pricing(@saved_place)

      if recommendation_stream?
        render_save_button(place)
      else
        redirect_back fallback_location: trip_path(@trip),
                      notice: "Place saved successfully.",
                      status: :see_other
      end
    else
      redirect_back fallback_location: trip_path(@trip),
                    alert: "Could not save this place.",
                    status: :see_other
    end
  end

  def update
    @saved_place = @trip.saved_places.find(params[:id])
    unless @trip.budget_defined?
      redirect_to trip_saved_places_path(@trip),
                  alert: "Define your trip budget first.",
                  status: :see_other
      return
    end
    @saved_place.assign_attributes(saved_place_params)

    if @saved_place.estimated_cost_changed?
      @saved_place.price_source =
        @saved_place.estimated_cost.present? ? "Manual estimate" : nil

      @saved_place.price_source_url = nil
      @saved_place.price_checked_at = nil
      @saved_place.price_details = {}
    end

    if @saved_place.save
      @saved_places = @trip.saved_places.order(created_at: :desc)

      respond_to do |format|
        format.turbo_stream

        format.html do
          redirect_to trip_saved_places_path(@trip),
                      notice: "Budget updated.",
                      status: :see_other
        end
      end
    else
      redirect_to trip_saved_places_path(@trip),
                  alert: @saved_place.errors.full_messages.to_sentence,
                  status: :see_other
    end
  end

  def destroy
    @saved_place = @trip.saved_places.find(params[:id])

    place = {
      "place_id" => @saved_place.place_id,
      "name" => @saved_place.name
    }

    if @saved_place.destroy
      if recommendation_stream?
        render_save_button(place)

      elsif params[:source] == "saved_places" &&
            request.format.turbo_stream?

        @saved_places = @trip.saved_places.order(created_at: :desc)

        render :destroy, formats: [:turbo_stream]

      else
        redirect_back fallback_location: trip_saved_places_path(@trip),
                      notice: "Place removed from saved places.",
                      status: :see_other
      end
    else
      redirect_back fallback_location: trip_saved_places_path(@trip),
                    alert: "Could not remove this place.",
                    status: :see_other
    end
  end

  private

  def set_trip
    @trip = current_user.trips.find(params[:trip_id])
  end

  def saved_place_params
    params.require(:saved_place).permit(
      :estimated_cost,
      :included_in_budget
    )
  end

  def recommendation_stream?
    params[:source] == "recommendations" &&
      request.format.turbo_stream?
  end

  def render_save_button(place)
    render turbo_stream: turbo_stream.replace(
      "save_place_#{@trip.id}_#{place['place_id']}",
      partial: "chats/save_place_button",
      locals: {
        trip: @trip,
        place: place
      }
    )
  end

  def fetch_place_pricing(saved_place)
    return unless saved_place.category == "hotel"
    return if saved_place.estimated_cost.present?
    return if saved_place.price_checked_at.present?

    pricing = PlacePricingService.new(saved_place).call

    saved_place.update!(pricing) if pricing.present?
  rescue StandardError => e
    Rails.logger.warn(
      "Place pricing failed for SavedPlace ##{saved_place.id}: " \
      "#{e.class}: #{e.message}"
    )

    Rails.logger.warn(e.backtrace.first(10).join("\n"))
  end
end
