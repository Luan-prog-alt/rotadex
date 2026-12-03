class DestinationImageJob < ApplicationJob
  queue_as :default

  def perform(trip_id)
    trip = Trip.find_by(id: trip_id)

    return unless trip
    return if trip.cover_image_url.present?

    image_url = DestinationImageService.call(trip.destination)

    if image_url.present?
      trip.update!(cover_image_url: image_url)
    end
  end
end
