class RefreshHotelPricesJob < ApplicationJob
  queue_as :default

  def perform(trip_id)
    trip = Trip.find_by(id: trip_id)

    return unless trip
    return unless trip.dates_defined?
    return unless trip.travelers.present?
    return unless trip.currency.present?
    return if trip.start_date < Date.current
    return if trip.end_date <= trip.start_date

    trip.saved_places.where(category: "hotel").find_each do |place|
      refresh_price(place)
    end
  end

  private

  def refresh_price(place)
    return if place.price_source == "Manual estimate"

    trip = place.trip

    original_details = pricing_context(trip)

    pricing = PlacePricingService.new(place).call

    trip.with_lock do
      next unless pricing_context(trip) == original_details

      current_place = trip.saved_places.find_by(id: place.id)

      next unless current_place

      current_place.with_lock do
        next if current_place.price_source == "Manual estimate"

        if pricing.present?
          current_place.update!(pricing)
        end
      end
    end

  rescue StandardError => e
    Rails.logger.warn(
      "RefreshHotelPricesJob failed for SavedPlace ##{place.id}: " \
      "#{e.class}: #{e.message}"
    )
  end

  def pricing_context(trip)
    [
      trip.start_date,
      trip.end_date,
      trip.travelers,
      trip.currency
    ]
  end
end
