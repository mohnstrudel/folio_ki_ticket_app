import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]

  connect() {
    this.element.classList.add("navigation-ready")
  }

  toggle() {
    this.toggleTarget.ariaExpanded = String(this.toggleTarget.ariaExpanded !== "true")
  }

  close() {
    const administration = this.element.querySelector("details[open]")
    if (administration) {
      administration.open = false
      administration.querySelector("summary").focus()
    } else if (this.toggleTarget.ariaExpanded === "true") {
      this.toggleTarget.ariaExpanded = "false"
      this.toggleTarget.focus()
    }
  }
}
