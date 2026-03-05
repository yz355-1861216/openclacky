import { Controller } from "@hotwired/stimulus"
import JSZip from "jszip"

export default class extends Controller {
  static targets = [
    "dropzone", "zipInput", "folderInput", "fileList", "fileListContent", "folderName",
    "filesize", "submit", "skillMdPreview", "skillName", "skillVersion",
    "skillDescription", "fileCount", "error", "errorMessage",
    "slugInput", "nameInput", "versionInput", "tagsInput", "changelogInput",
    "validation", "validationMessages"
  ]
  static optionalTargets = [
    "uploadType", "preview", "filename", "progress", "progressBar", "progressText",
    "zipUpload", "folderUpload"
  ]

  declare readonly hasZipUploadTarget: boolean
  declare readonly zipUploadTarget: HTMLElement
  declare readonly hasFolderUploadTarget: boolean
  declare readonly folderUploadTarget: HTMLElement

  static values = {
    cachedFiles: String,
    currentVersion: String
  }

  // Stimulus auto-generates these at runtime from static targets above.
  // These declare declarations exist only for TypeScript type checking.
  declare readonly dropzoneTarget: HTMLElement
  declare readonly hasDropzoneTarget: boolean
  declare readonly zipInputTarget: HTMLInputElement
  declare readonly hasZipInputTarget: boolean
  declare readonly folderInputTarget: HTMLInputElement
  declare readonly hasFolderInputTarget: boolean
  declare readonly fileListTarget: HTMLElement
  declare readonly hasFileListTarget: boolean
  declare readonly fileListContentTarget: HTMLElement
  declare readonly hasFileListContentTarget: boolean
  declare readonly folderNameTarget: HTMLElement
  declare readonly hasFolderNameTarget: boolean
  declare readonly filesizeTarget: HTMLElement
  declare readonly hasFilesizeTarget: boolean
  declare readonly submitTarget: HTMLButtonElement
  declare readonly hasSubmitTarget: boolean
  declare readonly skillMdPreviewTarget: HTMLElement
  declare readonly hasSkillMdPreviewTarget: boolean
  declare readonly skillNameTarget: HTMLElement
  declare readonly hasSkillNameTarget: boolean
  declare readonly skillVersionTarget: HTMLElement
  declare readonly hasSkillVersionTarget: boolean
  declare readonly skillDescriptionTarget: HTMLElement
  declare readonly hasSkillDescriptionTarget: boolean
  declare readonly fileCountTarget: HTMLElement
  declare readonly hasFileCountTarget: boolean
  declare readonly errorTarget: HTMLElement
  declare readonly hasErrorTarget: boolean
  declare readonly errorMessageTarget: HTMLElement
  declare readonly hasErrorMessageTarget: boolean
  declare readonly slugInputTarget: HTMLInputElement
  declare readonly hasSlugInputTarget: boolean
  declare readonly nameInputTarget: HTMLInputElement
  declare readonly hasNameInputTarget: boolean
  declare readonly versionInputTarget: HTMLInputElement
  declare readonly hasVersionInputTarget: boolean
  declare readonly tagsInputTarget: HTMLInputElement
  declare readonly hasTagsInputTarget: boolean
  declare readonly changelogInputTarget: HTMLTextAreaElement
  declare readonly hasChangelogInputTarget: boolean
  declare readonly validationTarget: HTMLElement
  declare readonly hasValidationTarget: boolean
  declare readonly validationMessagesTarget: HTMLElement
  declare readonly hasValidationMessagesTarget: boolean

  declare readonly cachedFilesValue: string
  declare readonly currentVersionValue: string

  private currentFiles: { path: string; file?: File; size?: number }[] = []
  private isSubmitting = false

  connect() {
    console.log('[skill-upload] Controller connected')
    this.restoreCachedFiles()
    this.validateAndUpdate()
    this.attachInputListeners()
    console.log('[skill-upload] Controller ready')
  }

  disconnect() {
    console.log('[skill-upload] Controller disconnected')
  }

  // ── Handle form submission ────────────────────────────────────────

  async handleSubmit(event: Event) {
    console.log('[skill-upload] handleSubmit triggered, isSubmitting:', this.isSubmitting)

    // Prevent infinite loop
    if (this.isSubmitting) {
      console.log('[skill-upload] Already submitting, allowing through')
      return
    }

    console.log('[skill-upload] currentFiles.length:', this.currentFiles.length)
    console.log('[skill-upload] Has file objects:', this.currentFiles.some(f => f.file))

    // Always prevent default first
    event.preventDefault()

    const form = (this.element.tagName === 'FORM' ? this.element : this.element.querySelector('form')) as HTMLFormElement
    if (!form) {
      console.error('[skill-upload] No form element found')
      return
    }

    if (this.currentFiles.length > 0 && this.currentFiles.some(f => f.file)) {
      console.log('[skill-upload] Building ZIP and submitting...')

      this.isSubmitting = true

      console.log('[skill-upload] About to call buildZipAndSubmit...')
      try {
        await this.buildZipAndSubmit(form)
        console.log('[skill-upload] buildZipAndSubmit completed')
      } catch (e) {
        console.error('[skill-upload] buildZipAndSubmit threw error:', e)
        this.isSubmitting = false
        this.showError(`Failed to build ZIP: ${e instanceof Error ? e.message : String(e)}`)
      }
    } else {
      console.log('[skill-upload] No files to package, submitting form directly')
      this.isSubmitting = true
      form.submit()
    }
  }

  private async buildZipAndSubmit(form: HTMLFormElement) {
    try {
      console.log('[skill-upload] === buildZipAndSubmit START ===')
      console.log('[skill-upload] currentFiles:', this.currentFiles)
      console.log('[skill-upload] currentFiles.length:', this.currentFiles.length)

      if (this.currentFiles.length === 0) {
        throw new Error('currentFiles is empty!')
      }

      const zip = new JSZip()

      console.log('[skill-upload] Building ZIP with files:', this.currentFiles.map(f => f.path))

      let addedCount = 0
      for (const item of this.currentFiles) {
        if (item.file) {
          console.log('[skill-upload] Adding to ZIP:', item.path, 'size:', item.file.size)

          // Read file content as ArrayBuffer instead of passing File object directly
          const content = await item.file.arrayBuffer()
          zip.file(item.path, content)

          addedCount++
        } else {
          console.warn('[skill-upload] Skipping item without file:', item.path)
        }
      }

      console.log('[skill-upload] Added', addedCount, 'files to ZIP')

      const zipFiles = Object.keys(zip.files)
      console.log('[skill-upload] ZIP files:', zipFiles)
      console.log('[skill-upload] First 5 ZIP files:', zipFiles.slice(0, 5))

      if (zipFiles.length === 0) {
        throw new Error('No files were added to ZIP!')
      }

      console.log('[skill-upload] Generating ZIP blob...')
      const blob = await zip.generateAsync({
        type: 'blob',
        compression: 'DEFLATE',
        compressionOptions: { level: 6 }
      })
      console.log('[skill-upload] ZIP generated, size:', blob.size)

      if (blob.size === 0) {
        throw new Error('Generated ZIP is empty!')
      }

      // Build the ZIP file and assign to the zip input via DataTransfer
      const zipFile = new File([blob], 'skill.zip', { type: 'application/zip' })

      // Assign ZIP to the zip input
      const zipInput = form.querySelector<HTMLInputElement>('[name="skill[skill_zip]"]')
      if (zipInput) {
        const dt = new DataTransfer()
        dt.items.add(zipFile)
        zipInput.files = dt.files
      }

      // Disable folder files inputs to avoid duplicate submission
      const filesInputs = form.querySelectorAll<HTMLInputElement>('[name="skill[skill_files][]"]')
      filesInputs.forEach(input => { input.disabled = true })

      console.log('[skill-upload] ZIP assigned to input, submitting form...')

      // Submit via requestSubmit — handleSubmit will return early (isSubmitting=true),
      // allowing the form to submit naturally with the ZIP in the input
      form.requestSubmit()
    } catch (e) {
      console.error('[skill-upload] Failed to build ZIP:', e)
      this.isSubmitting = false
      this.showError('Failed to package files. Please try again.')
    }
  }

  private restoreCachedFiles() {
    try {
      const cached = JSON.parse(this.cachedFilesValue || '[]')
      if (cached.length > 0) {
        // Note: cached files only have metadata (path, size), not File objects
        // We show the list but mark that files need to be re-uploaded
        this.currentFiles = cached
        this.showCachedFileList()

        // Show warning that files need to be re-uploaded
        if (this.hasErrorTarget && this.hasErrorMessageTarget) {
          this.errorMessageTarget.textContent = 'Please re-upload your files to continue.'
          this.errorTarget.classList.remove('hidden')
        }
      }
    } catch (e) {
      console.warn('[skill-upload] Failed to restore cached files:', e)
    }
  }

  private attachInputListeners() {
    const revalidate = () => this.validateAndUpdate()
    if (this.hasSlugInputTarget) this.slugInputTarget.addEventListener("input", revalidate)
    if (this.hasNameInputTarget) this.nameInputTarget.addEventListener("input", revalidate)
    if (this.hasVersionInputTarget) {
      this.versionInputTarget.addEventListener("input", revalidate)
      this.versionInputTarget.addEventListener("input", () => {
        if (this.hasSkillVersionTarget) {
          this.skillVersionTarget.textContent = this.versionInputTarget.value || "-"
        }
      })
    }
  }

  // ── ZIP file input selection ──────────────────────────────────

  async fileSelected() {
    const input = this.zipInputTarget
    if (!input.files || input.files.length === 0) return

    const file = input.files[0]
    console.log("[skill-upload] ZIP file selected:", file.name, "size:", file.size)

    this.currentFiles = [{ path: file.name, file }]

    if (this.hasFolderNameTarget) this.folderNameTarget.textContent = file.name
    if (this.hasFilesizeTarget) this.filesizeTarget.textContent = this.formatSize(file.size)
    if (this.hasFileListTarget) this.fileListTarget.classList.remove("hidden")

    this.hideError()
    this.validateAndUpdate()
  }

  // ── Upload type switcher ──────────────────────────────────────

  switchUploadType(event: Event) {
    const radio = event.target as HTMLInputElement
    const uploadType = radio.value

    if (uploadType === 'zip') {
      if (this.hasZipUploadTarget) this.zipUploadTarget.classList.remove('hidden')
      if (this.hasFolderUploadTarget) this.folderUploadTarget.classList.add('hidden')
    } else {
      if (this.hasZipUploadTarget) this.zipUploadTarget.classList.add('hidden')
      if (this.hasFolderUploadTarget) this.folderUploadTarget.classList.remove('hidden')
    }

    this.clearFiles()
  }

  // ── Drag & Drop ────────────────────────────────────────────────

  dragover(event: DragEvent) {
    event.preventDefault()
    this.dropzoneTarget.classList.add("border-[hsl(var(--primary))]", "bg-[hsl(var(--accent))]")
  }

  dragleave() {
    this.dropzoneTarget.classList.remove("border-[hsl(var(--primary))]", "bg-[hsl(var(--accent))]")
  }

  async drop(event: DragEvent) {
    event.preventDefault()
    this.dragleave()

    const items = event.dataTransfer?.items
    if (!items || items.length === 0) return

    const entries: FileSystemEntry[] = []
    for (let i = 0; i < items.length; i++) {
      const entry = items[i].webkitGetAsEntry?.()
      if (entry) entries.push(entry)
    }

    if (entries.length > 0) {
      const files = await this.readEntries(entries)
      await this.handleFiles(files)
    }
  }

  // ── File Input: folder (webkitdirectory) ──────────────────────

  async folderSelected() {
    const input = this.folderInputTarget
    if (!input.files || input.files.length === 0) return

    console.log("[skill-upload] folderSelected, files count:", input.files.length)

    const files = Array.from(input.files).map(file => {
      const originalPath = file.webkitRelativePath || file.name
      const strippedPath = this.stripOuterFolder(originalPath)
      console.log(`[skill-upload] File: ${originalPath} -> ${strippedPath}`)
      return {
        path: strippedPath,
        file
      }
    })

    console.log("[skill-upload] Mapped paths:", files.map(f => f.path))
    console.log("[skill-upload] Files with File objects:", files.filter(f => f.file).length)

    await this.handleFiles(files)
  }

  // ── Core: read FileSystemEntry[] recursively ──────────────────

  private async readEntries(entries: FileSystemEntry[]): Promise<{ path: string; file: File }[]> {
    const results: { path: string; file: File }[] = []

    const readEntry = async (entry: FileSystemEntry, prefix: string) => {
      if (entry.isFile) {
        const fileEntry = entry as FileSystemFileEntry
        const file = await new Promise<File>((resolve, reject) => fileEntry.file(resolve, reject))
        const fullPath = prefix ? `${prefix}/${entry.name}` : entry.name
        results.push({ path: fullPath, file })
      } else if (entry.isDirectory) {
        const dirEntry = entry as FileSystemDirectoryEntry
        const reader = dirEntry.createReader()
        const children = await this.readAllDirEntries(reader)
        const newPrefix = prefix ? `${prefix}/${entry.name}` : entry.name
        for (const child of children) {
          await readEntry(child, newPrefix)
        }
      }
    }

    let topLevelFolderName = ""
    if (entries.length === 1 && entries[0].isDirectory) {
      topLevelFolderName = entries[0].name
    }

    for (const entry of entries) {
      await readEntry(entry, "")
    }

    if (topLevelFolderName) {
      return results.map(({ path, file }) => ({
        path: path.startsWith(`${topLevelFolderName}/`)
          ? path.slice(topLevelFolderName.length + 1)
          : path,
        file
      }))
    }

    return results
  }

  private readAllDirEntries(reader: FileSystemDirectoryReader): Promise<FileSystemEntry[]> {
    return new Promise((resolve, reject) => {
      const entries: FileSystemEntry[] = []
      const readBatch = () => {
        reader.readEntries((batch) => {
          if (batch.length === 0) {
            resolve(entries)
          } else {
            entries.push(...batch)
            readBatch()
          }
        }, reject)
      }
      readBatch()
    })
  }

  // ── Handle files once collected ───────────────────────────────

  private async handleFiles(files: { path: string; file: File }[]) {
    this.hideError()
    if (files.length === 0) return

    const totalSize = files.reduce((sum, { file }) => sum + file.size, 0)
    if (totalSize > 50 * 1024 * 1024) {
      this.showError(`Total size too large (${this.formatSize(totalSize)}, max 50MB)`)
      return
    }

    this.currentFiles = files
    this.showFileList()

    const skillMdEntry = files.find(({ path }) => path === "SKILL.md" || path.endsWith("/SKILL.md"))
    if (skillMdEntry?.file) {
      try {
        await this.parseSkillMd(skillMdEntry.file)
      } catch (e) {
        console.warn("[skill-upload] SKILL.md parse failed:", e)
      }
    }

    this.validateAndUpdate()
  }

  // ── Display ───────────────────────────────────────────────────

  private showFileList() {
    const sorted = [...this.currentFiles].sort((a, b) => a.path.localeCompare(b.path))
    const totalSize = this.currentFiles.reduce((sum, item) => {
      return sum + (item.file?.size || item.size || 0)
    }, 0)

    if (this.hasFileCountTarget) this.fileCountTarget.textContent = this.currentFiles.length.toString()
    if (this.hasFilesizeTarget) this.filesizeTarget.textContent = this.formatSize(totalSize)

    this.fileListContentTarget.innerHTML = sorted.map((item) => {
      const icon = this.fileIcon(item.path)
      const size = this.formatSize(item.file?.size || item.size || 0)
      return `<div class="flex items-center justify-between py-0.5 gap-2">
        <span class="flex items-center gap-1.5 min-w-0">
          <span class="flex-shrink-0 opacity-50">${icon}</span>
          <span class="truncate">${this.escapeHtml(item.path)}</span>
        </span>
        <span class="flex-shrink-0 text-[hsl(var(--muted-foreground))]">${size}</span>
      </div>`
    }).join("")

    this.fileListTarget.classList.remove("hidden")
  }

  private showCachedFileList() {
    this.showFileList()
  }

  // ── SKILL.md parsing ─────────────────────────────────────────

  private async parseSkillMd(file: File) {
    const content = await file.text()
    console.log("[skill-upload] Parsing SKILL.md, length:", content.length)

    const frontmatterMatch = content.match(/^---[\r\n]+([\s\S]*?)[\r\n]+---/)
    if (!frontmatterMatch) {
      console.warn("[skill-upload] No frontmatter found")
      return
    }

    const metadata: Record<string, string> = {}
    frontmatterMatch[1].split(/\r?\n/).forEach(line => {
      // Match: key: "value"  or  key: 'value'  or  key: value
      const m = line.match(/^([\w-]+):\s*"([^"]*)"\s*$/) ||
                line.match(/^([\w-]+):\s*'([^']*)'\s*$/) ||
                line.match(/^([\w-]+):\s*(.+)$/)
      if (m) metadata[m[1]] = m[2].trim()
    })

    console.log("[skill-upload] Parsed metadata:", JSON.stringify(metadata))

    // Update SKILL.md preview panel
    this.skillNameTarget.textContent = metadata.name || "-"
    this.skillVersionTarget.textContent = metadata.version || (this.hasVersionInputTarget ? this.versionInputTarget.value : "") || "-"
    this.skillDescriptionTarget.textContent = metadata.description || "-"
    this.skillMdPreviewTarget.classList.remove("hidden")

    // Auto-fill form fields from SKILL.md — always overwrite when a new folder is selected
    if (this.hasSlugInputTarget && metadata.name) {
      this.slugInputTarget.value = metadata.name.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "")
    }
    if (this.hasNameInputTarget && metadata.name) {
      this.nameInputTarget.value = metadata.name
    }
    if (this.hasVersionInputTarget && metadata.version) {
      // On edit page: only auto-fill if SKILL.md version is strictly greater than current version
      const currentVer = this.currentVersionValue
      if (!currentVer || this.compareVersions(metadata.version, currentVer) > 0) {
        this.versionInputTarget.value = metadata.version
        console.log('[skill-upload] Auto-filled version from SKILL.md:', metadata.version)
      } else {
        console.log('[skill-upload] SKILL.md version', metadata.version, 'is not greater than current', currentVer, '— keeping existing value')
      }
    }
  }

  // ── Clear ─────────────────────────────────────────────────────

  clearFiles() {
    this.currentFiles = []
    this.fileListTarget.classList.add("hidden")
    this.skillMdPreviewTarget.classList.add("hidden")
    if (this.hasZipInputTarget) this.zipInputTarget.value = ""
    this.folderInputTarget.value = ""
    this.hideError()
    this.validateAndUpdate()
  }

  resetForm() {
    this.clearFiles()
    if (this.hasSlugInputTarget) this.slugInputTarget.value = ""
    if (this.hasNameInputTarget) this.nameInputTarget.value = ""
    if (this.hasVersionInputTarget) this.versionInputTarget.value = ""
    if (this.hasTagsInputTarget) this.tagsInputTarget.value = ""
    if (this.hasChangelogInputTarget) this.changelogInputTarget.value = ""
    this.validateAndUpdate()
  }

  // ── Validation ────────────────────────────────────────────────

  private validateAndUpdate() {
    const valid = this.validateForm()
    console.log('[skill-upload] Validation result:', valid)
    if (this.hasSubmitTarget) {
      this.submitTarget.disabled = !valid
      console.log('[skill-upload] Submit button disabled:', this.submitTarget.disabled)
    }
  }

  private validateForm(): boolean {
    const errors: string[] = []

    console.log('[skill-upload] Validating form...')
    console.log('[skill-upload] slugInput value:', this.hasSlugInputTarget ? this.slugInputTarget.value : 'N/A')
    console.log('[skill-upload] nameInput value:', this.hasNameInputTarget ? this.nameInputTarget.value : 'N/A')
    console.log('[skill-upload] versionInput value:', this.hasVersionInputTarget ? this.versionInputTarget.value : 'N/A')
    console.log('[skill-upload] currentFiles.length:', this.currentFiles.length)
    console.log('[skill-upload] Has file objects:', this.currentFiles.some(f => f.file))

    if (this.hasSlugInputTarget && !this.slugInputTarget.value.trim()) {
      errors.push("Slug is required.")
      console.log('[skill-upload] ✗ Slug validation failed')
    } else if (this.hasSlugInputTarget && !/^[a-z0-9][a-z0-9-]*$/.test(this.slugInputTarget.value.trim())) {
      errors.push("Slug must be lowercase letters, numbers, hyphens.")
      console.log('[skill-upload] ✗ Slug format validation failed')
    }

    if (this.hasNameInputTarget && !this.nameInputTarget.value.trim()) {
      errors.push("Display name is required.")
      console.log('[skill-upload] ✗ Name validation failed')
    }

    if (this.hasVersionInputTarget) {
      const v = this.versionInputTarget.value.trim()
      if (!v) {
        errors.push("Version is required.")
        console.log('[skill-upload] ✗ Version empty')
      } else if (!/^\d+\.\d+\.\d+/.test(v)) {
        errors.push("Version must follow semver (e.g. 1.0.0).")
        console.log('[skill-upload] ✗ Version format invalid:', v)
      }
    }

    // Check if we have actual File objects, not just cached metadata
    const hasActualFiles = this.currentFiles.length > 0 && this.currentFiles.some(f => f.file)
    if (!hasActualFiles) {
      errors.push("Please upload skill files.")
      console.log('[skill-upload] ✗ No files with File objects')
    }

    console.log('[skill-upload] Validation errors:', errors)

    if (this.hasValidationMessagesTarget) {
      if (errors.length > 0) {
        this.validationMessagesTarget.innerHTML = errors.map(e =>
          `<p class="text-[hsl(var(--destructive))] text-sm">${e}</p>`
        ).join("")
      } else {
        this.validationMessagesTarget.innerHTML = `<p class="text-[hsl(var(--primary))] text-sm">✓ All validations passed.</p>`
      }
    }

    return errors.length === 0
  }

  // ── Error ─────────────────────────────────────────────────────

  private showError(message: string) {
    if (!this.hasErrorTarget || !this.hasErrorMessageTarget) return
    this.errorMessageTarget.textContent = message
    this.errorTarget.classList.remove("hidden")
    this.validateAndUpdate()
  }

  private hideError() {
    if (this.hasErrorTarget) this.errorTarget.classList.add("hidden")
  }

  // ── Helpers ───────────────────────────────────────────────────

  private stripOuterFolder(path: string): string {
    const parts = path.split("/")
    return parts.length > 1 ? parts.slice(1).join("/") : path
  }

  private fileIcon(name: string): string {
    const ext = name.split(".").pop()?.toLowerCase() || ""
    const icons: Record<string, string> = {
      md: "📄", txt: "📄", json: "📋", yaml: "📋", yml: "📋",
      csv: "📊", js: "📜", ts: "📜", py: "🐍", rb: "💎", sh: "⚙️",
      html: "🌐", css: "🎨", xml: "📋"
    }
    return icons[ext] || "📄"
  }

  private escapeHtml(str: string): string {
    return str.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
  }

  private formatSize(bytes: number): string {
    if (bytes < 1024) return `${bytes} B`
    if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`
    return `${(bytes / (1024 * 1024)).toFixed(1)} MB`
  }

  // Returns positive if a > b, negative if a < b, 0 if equal
  private compareVersions(a: string, b: string): number {
    const pa = a.split('.').map(Number)
    const pb = b.split('.').map(Number)
    for (let i = 0; i < Math.max(pa.length, pb.length); i++) {
      const diff = (pa[i] || 0) - (pb[i] || 0)
      if (diff !== 0) return diff
    }
    return 0
  }
}
