import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["indicator", "button", "input"]

  connect() {
    this.loading = false
    this.beforeStreamRender = this.handleStream.bind(this)

    document.addEventListener(
      "turbo:before-stream-render",
      this.beforeStreamRender
    )
  }

  disconnect() {
    document.removeEventListener(
      "turbo:before-stream-render",
      this.beforeStreamRender
    )
  }

  show() {
    this.loading = true

    if (this.hasIndicatorTarget) {
      this.indicatorTarget.hidden = false

      const messages = this.indicatorTarget.parentElement
      messages.scrollTop = messages.scrollHeight
    }

    if (this.hasButtonTarget) {
      this.buttonTarget.disabled = true
    }

    if (this.hasInputTarget) {
      this.inputTarget.readOnly = true
    }
  }

  hide() {
    this.loading = false

    if (this.hasIndicatorTarget) {
      this.indicatorTarget.hidden = true
    }

    if (this.hasButtonTarget) {
      this.buttonTarget.disabled = false
    }

    if (this.hasInputTarget) {
      this.inputTarget.readOnly = false
    }
  }

  handleStream(event) {
    const stream = event.target
    const action = stream.getAttribute("action")
    const target = stream.getAttribute("target")
    const template = stream.querySelector("template")

    if (!template) return

    if (
      this.loading &&
      action === "append" &&
      target === "chat_message_list" &&
      template.content.querySelector(".chat-message.user")
    ) {
      if (this.hasInputTarget) {
        this.inputTarget.value = ""
      }
    }

    if (
      template.content.querySelector(
        ".chat-message.assistant .message-content"
      )?.textContent.trim()
    ) {
      if (this.hasIndicatorTarget) {
        this.indicatorTarget.hidden = true
      }
    }
  }
}
