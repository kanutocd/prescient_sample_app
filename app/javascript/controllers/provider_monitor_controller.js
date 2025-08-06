import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static targets = ["providerCard", "statusIndicator"]
  
  connect() {
    this.initializeCable()
    this.startPeriodicRefresh()
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
    this.stopPeriodicRefresh()
  }

  initializeCable() {
    this.cable = createConsumer()
    
    this.subscription = this.cable.subscriptions.create(
      { channel: "ProviderStatusChannel" },
      {
        received: (data) => {
          this.handleStatusUpdate(data)
        }
      }
    )
  }

  handleStatusUpdate(data) {
    if (data.type === "status_update") {
      this.updateProviderCard(data.provider, data)
    }
  }

  updateProviderCard(provider, statusData) {
    const providerCard = this.findProviderCard(provider)
    if (!providerCard) return

    // Update status indicator
    const statusIndicator = providerCard.querySelector('[data-provider-monitor-target="statusIndicator"]')
    if (statusIndicator) {
      statusIndicator.textContent = statusData.status.charAt(0).toUpperCase() + statusData.status.slice(1)
      statusIndicator.className = `status-indicator ${statusData.status}`
    }

    // Update card styling
    providerCard.className = `provider-card ${statusData.status}`

    // Update metrics
    this.updateProviderMetrics(providerCard, statusData)

    // Show notification for status changes
    this.showStatusNotification(provider, statusData)
  }

  updateProviderMetrics(providerCard, statusData) {
    const metricsContainer = providerCard.querySelector('.provider-metrics')
    if (!metricsContainer) return

    // Update response time
    const responseTimeMetric = metricsContainer.querySelector('.metric:first-child span:last-child')
    if (responseTimeMetric && statusData.response_time) {
      responseTimeMetric.textContent = `${Math.round(statusData.response_time)}ms`
    }

    // Update last check time
    const lastCheckMetric = metricsContainer.querySelector('.metric:nth-child(2) span:last-child')
    if (lastCheckMetric) {
      lastCheckMetric.textContent = 'Just now'
    }

    // Update error message
    let errorContainer = metricsContainer.querySelector('.error-message')
    if (statusData.error_message) {
      if (!errorContainer) {
        errorContainer = document.createElement('div')
        errorContainer.className = 'error-message'
        metricsContainer.appendChild(errorContainer)
      }
      errorContainer.textContent = statusData.error_message
    } else if (errorContainer) {
      errorContainer.remove()
    }
  }

  showStatusNotification(provider, statusData) {
    const providerName = provider.charAt(0).toUpperCase() + provider.slice(1)
    const status = statusData.status
    
    // Simple notification - could be enhanced with a proper toast system
    if (status === 'available') {
      console.log(`✅ ${providerName} is now available`)
    } else if (status === 'unavailable') {
      console.log(`❌ ${providerName} is now unavailable: ${statusData.error_message}`)
    }
  }

  findProviderCard(provider) {
    return this.providerCardTargets.find(card => 
      card.dataset.provider === provider
    )
  }

  checkProvider(event) {
    event.preventDefault()
    
    const button = event.target
    const provider = button.dataset.provider
    
    // Disable button and show loading state
    button.disabled = true
    button.textContent = 'Checking...'
    
    fetch('/providers/check', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-CSRF-Token': this.getCSRFToken()
      },
      body: JSON.stringify({ provider: provider })
    })
    .then(response => response.json())
    .then(data => {
      console.log(`Provider ${provider} check result:`, data)
    })
    .catch(error => {
      console.error('Error checking provider:', error)
    })
    .finally(() => {
      // Re-enable button
      setTimeout(() => {
        button.disabled = false
        button.textContent = 'Check Now'
      }, 2000)
    })
  }

  refreshStatus(event) {
    event.preventDefault()
    
    const button = event.target
    button.disabled = true
    button.textContent = 'Refreshing...'
    
    // Trigger checks for all providers
    this.providerCardTargets.forEach(card => {
      const provider = card.dataset.provider
      if (this.subscription) {
        this.subscription.perform('check_provider', { provider: provider })
      }
    })
    
    setTimeout(() => {
      button.disabled = false
      button.textContent = 'Refresh All'
    }, 3000)
  }

  startPeriodicRefresh() {
    // Refresh status every 30 seconds
    this.refreshInterval = setInterval(() => {
      this.performBackgroundRefresh()
    }, 30000)
  }

  stopPeriodicRefresh() {
    if (this.refreshInterval) {
      clearInterval(this.refreshInterval)
      this.refreshInterval = null
    }
  }

  performBackgroundRefresh() {
    // Silently refresh status for all providers
    this.providerCardTargets.forEach(card => {
      const provider = card.dataset.provider
      if (this.subscription) {
        this.subscription.perform('check_provider', { provider: provider })
      }
    })
  }

  getCSRFToken() {
    const token = document.querySelector('meta[name="csrf-token"]')
    return token ? token.getAttribute('content') : ''
  }
}