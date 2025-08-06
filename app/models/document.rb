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
    embedding
  end

  # Find similar documents using pgvector cosine distance
  def self.similar_to(query_embedding, limit: 5)
    return none if query_embedding.blank?
    
    where.not(embedding: nil)
         .order(Arel.sql("embedding <=> '#{query_embedding}'"))
         .limit(limit)
  end

  # Find similar documents with similarity scores
  def self.similar_to_with_distance(query_embedding, limit: 5, max_distance: 1.0)
    return none if query_embedding.blank?
    
    select("*, (embedding <=> '#{query_embedding}') as distance")
      .where.not(embedding: nil)
      .where("embedding <=> ? < ?", query_embedding, max_distance)
      .order(Arel.sql("embedding <=> '#{query_embedding}'"))
      .limit(limit)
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
