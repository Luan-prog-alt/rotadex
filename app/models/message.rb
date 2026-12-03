class Message < ApplicationRecord
  belongs_to :chat

  validates :content, presence: true, unless: -> { role == "assistant" }
end
