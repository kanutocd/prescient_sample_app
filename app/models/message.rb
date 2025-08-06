class Message < ApplicationRecord
  belongs_to :chat_session, counter_cache: true

  validates :content, presence: true
  validates :role, presence: true, inclusion: { in: %w[user assistant system] }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_user, -> { where(role: "user") }
  scope :by_assistant, -> { where(role: "assistant") }

  def from_user?
    role == "user"
  end

  def from_assistant?
    role == "assistant"
  end

  def from_system?
    role == "system"
  end

  def has_provider_info?
    provider_used.present? || model_used.present?
  end
end
