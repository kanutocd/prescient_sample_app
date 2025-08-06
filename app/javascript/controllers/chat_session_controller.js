import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static targets = ["container", "messagesContainer", "messagesList", "typingIndicator", "messageForm"]
  
  connect() {
    this.chatSessionId = this.containerTarget.dataset.chatSessionId
    this.initializeCable()
    this.scrollToBottom()
    this.setupAutoScroll()
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }

  initializeCable() {
    this.cable = createConsumer()
    
    this.subscription = this.cable.subscriptions.create(
      { 
        channel: "ChatSessionChannel",
        chat_session_id: this.chatSessionId 
      },
      {
        received: (data) => {
          this.handleMessage(data)
        },

        send_message: (content, provider) => {
          this.perform('send_message', { 
            content: content,
            provider: provider 
          })
        },

        typing_start: () => {
          this.perform('typing_start')
        },

        typing_stop: () => {
          this.perform('typing_stop')
        }
      }
    )
  }

  handleMessage(data) {
    switch(data.type) {
      case 'message':
        this.appendMessage(data.message)
        this.hideTypingIndicator()
        break
        
      case 'typing_start':
        this.showTypingIndicator()
        break
        
      case 'typing_stop':
        this.hideTypingIndicator()
        break
        
      default:
        console.log('Unknown message type:', data.type)
    }
  }

  appendMessage(messageHTML) {
    this.messagesListTarget.insertAdjacentHTML('beforeend', messageHTML)
    this.scrollToBottom()
  }

  showTypingIndicator() {
    this.typingIndicatorTarget.style.display = 'flex'
    this.scrollToBottom()
  }

  hideTypingIndicator() {
    this.typingIndicatorTarget.style.display = 'none'
  }

  scrollToBottom(smooth = true) {
    const container = this.messagesContainerTarget
    const scrollOptions = {
      top: container.scrollHeight,
      behavior: smooth ? 'smooth' : 'auto'
    }
    container.scrollTo(scrollOptions)
  }

  setupAutoScroll() {
    // Auto-scroll when new content arrives
    const observer = new MutationObserver(() => {
      // Only auto-scroll if user is near the bottom
      if (this.isNearBottom()) {
        this.scrollToBottom()
      }
    })

    observer.observe(this.messagesListTarget, {
      childList: true,
      subtree: true
    })
  }

  isNearBottom(threshold = 100) {
    const container = this.messagesContainerTarget
    return (container.scrollHeight - container.scrollTop - container.clientHeight) < threshold
  }

  handleScroll(event) {
    // Handle scroll events - could implement load more messages here
    const container = event.target
    
    if (container.scrollTop === 0) {
      // User scrolled to top - could load more messages
      console.log('Reached top of messages - could load more')
    }
  }

  // Method to be called by chat input controller
  sendMessage(content, provider) {
    if (this.subscription) {
      this.subscription.send_message(content, provider)
      this.showTypingIndicator()
    }
  }

  startTyping() {
    if (this.subscription) {
      this.subscription.typing_start()
    }
  }

  stopTyping() {
    if (this.subscription) {
      this.subscription.typing_stop()
    }
  }
}