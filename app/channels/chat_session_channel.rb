class ChatSessionChannel < ApplicationCable::Channel
  def subscribed
    chat_session = ChatSession.find(params[:chat_session_id])
    stream_from "chat_session_#{chat_session.id}"

    Rails.logger.info "User subscribed to chat session #{chat_session.id}"
  end

  def unsubscribed
    Rails.logger.info "User unsubscribed from chat session"
  end

  def send_message(data)
    chat_session = ChatSession.find(params[:chat_session_id])

    message = chat_session.messages.build(
      content: data["content"],
      role: "user"
    )

    if message.save
      # Broadcast the user message immediately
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

      # Generate AI response asynchronously
      provider = data["provider"]&.to_sym if AiService.available_providers.include?(data["provider"]&.to_sym)
      ChatResponseJob.perform_later(chat_session, message, provider)
    end
  end

  def typing_start
    chat_session = ChatSession.find(params[:chat_session_id])

    ActionCable.server.broadcast(
      "chat_session_#{chat_session.id}",
      {
        type: "typing_start",
        user_id: current_user_id
      }
    )
  end

  def typing_stop
    chat_session = ChatSession.find(params[:chat_session_id])

    ActionCable.server.broadcast(
      "chat_session_#{chat_session.id}",
      {
        type: "typing_stop",
        user_id: current_user_id
      }
    )
  end

  private

  def current_user_id
    # For now, use a simple session-based identifier
    # In a real app, this would be the authenticated user's ID
    connection.session[:user_id] ||= SecureRandom.uuid
  end
end
