class Trip < ApplicationRecord
  belongs_to :user
  has_many :chats, dependent: :destroy
  has_many :messages, through: :chats

  validates :destination, :start_date, :end_date, presence: true

  validates :travelers, numericality: {
    only_integer: true,
    greater_than: 0
  }

  validates :budget, numericality: {
    greater_than: 0
  }

  validates :currency, inclusion: {
    in: %w[USD BRL EUR GBP CAD AUD JPY CHF MXN]
  }, allow_nil: true, on: :update

  validates :currency, inclusion: {
    in: %w[USD BRL EUR GBP CAD AUD JPY CHF MXN]
  }, on: :create

  validate :valid_trip_dates

  def recommended_places
    messages
      .where(role: "assistant")
      .order(:created_at)
      .pluck(:places)
      .compact
      .flatten
      .uniq { |place| place["place_id"].presence || place["name"] }
      .map do |place|
        place.merge("category" => place_category(place["type"]))
      end
  end

  private

  def valid_trip_dates
    return if start_date.blank? || end_date.blank?

    return unless end_date < start_date

    errors.add(:end_date, "must be on or after the start date")
  end

  def place_category(type)
    case type.to_s.downcase
    when /hotel|resort|hostel|lodging|guest house|motel|inn\b/
      "hotel"
    when /restaurant|cafe|café|coffee|bakery|bar\b|bistro|pub\b/
      "restaurant"
    when /museum|attraction|landmark|monument|park|beach|palace|cathedral|church|garden|aquarium|zoo|gallery/
      "attraction"
    else
      "other"
    end
  end
end
