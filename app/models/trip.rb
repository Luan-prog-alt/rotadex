class Trip < ApplicationRecord
  belongs_to :user

  validates :destination, :start_date, :end_date, presence: true

  validates :travelers, numericality: {
    only_integer: true,
    greater_than: 0
  }

  validates :budget, numericality: {
    greater_than: 0
  }

  validate :valid_trip_dates

  private

  def valid_trip_dates
    return if start_date.blank? || end_date.blank?

    return unless end_date < start_date

    errors.add(:end_date, "must be on or after the start date")
  end
end
