class Trip < ApplicationRecord
  belongs_to :user

  has_many :chats, dependent: :destroy
  has_many :messages, through: :chats
  has_many :saved_places, dependent: :destroy
  has_many :trip_memories, dependent: :destroy

  validates :destination, presence: true

  validates :travelers, numericality: {
    only_integer: true,
    greater_than: 0
  }, allow_nil: true

  validates :budget, numericality: {
    greater_than: 0
  }, allow_nil: true

  validates :currency, inclusion: {
    in: %w[USD BRL EUR GBP CAD AUD JPY CHF MXN]
  }, allow_nil: true

  validates :start_date,
            :end_date,
            :travelers,
            :budget,
            :currency,
            presence: true,
            on: :complete_trip

  validate :valid_trip_dates

  def draft?
    [
      start_date,
      end_date,
      travelers,
      budget,
      currency
    ].any?(&:blank?)
  end

  def dates_defined?
    start_date.present? && end_date.present?
  end

  def budget_defined?
    budget.present? && currency.present?
  end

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

  def planned_expenses
    saved_places.where(included_in_budget: true)
                .sum(:estimated_cost)
  end

  def remaining_budget
    return nil unless budget_defined?

    budget - planned_expenses
  end

  def unpriced_places_count
    saved_places.where(
      included_in_budget: true,
      estimated_cost: nil
    ).count
  end

  def over_budget?
    return false unless budget_defined?

    remaining_budget.negative?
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
