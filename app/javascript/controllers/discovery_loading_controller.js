import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["indicator", "button"]

  connect() {
    this.hide()
  }

  show(event) {
    if (this.loading) {
      event.preventDefault()
      return
    }

    this.loading = true

    this.indicatorTarget.hidden = false

    this.buttonTargets.forEach(button => {
      button.disabled = true
    })
  }

  hide() {
    this.loading = false

    if (this.hasIndicatorTarget) {
      this.indicatorTarget.hidden = true
    }

    this.buttonTargets.forEach(button => {
      button.disabled = false
    })
  }
}
