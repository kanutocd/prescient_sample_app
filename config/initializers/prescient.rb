# Prescient AI provider configuration
Prescient.configure do |config|
  # Set default provider (Ollama as primary)
  config.default_provider = :ollama

  # Ollama (Primary Provider - Local)
  config.add_provider(:ollama, Prescient::Provider::Ollama,
    url: ENV.fetch("OLLAMA_URL", "http://localhost:11434"),
    embedding_model: ENV.fetch("OLLAMA_EMBEDDING_MODEL", "nomic-embed-text"),
    chat_model: ENV.fetch("OLLAMA_CHAT_MODEL", "llama3.1:8b")
  )

  # HuggingFace (Fallback 1)
  config.add_provider(:huggingface, Prescient::Provider::HuggingFace,
    api_key: ENV["HUGGINGFACE_API_KEY"],
    embedding_model: ENV.fetch("HUGGINGFACE_EMBEDDING_MODEL", "sentence-transformers/all-MiniLM-L6-v2"),
    chat_model: ENV.fetch("HUGGINGFACE_CHAT_MODEL", "microsoft/DialoGPT-medium")
  )

  # Anthropic (Fallback 2)
  config.add_provider(:anthropic, Prescient::Provider::Anthropic,
    api_key: ENV["ANTHROPIC_API_KEY"],
    model: ENV.fetch("ANTHROPIC_MODEL", "claude-3-haiku-20240307")
  )

  # Configure fallback order
  config.fallback_providers = [ :huggingface, :anthropic ]

  # Global configuration options
  config.timeout = 30.seconds
  config.retry_attempts = 3
end
