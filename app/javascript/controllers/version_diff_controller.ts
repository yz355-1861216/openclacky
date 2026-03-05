import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["oldVersion", "newVersion", "diffOutput"]

  compare() {
    const oldVersion = (this.oldVersionTarget as HTMLSelectElement).value
    const newVersion = (this.newVersionTarget as HTMLSelectElement).value

    if (!oldVersion || !newVersion) return

    // Navigate to diff view
    const url = new URL(window.location.href)
    url.searchParams.set("old", oldVersion)
    url.searchParams.set("new", newVersion)

    window.location.href = url.toString()
  }

  get oldVersionTarget(): Element {
    return this.targets.find("oldVersion")!
  }

  get newVersionTarget(): Element {
    return this.targets.find("newVersion")!
  }

  get diffOutputTarget(): Element {
    return this.targets.find("diffOutput")!
  }
}
