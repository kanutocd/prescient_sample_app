class ChatSession < ApplicationRecord
  has_many :messages, dependent: :destroy

  validates :user_identifier, presence: true
  validates :started_at, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :active, -> { where(ended_at: nil) }

  before_validation :set_started_at, on: :create

  def active?
    ended_at.nil?
  end

  def duration
    return nil unless ended_at && started_at
    ended_at - started_at
  end

  def message_count
    messages.count
  end

  private

  def set_started_at
    self.started_at ||= Time.current
  end
end
