import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="gustwave--datepicker"
/**
 * This Stimulus controller, `DatepickerController`, gives the calendar of a Gustwave::Form::Datepicker
 * a locale other than English, which is the only one Flowbite ships.
 *
 * - The component renders the locale as the `locale` value and its name as `datepicker-language`,
 *   which Flowbite passes on to flowbite-datepicker.
 * - flowbite-datepicker keeps its locales in the static `Datepicker.locales`, but Flowbite's bundle
 *   only exposes its own wrapper. The controller reaches the list through the wrapper's
 *   `getDatepickerInstance().constructor`, which Flowbite doesn't document. Check it after a Flowbite
 *   upgrade: if it is gone, the controller warns and the calendar stays English.
 * - Flowbite starts calendars on Turbo events, before or after this controller connects: Chrome
 *   tends to connect controllers after `turbo:load`, Firefox before it. A calendar that started
 *   before the locale was registered is switched with `setOptions`; one that starts later finds the
 *   locale and comes up in it.
 * - While it waits, the controller listens on `window`, like Flowbite. The events reach `document`
 *   first, so a listener there would run before Flowbite has started the calendar, find none, and
 *   leave it English. On `window`, Flowbite's listeners come first, because it adds them when its
 *   module loads, before any controller connects.
 *
 * Usage:
 * - Added by Gustwave::Form::Datepicker.
 */
// The events after which Flowbite, or the app's own `initFlowbite()` call, has started calendars.
const START_EVENTS = ["turbo:load", "turbo:frame-load", "turbo:render", "turbo:after-stream-render"]

export default class extends Controller {
  static values = { locale: Object }

  /**
   * Applies the locale now, or once Flowbite has started the calendar.
   */
  connect() {
    this.apply = this.apply.bind(this)
    if (this.apply()) return

    START_EVENTS.forEach((event) => window.addEventListener(event, this.apply))
  }

  disconnect() {
    this.stopWaiting()
  }

  /**
   * Registers the locale and switches the calendar to it.
   *
   * @returns {boolean} whether Flowbite's calendar existed, so there is nothing left to wait for.
   */
  apply() {
    const picker = this.picker()
    if (!picker) return false

    this.stopWaiting()
    const locales = picker.constructor?.locales
    if (!locales || typeof picker.setOptions !== "function") {
      console.warn("Gustwave::Form::Datepicker can't reach flowbite-datepicker's locales, so the calendar stays English.")
      return true
    }

    locales[this.language] ??= this.localeValue
    if (picker.config?.language !== this.language) picker.setOptions({ language: this.language })
    return true
  }

  /**
   * @returns {object|undefined} flowbite-datepicker's calendar of this input, once Flowbite has started it.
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

  stopWaiting() {
    START_EVENTS.forEach((event) => window.removeEventListener(event, this.apply))
  }
}
