import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    placeId: String
  }

  select(event) {
    if (event.target.closest("a, button, .save-place-action")) return
    if (!this.placeIdValue) return

    this.dispatch("select", {
      detail: {
        placeId: this.placeIdValue
      }
    })
  }

  stopPropagation(event) {
    event.stopPropagation()
  }
}
