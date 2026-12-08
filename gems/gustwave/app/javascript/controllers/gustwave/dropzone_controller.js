import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="gustwave--dropzone"
/**
 * This Stimulus controller, `DropzoneController`, highlights a Gustwave::Form::Dropzone while files
 * are dragged over it, and lists the chosen file names in its files target.
 *
 * - The file input covers the whole box, so the browser puts dropped files into the input and fires
 *   `change` on its own. This controller never cancels drag or drop events and never sets
 *   `input.files`, which keeps the native drop working. Active Storage direct uploads read
 *   `input.files` on submit, so they work the same way.
 * - The files target is an `aria-live` region, so screen readers announce the chosen names.
 *
 * Usage:
 * - Added by Gustwave::Form::Dropzone.
 */
export default class extends Controller {
  static targets = ["input", "files"]

  /**
   * Resets the drag counter and lists the files already in the input, which survive a back navigation.
   */
  connect() {
    this.dragDepth = 0
    this.showFiles()
  }

  /**
   * Highlights the box when files are dragged into it. Drags without files, and drags onto a disabled
   * input, are ignored.
   *
   * @param {DragEvent} event
   */
  dragEnter(event) {
    if (this.inputTarget.disabled) return
    if (!event.dataTransfer?.types?.includes("Files")) return

    this.dragDepth++
    this.element.dataset.dragover = ""
  }

  /**
   * Counts the drag leaving the box, because dragenter and dragleave also fire for child elements.
   * The highlight is removed once the drag has left the box for good.
   */
  dragLeave() {
    this.dragDepth = Math.max(0, this.dragDepth - 1)
    if (this.dragDepth === 0) delete this.element.dataset.dragover
  }

  /**
   * Removes the highlight after a drop. The browser's own drop has already filled the input.
   */
  drop() {
    this.dragDepth = 0
    delete this.element.dataset.dragover
  }

  /**
   * Lists the names of the chosen files as a conjunction in the user's language, or empties the
   * files target when no files are chosen.
   */
  showFiles() {
    if (!this.hasFilesTarget) return

    const names = Array.from(this.inputTarget.files || []).map((file) => file.name)
    this.filesTarget.textContent = new Intl.ListFormat(document.documentElement.lang || undefined, { type: "conjunction" }).format(names)
  }

  /**
   * Removes the highlight when the controller is removed from the page.
   */
  disconnect() {
    delete this.element.dataset.dragover
  }
}
