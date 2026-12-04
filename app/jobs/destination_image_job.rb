class DestinationImageJob < ApplicationJob
  queue_as :default

  retry_on DestinationImageService::TemporaryError,
           wait: 30.seconds,
           attempts: 3 do |job, error|

    Rails.logger.warn(
      "DestinationImageJob failed after 3 attempts " \
      "for Trip ##{job.arguments.first}: #{error.message}"
    )
  end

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
