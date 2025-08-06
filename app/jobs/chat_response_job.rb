class ChatResponseJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(chat_session, user_message, provider = nil)
    Rails.logger.info "Generating AI response for chat session #{chat_session.id} with provider #{provider || 'default'}"

    # Build conversation context from recent messages
    ai_service = AiService.new(session_id: chat_session.id, provider: provider)
    context = ai_service.build_conversation_context(chat_session, limit: 10)

    # Generate AI response
    response = ai_service.generate_response(user_message.content, context: context)

    if response[:error]
      # Create error message
      error_message = chat_session.messages.create!(
        role: "system",
        content: "I apologize, but I'm experiencing technical difficulties: #{response[:error]}",
        provider_used: response[:provider] || "none",
        response_time: 0.0
      )

      broadcast_message(chat_session, error_message)
      Rails.logger.error "AI response generation failed: #{response[:error]}"
    else
      # Create successful AI response message
      ai_message = chat_session.messages.create!(
        role: "assistant",
        content: response[:content],
        provider_used: response[:provider],
        model_used: response[:model],
        response_time: response[:response_time]
      )

      broadcast_message(chat_session, ai_message)
      Rails.logger.info "AI response generated successfully using #{response[:provider]} (#{response[:response_time]}ms)"
    end

  rescue StandardError => e
    Rails.logger.error "ChatResponseJob failed: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")

    # Create system error message
    error_message = chat_session.messages.create!(
      role: "system",
      content: "I apologize, but an unexpected error occurred while generating my response. Please try again.",
      provider_used: "none",
      response_time: 0.0
    )

    broadcast_message(chat_session, error_message)
  end

  private

  def broadcast_message(chat_session, message)
    ActionCable.server.broadcast(
      "chat_session_#{chat_session.id}",
      {
        type: "message",
        message: ApplicationController.render(
          partial: "chat_sessions/message",
          locals: { message: message }
        )
      }
    )
  end
end
