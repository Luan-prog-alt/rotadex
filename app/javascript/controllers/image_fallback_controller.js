import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["image", "placeholder"]

  connect() {
    if (
      this.hasImageTarget &&
      this.imageTarget.complete &&
      this.imageTarget.naturalWidth === 0
    ) {
      this.show()
    }
  }

  show() {
    if (this.hasImageTarget) {
      this.imageTarget.hidden = true
    }

    if (this.hasPlaceholderTarget) {
      this.placeholderTarget.hidden = false
    }
  }
}
