import { Controller } from "@hotwired/stimulus"

// Scroll animation controller for fade-in effects
// Usage: 
// <div data-controller="scroll-animation" data-scroll-animation-threshold-value="0.1">
//   Content will fade in when scrolled into view
// </div>
export default class extends Controller<HTMLElement> {
  static values = {
    threshold: { type: Number, default: 0.1 },
    rootMargin: { type: String, default: "0px" }
  }

  declare readonly thresholdValue: number
  declare readonly rootMarginValue: string
  private observer: IntersectionObserver | null = null

  connect(): void {
    this.observer = new IntersectionObserver(
      this.handleIntersection.bind(this),
      {
        threshold: this.thresholdValue,
        rootMargin: this.rootMarginValue
      }
    )

    this.observer.observe(this.element)
  }

  disconnect(): void {
    this.observer?.disconnect()
  }

  private handleIntersection(entries: IntersectionObserverEntry[]): void {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        entry.target.classList.add('animate-fade-in')
        // Unobserve after animation to prevent re-triggering
        this.observer?.unobserve(entry.target)
      }
    })
  }
}