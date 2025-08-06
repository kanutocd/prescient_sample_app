class ProviderStatus < ApplicationRecord
  validates :provider, presence: true, inclusion: { in: %w[ollama huggingface anthropic] }
  validates :status, presence: true, inclusion: { in: %w[active error maintenance] }
  validates :checked_at, presence: true

  scope :recent, -> { order(checked_at: :desc) }
  scope :by_provider, ->(provider_name) { where(provider: provider_name) }
  scope :active, -> { where(status: "active") }
  scope :with_errors, -> { where(status: "error") }

  before_validation :set_checked_at, on: :create

  def self.current_status
    select("DISTINCT ON (provider) *")
      .order(:provider, checked_at: :desc)
      .index_by(&:provider)
  end

  def self.latest_for_provider(provider_name)
    by_provider(provider_name).recent.first
  end

  def healthy?
    status == "active"
  end

  def has_error?
    status == "error"
  end

  def under_maintenance?
    status == "maintenance"
  end

  def response_time_display
    return "N/A" unless response_time
    "#{response_time.round(2)}ms"
  end

  private

  def set_checked_at
    self.checked_at ||= Time.current
  end
end
