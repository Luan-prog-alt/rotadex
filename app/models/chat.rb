class Chat < ApplicationRecord
  belongs_to :trip
  has_many :messages, dependent: :destroy

  def cover_image
    places = messages
      .where(role: "assistant")
      .order(created_at: :desc, id: :desc)
      .pluck(:places)
      .compact
      .flatten

    place = places.find { |place| place["thumbnail"].present? }

    place&.dig("thumbnail").presence || trip.cover_image_url
  end
end
