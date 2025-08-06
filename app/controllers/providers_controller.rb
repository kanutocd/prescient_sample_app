class ProvidersController < ApplicationController
  def index
    @provider_status = ProviderMonitor.current_status
    @system_health = ProviderMonitor.system_health_summary
    @providers = AiService.available_providers
    
    # Recent status history for each provider
    @status_history = {}
    @providers.each do |provider|
      @status_history[provider] = ProviderStatus
        .by_provider(provider.to_s)
        .recent
        .limit(20)
    end
  end

  def status
    @provider_status = ProviderMonitor.current_status
    @system_health = ProviderMonitor.system_health_summary
    
    respond_to do |format|
      format.json { render json: { providers: @provider_status, system: @system_health } }
      format.turbo_stream { render :status_update }
    end
  end

  def check
    provider = params[:provider]&.to_sym
    
    if provider && AiService.available_providers.include?(provider)
      status = ProviderMonitor.check_provider(provider)
      
      # Broadcast status update
      ActionCable.server.broadcast(
        "provider_status",
        {
          type: "status_update",
          provider: provider,
          status: status.status,
          response_time: status.response_time,
          error_message: status.error_message
        }
      )
      
      respond_to do |format|
        format.json { render json: status }
        format.html { redirect_to providers_path, notice: "#{provider.to_s.humanize} checked successfully." }
      end
    else
      respond_to do |format|
        format.json { render json: { error: "Invalid provider" }, status: :bad_request }
        format.html { redirect_to providers_path, alert: "Invalid provider specified." }
      end
    end
  end
end