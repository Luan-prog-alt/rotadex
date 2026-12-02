import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["indicator", "button"]

  show() {
    this.indicatorTarget.hidden = false
    this.buttonTarget.disabled = true

    const messages = this.indicatorTarget.parentElement
    messages.scrollTop = messages.scrollHeight
  }

  hide() {
    this.indicatorTarget.hidden = true
    this.buttonTarget.disabled = false
  }
}
