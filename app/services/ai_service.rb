class AiService
  attr_reader :session_id, :provider

  def initialize(session_id: nil, provider: nil)
    @session_id = session_id
    @provider = provider
  end

  def generate_response(message, context: [])
    client = Prescient.client(@provider, enable_fallback: true)

    start_time = Time.current
    response = client.generate_response(
      message,
      context,
      temperature: 0.7,
      max_tokens: 1000
    )
    response_time = ((Time.current - start_time) * 1000).round(2)

    {
      content: response[:response],
      provider: response[:provider],
      model: response[:model],
      response_time: response_time,
      metadata: response[:metadata]
    }
  rescue Prescient::Error => e
    Rails.logger.error "AI Service Error: #{e.message}"
    handle_ai_error(e)
  rescue StandardError => e
    Rails.logger.error "Unexpected AI Service Error: #{e.message}"
    handle_unexpected_error(e)
  end

  def generate_embedding(text)
    client = Prescient.client(@provider, enable_fallback: true)

    start_time = Time.current
    response = client.generate_embedding(text)
    response_time = ((Time.current - start_time) * 1000).round(2)

    {
      embedding: response[:embedding],
      provider: response[:provider],
      model: response[:model] || response[:embedding_model],
      response_time: response_time,
      metadata: response[:metadata]
    }
  rescue Prescient::Error => e
    Rails.logger.error "AI Embedding Service Error: #{e.message}"
    handle_ai_error(e)
  rescue StandardError => e
    Rails.logger.error "Unexpected AI Embedding Service Error: #{e.message}"
    handle_unexpected_error(e)
  end

  def health_check(provider = nil)
    target_provider = provider || @provider
    client = Prescient.client(target_provider, enable_fallback: false)

    start_time = Time.current
    health = client.health_check
    response_time = ((Time.current - start_time) * 1000).round(2)

    {
      status: health[:status] || "active",
      response_time: response_time,
      provider: target_provider,
      error: nil
    }
  rescue StandardError => e
    {
      status: "error",
      response_time: nil,
      provider: target_provider,
      error: e.message
    }
  end

  def build_conversation_context(chat_session, limit: 10)
    return [] unless chat_session

    chat_session
      .messages
      .order(created_at: :desc)
      .limit(limit)
      .reverse
      .map { |msg| { role: msg.role, content: msg.content } }
  end

  def self.available_providers
    [ :ollama, :huggingface, :anthropic ]
  end

  def self.primary_provider
    :ollama
  end

  def self.fallback_providers
    [ :huggingface, :anthropic ]
  end

  private

  def handle_ai_error(error)
    {
      error: error.message,
      provider: "none",
      content: "I apologize, but I'm experiencing technical difficulties. Please try again later.",
      metadata: { error_type: "ai_service_error" }
    }
  end

  def handle_unexpected_error(error)
    {
      error: error.message,
      provider: "none",
      content: "I apologize, but an unexpected error occurred. Please try again later.",
      metadata: { error_type: "unexpected_error" }
    }
  end
end
