class ContentGenerator
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :content_type, :string
  attribute :prompt, :string
  attribute :options, :string, default: -> { {} }

  validates :content_type, presence: true, inclusion: { in: CONTENT_TYPES.keys.map(&:to_s) }
  validates :prompt, presence: true

  CONTENT_TYPES = {
    blog_post: {
      system_prompt: "You are a professional blog writer with expertise in creating engaging, well-structured articles. Write clear, informative content with proper headings, good flow, and engaging language.",
      default_options: { temperature: 0.7, max_tokens: 2000 }
    },
    code_explanation: {
      system_prompt: "You are a senior software engineer who excels at explaining code concepts clearly and concisely. Provide detailed explanations with examples and best practices.",
      default_options: { temperature: 0.3, max_tokens: 1500 }
    },
    creative_writing: {
      system_prompt: "You are a creative writer with a talent for storytelling, poetry, and imaginative content. Create original, engaging, and creative content that captures the reader's attention.",
      default_options: { temperature: 0.9, max_tokens: 2500 }
    },
    technical_documentation: {
      system_prompt: "You are a technical writer who specializes in creating clear, comprehensive documentation. Write structured, accurate, and easy-to-follow documentation with examples.",
      default_options: { temperature: 0.4, max_tokens: 2000 }
    },
    marketing_copy: {
      system_prompt: "You are a marketing copywriter who creates compelling, persuasive content that engages audiences and drives action. Write clear, benefits-focused copy.",
      default_options: { temperature: 0.6, max_tokens: 1200 }
    }
  }.freeze

  def generate
    return { error: errors.full_messages.join(", ") } unless valid?

    ai_service = AiService.new
    full_prompt = build_full_prompt
    generation_options = build_options

    result = ai_service.generate_response(full_prompt, context: [])

    if result[:error]
      {
        error: result[:error],
        provider_used: result[:provider],
        metadata: result[:metadata]
      }
    else
      {
        content: result[:content],
        provider_used: result[:provider],
        model_used: result[:model],
        response_time: result[:response_time],
        generation_time: result[:metadata]&.dig(:generation_time),
        content_type: content_type,
        original_prompt: prompt
      }
    end
  end

  def self.available_content_types
    CONTENT_TYPES.keys
  end

  def self.content_type_info(type)
    CONTENT_TYPES[type.to_sym]
  end

  def self.generate_content(type, prompt, custom_options = {})
    generator = new(
      content_type: type.to_s,
      prompt: prompt,
      options: custom_options
    )
    generator.generate
  end

  private

  def build_full_prompt
    template = content_type_config[:system_prompt]
    "#{template}\n\nUser Request: #{prompt}"
  end

  def build_options
    defaults = content_type_config[:default_options] || {}
    custom_opts = options.is_a?(Hash) ? options : {}
    defaults.merge(custom_opts.symbolize_keys)
  end

  def content_type_config
    CONTENT_TYPES[content_type.to_sym] || {}
  end
end
