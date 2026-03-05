import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggle(event: Event) {
    const target = event.currentTarget as HTMLElement
    const path = target.dataset.fileTreePath

    if (!path) return

    // Toggle expanded state
    target.classList.toggle("expanded")
  }
}
