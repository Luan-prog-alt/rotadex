class TripMemory < ApplicationRecord
  belongs_to :trip, optional: true
  belongs_to :user

  has_neighbors :embedding

  validates :content, presence: true
  validates :source, presence: true
end
