class ProviderStatusChannel < ApplicationCable::Channel
  def subscribed
    stream_from "provider_status"
    Rails.logger.info "User subscribed to provider status updates"
  end

  def unsubscribed
    Rails.logger.info "User unsubscribed from provider status updates"
  end

  def check_provider(data)
    provider = data["provider"]&.to_sym
    
    if provider && AiService.available_providers.include?(provider)
      # Perform health check asynchronously
      ProviderHealthCheckJob.perform_later(provider)
    end
  end
end