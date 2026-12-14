import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="gustwave--datepicker"
/**
 * This Stimulus controller, `DatepickerController`, serves the calendars of Gustwave::Form::Datepicker
 * and Gustwave::Form::InlineDatepicker.
 *
 * - The component renders the locale as the `locale` value and its name as `datepicker-language`,
 *   which Flowbite passes on to flowbite-datepicker. The inline calendar only has a locale outside English.
 * - flowbite-datepicker keeps its locales in the static `Datepicker.locales`, but Flowbite's bundle
 *   only exposes its own wrapper. The controller reaches the list through the wrapper's
 *   `getDatepickerInstance().constructor`, which Flowbite doesn't document. Check it after a Flowbite
 *   upgrade: if it is gone, the controller warns and the calendar stays English.
 * - Flowbite starts calendars on Turbo events, before or after this controller connects: Chrome
 *   tends to connect controllers after `turbo:load`, Firefox before it. A calendar that started
 *   before the locale was registered is switched with `setOptions`; one that starts later finds the
 *   locale and comes up in it.
 * - While it's connected, the controller listens on `window`, like Flowbite. The events reach `document`
 *   first, so a listener there would run before Flowbite has started the calendar, find none, and
 *   leave it English. On `window`, Flowbite's listeners come first, because it adds them when its
 *   module loads, before any controller connects.
 * - It keeps listening after it has found the calendar, because the app's `initFlowbite()` on
 *   `turbo:render` destroys the calendar and builds a new one on the same element. The new calendar
 *   has no locale, and an inline one has lost its date, so `apply` runs again on each event.
 * - The inline calendar writes the picked date as yyyy-mm-dd into the hidden field (`write`), and
 *   dispatches a `change` event on the field for page code. After a re-init, `apply` shows the field's
 *   date again. Before Turbo caches the page, the controller destroys the calendar and puts the date
 *   in `data-date`, so the restored page starts one calendar with the picked date.
 *
 * Usage:
 * - Added by Gustwave::Form::Datepicker and Gustwave::Form::InlineDatepicker.
 */
// The events after which Flowbite, or the app's own `initFlowbite()` call, has started calendars.
const START_EVENTS = ["turbo:load", "turbo:frame-load", "turbo:render", "turbo:after-stream-render"]

export default class extends Controller {
  static targets = ["field"]
  static values = { locale: Object }

  /**
   * Applies the locale and date now, and again whenever Flowbite or the app starts a calendar.
   */
  connect() {
    this.apply = this.apply.bind(this)
    this.beforeCache = this.beforeCache.bind(this)
    this.apply()

    START_EVENTS.forEach((event) => window.addEventListener(event, this.apply))
    document.addEventListener("turbo:before-cache", this.beforeCache)
  }

  disconnect() {
    this.stopListening()
  }

  /**
   * Registers the locale, switches the calendar to it, and shows the field's date if the calendar has none.
   * Cheap when nothing has changed, so it can run on every event.
   */
  apply() {
    const picker = this.picker()
    if (!picker) return

    if (this.hasLocaleValue) this.applyLocale(picker)
    if (this.hasFieldTarget && this.fieldTarget.value && !picker.getDate("yyyy-mm-dd")) {
      picker.setDate(this.fieldTarget.value)
    }
  }

  /**
   * Registers the locale with flowbite-datepicker and switches the calendar to it.
   */
  applyLocale(picker) {
    const locales = picker.constructor?.locales
    if (!locales || typeof picker.setOptions !== "function") {
      if (!this.warnedAboutLocales) {
        console.warn("The Gustwave datepicker can't reach flowbite-datepicker's locales, so the calendar stays English.")
        this.warnedAboutLocales = true
      }
      return
    }

    locales[this.language] ??= this.localeValue
    if (picker.config?.language !== this.language) picker.setOptions({ language: this.language })
  }

  /**
   * Writes the inline calendar's picked date into the field, and tells page code when it changes.
   * `changeDate` carries no date after Clear, which writes an empty value.
   */
  write(event) {
    if (!this.hasFieldTarget) return

    const value = event.detail?.datepicker?.getDate("yyyy-mm-dd") ?? ""
    if (value === this.fieldTarget.value) return

    this.fieldTarget.value = value
    this.fieldTarget.dispatchEvent(new Event("change", { bubbles: true }))
  }

  /**
   * Before Turbo caches the page, drops the drawn calendar from the snapshot and keeps the picked date
   * in `data-date`, so the restored page builds one calendar showing it.
   */
  beforeCache() {
    if (!this.hasFieldTarget) return

    const instances = window.FlowbiteInstances
    if (instances?.instanceExists("Datepicker", this.element.id)) {
      instances.getInstance("Datepicker", this.element.id).destroyAndRemoveInstance()
    }
    if (this.fieldTarget.value) this.element.dataset.date = this.fieldTarget.value
  }

  /**
   * @returns {object|undefined} flowbite-datepicker's calendar of this element, once Flowbite has started it.
   */
  picker() {
    const instances = window.FlowbiteInstances
    // getInstance warns about a calendar Flowbite hasn't started yet, which is expected here.
    if (!instances?.instanceExists("Datepicker", this.element.id)) return

    return instances.getInstance("Datepicker", this.element.id).getDatepickerInstance?.()
  }

  get language() {
    return this.element.getAttribute("datepicker-language")
  }

  stopListening() {
    START_EVENTS.forEach((event) => window.removeEventListener(event, this.apply))
    document.removeEventListener("turbo:before-cache", this.beforeCache)
  }
}
