# frozen_string_literals: true

require "ostruct"

class ChatSessionsController < ApplicationController
  before_action :set_chat_session, only: [ :show, :create_message, :load_more ]
  before_action :load_provider_status, only: [ :index, :show ]

  def index
    @chat_sessions = ChatSession.includes(:messages).recent.limit(10)
    @current_session = @chat_sessions.first # Show first session by default
    @providers = AiService.available_providers.map { |a| OpenStruct.new(value: a, label: a) }
    @provider_status = ProviderMonitor.current_status
  end

  def show
    @messages = @chat_session.messages.includes(:chat_session).recent.limit(50)
    @message = Message.new
    @providers = AiService.available_providers
    @has_more_messages = @chat_session.messages.count > 50
  end

  def create
    @chat_session = ChatSession.new(chat_session_params)
    @chat_session.user_identifier = session_user_identifier

    if @chat_session.save
      redirect_to @chat_session, notice: "Chat session started successfully."
    else
      @chat_sessions = ChatSession.recent.limit(10)
      @providers = AiService.available_providers
      load_provider_status
      render :index, status: :unprocessable_entity
    end
  end

  def create_message
    @message = @chat_session.messages.build(message_params)
    @message.role = "user"

    if @message.save
      # Broadcast the user message immediately
      broadcast_message(@message)

      # Generate AI response asynchronously
      ChatResponseJob.perform_later(@chat_session, @message, selected_provider)

      respond_to do |format|
        format.turbo_stream { render :create_message }
        format.html { redirect_to @chat_session }
        format.json { render json: { message: @message, status: :created } }
      end
    else
      respond_to do |format|
        format.turbo_stream { render :message_error }
        format.html { redirect_to @chat_session, alert: "Failed to send message." }
        format.json { render json: { errors: @message.errors }, status: :unprocessable_entity }
      end
    end
  end

  def load_more
    offset = params[:offset]&.to_i || 0
    @messages = @chat_session.messages.includes(:chat_session)
                            .recent
                            .offset(offset)
                            .limit(20)

    @has_more_messages = @chat_session.messages.count > (offset + 20)

    respond_to do |format|
      format.turbo_stream { render :load_more }
    end
  end

  private

  def set_chat_session
    @chat_session = ChatSession.includes(:messages).find(params[:id])
  end

  def chat_session_params
    params.require(:chat_session).permit(:name)
  end

  def message_params
    params.permit(:content)
  end

  def selected_provider
    provider = params[:provider]&.to_sym
    return provider if AiService.available_providers.include?(provider)
    nil # Will use default provider
  end

  def session_user_identifier
    session[:user_id] ||= SecureRandom.uuid
  end

  def load_provider_status
    @provider_status = ProviderMonitor.current_status
  end

  def broadcast_message(message)
    ActionCable.server.broadcast(
      "chat_session_#{@chat_session.id}",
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
