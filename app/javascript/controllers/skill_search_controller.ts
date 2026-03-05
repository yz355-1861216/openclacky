import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]
  static optionalTargets = ["sort", "highlighted"]

  declare readonly inputTarget: HTMLInputElement
  declare readonly sortTarget: HTMLSelectElement
  declare readonly hasSortTarget: boolean
  declare readonly highlightedTarget: HTMLInputElement
  declare readonly hasHighlightedTarget: boolean

  private searchTimeout: ReturnType<typeof setTimeout> | null = null

  search() {
    if (this.searchTimeout) {
      clearTimeout(this.searchTimeout)
    }

    this.searchTimeout = setTimeout(() => {
      this.submitSearch()
    }, 300)
  }

  private submitSearch() {
    const params = new URLSearchParams()

    if (this.inputTarget.value.trim()) {
      params.set("q", this.inputTarget.value.trim())
    }

    if (this.hasSortTarget && this.sortTarget.value && this.sortTarget.value !== "newest") {
      params.set("sort", this.sortTarget.value)
    }

    if (this.hasHighlightedTarget && this.highlightedTarget.checked) {
      params.set("highlighted", "1")
    }

    const url = `${window.location.pathname}?${params.toString()}`
    window.location.href = url
  }
}
