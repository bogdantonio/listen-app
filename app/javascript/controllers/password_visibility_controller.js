import { Controller } from "@hotwired/stimulus"

// Shows or hides the text of a password field.
export default class extends Controller {
  static targets = [ "input", "button" ]

  connect() {
    this.buttonTarget.hidden = false
  }

  toggle() {
    this.setVisible(this.inputTarget.type === "password")
  }

  // Turbo only clears password fields from its page cache, so hide the text before it saves a copy.
  hide() {
    this.setVisible(false)
  }

  setVisible(visible) {
    this.inputTarget.type = visible ? "text" : "password"
    this.buttonTarget.setAttribute("aria-label", visible ? "Hide password" : "Show password")
  }
}
