import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "hint"]
  static values = { list: Array }

  suggest() {
    this.match = this.findMatch(this.inputTarget.value)

    this.hintTarget.textContent =
      this.match ? `${this.match[0]} · ${this.match[1]}` : ""
  }

  accept(event) {
    if (event.key !== "Tab" && event.key !== "Enter") return

    this.apply()
  }

  apply() {
    if (this.match) this.inputTarget.value = this.match[0]

    this.match = null
    this.hintTarget.textContent = ""
  }

  findMatch(text) {
    const query = this.normalize(text)

    if (query.length < 2) return null

    return (
      this.listValue.find(([code]) => code.toLowerCase() === query) ||
      this.listValue.find(([, city]) => this.normalize(city).startsWith(query)) ||
      this.listValue.find(([, city, country]) =>
        this.normalize(`${city} ${country}`).includes(query))
    )
  }

  normalize(text) {
    return text
      .toLowerCase()
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .trim()
  }
}
