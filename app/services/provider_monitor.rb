class ProviderMonitor
  PROVIDERS = [ :ollama, :huggingface, :anthropic ].freeze

  def self.check_all_providers
    PROVIDERS.map do |provider|
      check_provider(provider)
    end
  end

  def self.check_provider(provider)
    ai_service = AiService.new
    status_data = ai_service.health_check(provider)

    provider_status = ProviderStatus.create!(
      provider: provider.to_s,
      status: status_data[:status],
      response_time: status_data[:response_time],
      error_message: status_data[:error],
      checked_at: Time.current
    )

    Rails.logger.info "Provider #{provider} checked: #{status_data[:status]} (#{status_data[:response_time]}ms)"
    provider_status
  rescue StandardError => e
    Rails.logger.error "Failed to check provider #{provider}: #{e.message}"

    ProviderStatus.create!(
      provider: provider.to_s,
      status: "error",
      response_time: nil,
      error_message: e.message,
      checked_at: Time.current
    )
  end

  def self.current_status
    ProviderStatus.current_status
  end

  def self.healthy_providers
    current_status.select { |_provider, status| status.healthy? }.keys
  end

  def self.unhealthy_providers
    current_status.select { |_provider, status| status.has_error? }.keys
  end

  def self.primary_provider_healthy?
    primary_status = current_status[AiService.primary_provider.to_s]
    primary_status&.healthy? || false
  end

  def self.fallback_providers_available?
    fallback_statuses = AiService.fallback_providers.map { |provider| current_status[provider.to_s] }
    fallback_statuses.any?(&:healthy?)
  end

  def self.system_health_summary
    total_providers = PROVIDERS.count
    healthy_count = healthy_providers.count

    {
      total_providers: total_providers,
      healthy_providers: healthy_count,
      unhealthy_providers: total_providers - healthy_count,
      health_percentage: (healthy_count.to_f / total_providers * 100).round(1),
      primary_healthy: primary_provider_healthy?,
      fallbacks_available: fallback_providers_available?,
      last_check: current_status.values.map(&:checked_at).max
    }
  end

  def self.average_response_time(provider: nil, since: 1.hour.ago)
    scope = ProviderStatus.where("checked_at >= ?", since).where.not(response_time: nil)
    scope = scope.where(provider: provider.to_s) if provider

    response_times = scope.pluck(:response_time)
    return nil if response_times.empty?

    (response_times.sum / response_times.count).round(2)
  end

  def self.provider_availability(provider, since: 24.hours.ago)
    total_checks = ProviderStatus.where(provider: provider.to_s)
                                 .where("checked_at >= ?", since)
                                 .count

    return 0.0 if total_checks.zero?

    healthy_checks = ProviderStatus.where(provider: provider.to_s)
                                   .where("checked_at >= ?", since)
                                   .where(status: "active")
                                   .count

    (healthy_checks.to_f / total_checks * 100).round(2)
  end
end
