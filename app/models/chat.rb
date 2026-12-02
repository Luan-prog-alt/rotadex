class Chat < ApplicationRecord
  MAX_USER_MESSAGES = 3

  belongs_to :trip
  has_many :messages, dependent: :destroy

  def message_limit_reached?
    messages.where(role: "user").count >= MAX_USER_MESSAGES
  end
end
