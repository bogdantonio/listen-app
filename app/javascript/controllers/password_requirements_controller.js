import { Controller } from "@hotwired/stimulus"

// Marks each password requirement as met or unmet while the user types.
// The patterns come from User::PASSWORD_REQUIREMENTS, which the server also enforces.
export default class extends Controller {
  static targets = [ "input", "requirement" ]

  connect() {
    this.check()
  }

  check() {
    const password = this.inputTarget.value

    this.requirementTargets.forEach((requirement) => {
      const met = new RegExp(requirement.dataset.pattern, "u").test(password)

      requirement.classList.toggle("met", met)
      requirement.classList.toggle("unmet", !met && password !== "")
      requirement.querySelector("[data-status]").textContent = met ? " (met)" : " (not met)"
    })
  }
}
