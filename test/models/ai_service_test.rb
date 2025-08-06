require "test_helper"

class AiServiceTest < ActiveSupport::TestCase
  setup do
    @ai_service = AiService.new
  end

  context "initialization" do
    should "initialize with default values" do
      service = AiService.new
      assert_nil service.session_id
      assert_nil service.provider
    end

    should "initialize with provided values" do
      service = AiService.new(session_id: "123", provider: :ollama)
      assert_equal "123", service.session_id
      assert_equal :ollama, service.provider
    end
  end

  context "class methods" do
    should "return available providers" do
      expected_providers = [ :ollama, :huggingface, :anthropic ]
      assert_equal expected_providers, AiService.available_providers
    end

    should "return primary provider" do
      assert_equal :ollama, AiService.primary_provider
    end

    should "return fallback providers" do
      expected_fallbacks = [ :huggingface, :anthropic ]
      assert_equal expected_fallbacks, AiService.fallback_providers
    end
  end

  context "build_conversation_context" do
    should "return empty array for nil chat session" do
      result = @ai_service.build_conversation_context(nil)
      assert_equal [], result
    end

    should "build context from chat session messages" do
      chat_session = chat_sessions(:one)
      
      # Create some test messages
      chat_session.messages.create!(
        content: "Hello",
        role: "user"
      )
      chat_session.messages.create!(
        content: "Hi there!",
        role: "assistant"
      )

      result = @ai_service.build_conversation_context(chat_session, limit: 2)
      
      assert_equal 2, result.length
      assert_equal "Hello", result[0][:content]
      assert_equal "user", result[0][:role]
      assert_equal "Hi there!", result[1][:content]
      assert_equal "assistant", result[1][:role]
    end
  end
end