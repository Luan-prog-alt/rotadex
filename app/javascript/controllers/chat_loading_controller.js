import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["indicator", "button"]

  show() {
    if (this.hasIndicatorTarget) {
      this.indicatorTarget.hidden = false

      const messages = this.indicatorTarget.parentElement
      messages.scrollTop = messages.scrollHeight
    }

    if (this.hasButtonTarget) {
      this.buttonTarget.disabled = true
    }
  }

  hide() {
    if (this.hasIndicatorTarget) {
      this.indicatorTarget.hidden = true
    }

    if (this.hasButtonTarget) {
      this.buttonTarget.disabled = false
    }
  }

  hideWhenStreaming(event) {
    if (event.target.closest(".chat-message.assistant")) {
      this.hide()
    }
  }
}
