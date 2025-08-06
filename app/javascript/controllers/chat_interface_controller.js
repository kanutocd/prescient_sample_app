import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static targets = ["sessionsList", "providerSelector", "providerSelect"]
  
  connect() {
    this.initializeCable()
    this.setupProviderStatusUpdates()
  }

  disconnect() {
    if (this.providerStatusSubscription) {
      this.providerStatusSubscription.unsubscribe()
    }
  }

  initializeCable() {
    this.cable = createConsumer()
  }

  setupProviderStatusUpdates() {
    this.providerStatusSubscription = this.cable.subscriptions.create(
      { channel: "ProviderStatusChannel" },
      {
        received: (data) => {
          this.handleProviderStatusUpdate(data)
        }
      }
    )
  }

  handleProviderStatusUpdate(data) {
    if (data.type === "status_update") {
      console.log(`Provider ${data.provider} status: ${data.status}`)
      
      // Update provider selector styling if needed
      const providerOption = this.providerSelectTarget.querySelector(`option[value="${data.provider}"]`)
      if (providerOption) {
        providerOption.classList.toggle("provider-unavailable", data.status !== "available")
      }
    }
  }

  selectProvider(event) {
    const selectedProvider = event.target.value
    console.log(`Selected provider: ${selectedProvider}`)
    
    // Update any active chat sessions with new provider preference
    const activeChats = document.querySelectorAll('[data-controller="chat-session"]')
    activeChats.forEach(chat => {
      const providerInput = chat.querySelector('[data-chat-input-target="providerInput"]')
      if (providerInput) {
        providerInput.value = selectedProvider
      }
    })

    // Store provider preference
    localStorage.setItem('prescient_preferred_provider', selectedProvider)
  }

  createNewChat(event) {
    event.preventDefault()
    
    const form = event.target.closest('form')
    const formData = new FormData(form)
    
    fetch(form.action, {
      method: form.method,
      body: formData,
      headers: {
        "Accept": "text/vnd.turbo-stream.html",
        "X-Requested-With": "XMLHttpRequest"
      }
    })
    .then(response => response.text())
    .then(html => {
      // Handle turbo stream response for new chat creation
      Turbo.renderStreamMessage(html)
    })
    .catch(error => {
      console.error('Error creating new chat:', error)
    })
  }
}