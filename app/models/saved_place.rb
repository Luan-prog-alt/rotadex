class SavedPlace < ApplicationRecord
  belongs_to :trip

  validates :place_id, :name, :category, presence: true

  validates :place_id, uniqueness: { scope: :trip_id }

  validates :rating, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 5
  }, allow_nil: true

  validates :reviews, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 0
  }, allow_nil: true

  validates :estimated_cost, numericality: {
    greater_than_or_equal_to: 0,
    less_than: 10_000_000_000
  }, allow_nil: true

  validates :category, inclusion: {
    in: %w[hotel restaurant attraction flight other]
  }
end
