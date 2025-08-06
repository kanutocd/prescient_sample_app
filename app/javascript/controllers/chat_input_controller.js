import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["messageInput", "submitButton", "providerInput"]
  
  connect() {
    this.typingTimer = null
    this.isTyping = false
    this.updateSubmitButton()
  }

  disconnect() {
    this.clearTypingTimer()
  }

  handleInput(event) {
    this.updateSubmitButton()
    this.handleTypingIndicator()
  }

  handleKeyDown(event) {
    // Send message on Ctrl+Enter or Cmd+Enter
    if ((event.ctrlKey || event.metaKey) && event.key === 'Enter') {
      event.preventDefault()
      this.submitMessage(event)
    }
    
    // Auto-resize textarea
    this.autoResizeTextarea()
  }

  submitMessage(event) {
    event.preventDefault()
    
    const content = this.messageInputTarget.value.trim()
    if (!content) return

    const provider = this.providerInputTarget.value
    const form = this.element

    // Send via Action Cable instead of form submission for real-time experience
    const chatSession = this.findChatSessionController()
    if (chatSession) {
      chatSession.sendMessage(content, provider)
      
      // Clear input and disable button
      this.messageInputTarget.value = ''
      this.submitButtonTarget.disabled = true
      this.stopTypingIndicator()
      this.resetTextareaHeight()
    } else {
      // Fallback to regular form submission
      fetch(form.action, {
        method: form.method,
        body: new FormData(form),
        headers: {
          "Accept": "text/vnd.turbo-stream.html",
          "X-Requested-With": "XMLHttpRequest"
        }
      })
      .then(response => response.text())
      .then(html => {
        Turbo.renderStreamMessage(html)
        this.messageInputTarget.value = ''
        this.updateSubmitButton()
        this.resetTextareaHeight()
      })
      .catch(error => {
        console.error('Error sending message:', error)
        this.submitButtonTarget.disabled = false
      })
    }
  }

  updateSubmitButton() {
    const hasContent = this.messageInputTarget.value.trim().length > 0
    this.submitButtonTarget.disabled = !hasContent
  }

  autoResizeTextarea() {
    const textarea = this.messageInputTarget
    textarea.style.height = 'auto'
    textarea.style.height = Math.min(textarea.scrollHeight, 120) + 'px'
  }

  resetTextareaHeight() {
    this.messageInputTarget.style.height = 'auto'
  }

  handleTypingIndicator() {
    const chatSession = this.findChatSessionController()
    if (!chatSession) return

    // Start typing indicator
    if (!this.isTyping && this.messageInputTarget.value.trim()) {
      this.isTyping = true
      chatSession.startTyping()
    }

    // Reset typing timer
    this.clearTypingTimer()
    this.typingTimer = setTimeout(() => {
      this.stopTypingIndicator()
    }, 1000) // Stop typing after 1 second of inactivity
  }

  stopTypingIndicator() {
    if (this.isTyping) {
      this.isTyping = false
      const chatSession = this.findChatSessionController()
      if (chatSession) {
        chatSession.stopTyping()
      }
    }
  }

  clearTypingTimer() {
    if (this.typingTimer) {
      clearTimeout(this.typingTimer)
      this.typingTimer = null
    }
  }

  findChatSessionController() {
    // Find the parent chat session controller
    const chatSessionElement = this.element.closest('[data-controller*="chat-session"]')
    if (chatSessionElement) {
      return this.application.getControllerForElementAndIdentifier(chatSessionElement, 'chat-session')
    }
    return null
  }
}