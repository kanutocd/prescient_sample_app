class ProviderHealthCheckJob < ApplicationJob
  queue_as :default
  
  retry_on StandardError, wait: 10.seconds, attempts: 2

  def perform(provider)
    Rails.logger.info "Performing health check for provider #{provider}"
    
    # Check provider health
    status = ProviderMonitor.check_provider(provider)
    
    # Broadcast status update
    ActionCable.server.broadcast(
      "provider_status",
      {
        type: "status_update",
        provider: provider,
        status: status.status,
        response_time: status.response_time,
        error_message: status.error_message,
        checked_at: status.checked_at.iso8601
      }
    )
    
    Rails.logger.info "Provider #{provider} health check completed: #{status.status}"
    
  rescue StandardError => e
    Rails.logger.error "ProviderHealthCheckJob failed for #{provider}: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    
    # Broadcast error status
    ActionCable.server.broadcast(
      "provider_status",
      {
        type: "status_update",
        provider: provider,
        status: "error",
        response_time: 0,
        error_message: "Health check failed: #{e.message}",
        checked_at: Time.current.iso8601
      }
    )
  end
end