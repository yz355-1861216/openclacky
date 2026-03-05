import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  open() {
    const modal = document.getElementById("download-confirm-modal")
    if (modal) {
      modal.classList.remove("hidden")
    } else {
      this.createModal()
    }
  }

  close() {
    const modal = document.getElementById("download-confirm-modal")
    if (modal) {
      modal.classList.add("hidden")
    }
  }

  confirm() {
    const url = this.urlValue as string
    if (url) {
      // Submit POST request
      const form = document.createElement("form")
      form.method = "POST"
      form.action = url

      const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute("content")
      if (csrfToken) {
        const csrfInput = document.createElement("input")
        csrfInput.type = "hidden"
        csrfInput.name = "authenticity_token"
        csrfInput.value = csrfToken
        form.appendChild(csrfInput)
      }

      document.body.appendChild(form)
      form.submit()
    }
    this.close()
  }

  private createModal() {
    const modal = document.createElement("div")
    modal.id = "download-confirm-modal"
    modal.className = "fixed inset-0 z-50 flex items-center justify-center bg-black/50"
    modal.innerHTML = `
      <div class="card-base p-6 max-w-md w-full mx-4">
        <h3 class="text-lg font-semibold mb-3">⚠️ Safety Warning</h3>
        <p class="text-[hsl(var(--muted-foreground))] mb-4">
          This skill has been flagged as suspicious. Download at your own risk.
        </p>
        <div class="flex gap-3 justify-end">
          <button data-action="click->download-confirm#close" class="btn-base btn-secondary">Cancel</button>
          <button data-action="click->download-confirm#confirm" class="btn-base btn-primary">Download Anyway</button>
        </div>
      </div>
    `
    document.body.appendChild(modal)
  }

  get urlValue(): string {
    return (this.element as HTMLElement).dataset.downloadConfirmUrlValue || ""
  }
}
