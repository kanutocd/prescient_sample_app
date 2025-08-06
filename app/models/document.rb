class Document < ApplicationRecord
  validates :title, presence: true
  validates :content, presence: true
  validates :document_type, presence: true

  scope :recent, -> { order(uploaded_at: :desc) }
  scope :by_type, ->(type) { where(document_type: type) }

  before_validation :set_uploaded_at, on: :create

  DOCUMENT_TYPES = %w[text pdf markdown html code].freeze

  def has_embedding?
    embedding.present?
  end

  def embedding_vector
    return nil unless has_embedding?
    JSON.parse(embedding)
  rescue JSON::ParserError
    nil
  end

  def content_preview(length: 200)
    return content if content.length <= length
    "#{content[0..length]}..."
  end

  private

  def set_uploaded_at
    self.uploaded_at ||= Time.current
  end
end
