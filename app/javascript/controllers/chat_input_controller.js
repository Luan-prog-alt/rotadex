import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  submit(event) {
    if (
      event.key !== "Enter" ||
      event.shiftKey ||
      event.isComposing
    ) return

    event.preventDefault()

    if (event.target.readOnly) return
    if (event.target.value.trim() === "") return

    event.target.form.requestSubmit()
  }
}
