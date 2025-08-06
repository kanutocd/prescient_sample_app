class EmbeddingService
  attr_reader :provider

  def initialize(provider: nil)
    @provider = provider
  end

  def generate_embedding_for_document(document)
    return { error: "Document is required" } unless document
    return { error: "Document content is empty" } if document.content.blank?

    ai_service = AiService.new(provider: @provider)
    result = ai_service.generate_embedding(document.content)

    if result[:error]
      Rails.logger.error "Failed to generate embedding for document #{document.id}: #{result[:error]}"
      return result
    end

    # Store embedding as JSON string
    document.update!(embedding: result[:embedding].to_json)

    {
      success: true,
      document_id: document.id,
      provider_used: result[:provider],
      model_used: result[:model],
      response_time: result[:response_time],
      embedding_size: result[:embedding]&.size
    }
  rescue StandardError => e
    Rails.logger.error "Unexpected error generating embedding for document #{document.id}: #{e.message}"
    { error: e.message }
  end

  def generate_embedding_for_text(text)
    return { error: "Text is required" } if text.blank?

    ai_service = AiService.new(provider: @provider)
    result = ai_service.generate_embedding(text)

    if result[:error]
      Rails.logger.error "Failed to generate embedding for text: #{result[:error]}"
      return result
    end

    {
      embedding: result[:embedding],
      provider_used: result[:provider],
      model_used: result[:model],
      response_time: result[:response_time]
    }
  rescue StandardError => e
    Rails.logger.error "Unexpected error generating embedding for text: #{e.message}"
    { error: e.message }
  end

  def find_similar_documents(query_text, limit: 5)
    query_embedding_result = generate_embedding_for_text(query_text)
    return query_embedding_result if query_embedding_result[:error]

    query_embedding = query_embedding_result[:embedding]
    documents_with_embeddings = Document.where.not(embedding: nil)

    similarities = documents_with_embeddings.map do |doc|
      doc_embedding = doc.embedding_vector
      next if doc_embedding.nil?

      similarity = cosine_similarity(query_embedding, doc_embedding)
      {
        document: doc,
        similarity: similarity,
        title: doc.title,
        content_preview: doc.content_preview
      }
    end.compact

    # Sort by similarity (highest first) and limit results
    top_similar = similarities.sort_by { |s| -s[:similarity] }.first(limit)

    {
      query: query_text,
      provider_used: query_embedding_result[:provider_used],
      model_used: query_embedding_result[:model_used],
      response_time: query_embedding_result[:response_time],
      results: top_similar
    }
  rescue StandardError => e
    Rails.logger.error "Error finding similar documents: #{e.message}"
    { error: e.message }
  end

  def batch_generate_embeddings(documents)
    results = []
    successful = 0
    failed = 0

    documents.each do |document|
      result = generate_embedding_for_document(document)
      results << { document_id: document.id, result: result }

      if result[:error]
        failed += 1
      else
        successful += 1
      end
    end

    {
      total_processed: documents.count,
      successful: successful,
      failed: failed,
      results: results
    }
  end

  def self.regenerate_all_embeddings
    documents = Document.all
    service = new
    service.batch_generate_embeddings(documents)
  end

  private

  def cosine_similarity(vec_a, vec_b)
    return 0.0 if vec_a.nil? || vec_b.nil? || vec_a.empty? || vec_b.empty?
    return 0.0 if vec_a.length != vec_b.length

    dot_product = vec_a.zip(vec_b).sum { |a, b| a * b }
    magnitude_a = Math.sqrt(vec_a.sum { |a| a * a })
    magnitude_b = Math.sqrt(vec_b.sum { |b| b * b })

    return 0.0 if magnitude_a == 0.0 || magnitude_b == 0.0

    dot_product / (magnitude_a * magnitude_b)
  end
end
