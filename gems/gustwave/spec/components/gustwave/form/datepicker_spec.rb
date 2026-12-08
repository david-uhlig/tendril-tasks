# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Form::Datepicker, type: :component do
  def input
    page.find("input")
  end

  describe "the input" do
    it "renders a text input with the datepicker attribute" do
      render_inline(described_class.new)

      expect(input[:type]).to eq("text")
      expect(input[:datepicker]).to eq("")
    end

    it "keeps the caller's HTML attributes" do
      render_inline(described_class.new(name: "starts_on", id: "starts_on", placeholder: "Select date"))

      expect(input[:name]).to eq("starts_on")
      expect(input[:id]).to eq("starts_on")
      expect(input[:placeholder]).to eq("Select date")
    end

    it "replaces the caller's datepicker attributes with its own" do
      render_inline(described_class.new("datepicker-format": "dd/mm/yyyy", "datepicker-autohide": ""))

      expect(input["datepicker-format"]).to eq("yyyy-mm-dd")
      expect(input["datepicker-autohide"]).to be_nil
    end
  end

  describe "settings" do
    it "renders the flags as empty attributes when they are on" do
      render_inline(described_class.new(autohide: true, buttons: true, autoselect_today: true))

      expect(input["datepicker-autohide"]).to eq("")
      expect(input["datepicker-buttons"]).to eq("")
      expect(input["datepicker-autoselect-today"]).to eq("")
    end

    it "omits the flags when they are off" do
      render_inline(described_class.new(autohide: false, buttons: false, autoselect_today: false))

      expect(input["datepicker-autohide"]).to be_nil
      expect(input["datepicker-buttons"]).to be_nil
      expect(input["datepicker-autoselect-today"]).to be_nil
    end

    it "renders the title" do
      render_inline(described_class.new(title: "Pick a day"))

      expect(input["datepicker-title"]).to eq("Pick a day")
    end

    it "omits the orientation at its default, bottom" do
      render_inline(described_class.new)

      expect(input["datepicker-orientation"]).to be_nil
    end

    it "renders the orientation with a space between its parts" do
      render_inline(described_class.new(orientation: :bottom_right))

      expect(input["datepicker-orientation"]).to eq("bottom right")
    end

    it "renders the orientation of a single side" do
      render_inline(described_class.new(orientation: :top))

      expect(input["datepicker-orientation"]).to eq("top")
    end

    it "renders the format, yyyy-mm-dd by default" do
      render_inline(described_class.new)

      expect(input["datepicker-format"]).to eq("yyyy-mm-dd")
    end

    it "renders a custom format" do
      render_inline(described_class.new(format: "dd.mm.yyyy"))

      expect(input["datepicker-format"]).to eq("dd.mm.yyyy")
    end

    it "formats Date min and max dates with the custom format" do
      render_inline(described_class.new(format: "dd.mm.yyyy", min_date: Date.new(2026, 12, 1), max_date: Date.new(2027, 1, 5)))

      expect(input["datepicker-min-date"]).to eq("01.12.2026")
      expect(input["datepicker-max-date"]).to eq("05.01.2027")
    end

    it "renders String min and max dates as they are" do
      render_inline(described_class.new(min_date: "2026-12-01", max_date: "2027-01-05"))

      expect(input["datepicker-min-date"]).to eq("2026-12-01")
      expect(input["datepicker-max-date"]).to eq("2027-01-05")
    end

    it "omits the min and max dates when they are not given" do
      render_inline(described_class.new)

      expect(input["datepicker-min-date"]).to be_nil
      expect(input["datepicker-max-date"]).to be_nil
    end

    it "raises for autoselect_today without buttons in strict mode" do
      expect { described_class.new(autoselect_today: true) }
        .to raise_error(ArgumentError, /autoselect_today needs buttons: true/)
    end

    it "drops autoselect_today without buttons when Gustwave isn't strict" do
      Gustwave.strict = false
      render_inline(described_class.new(autoselect_today: true))

      expect(input["datepicker-autoselect-today"]).to be_nil
    ensure
      Gustwave.strict = nil
    end
  end

  describe "icon" do
    it "shows a calendar icon by default" do
      render_inline(described_class.new)

      expect(page).to have_css("div.relative > div.absolute > svg")
    end

    it "shows no icon with icon: nil" do
      render_inline(described_class.new(icon: nil))

      expect(page).to have_no_css("svg")
    end
  end

  describe "bound to a form" do
    let(:due_on) { Date.new(2026, 12, 24) }

    it "renders the attribute's date in the default format" do
      render_inline(described_class.new(:due_on, form: form_builder(task(due_on:))))

      expect(input[:value]).to eq("2026-12-24")
      expect(input[:name]).to eq("task[due_on]")
      expect(input[:datepicker]).to eq("")
    end

    it "renders the attribute's date in a day-first format" do
      render_inline(described_class.new(:due_on, form: form_builder(task(due_on:)), format: "dd.mm.yyyy"))

      expect(input[:value]).to eq("24.12.2026")
      expect(input["datepicker-format"]).to eq("dd.mm.yyyy")
    end

    it "keeps the caller's value over the attribute's date" do
      render_inline(described_class.new(:due_on, form: form_builder(task(due_on:)), value: "2027-01-02"))

      expect(input[:value]).to eq("2027-01-02")
    end

    it "raises for a format Rails would misread as a date" do
      expect { render_inline(described_class.new(:due_on, form: form_builder(task(due_on:)), format: "mm/dd/yyyy")) }
        .to raise_error(ArgumentError, /"mm\/dd\/yyyy".*misread/)
    end

    it "raises for a format with a two-digit year" do
      expect { render_inline(described_class.new(:due_on, form: form_builder(task(due_on:)), format: "dd.mm.yy")) }
        .to raise_error(ArgumentError, /"dd\.mm\.yy"/)
    end

    it "doesn't raise for a Rails-unsafe format when it isn't bound" do
      render_inline(described_class.new(format: "mm/dd/yyyy"))

      expect(input["datepicker-format"]).to eq("mm/dd/yyyy")
    end

    it "renders inside a Field, with the field's label and attribute" do
      render_inline(Gustwave::Form::Field.new(:due_on, form: form_builder(task(due_on:)))) do |field|
        field.with_control_renderable(described_class.new(format: "dd.mm.yyyy"))
      end

      expect(page.find("label")[:for]).to eq("task_due_on")
      expect(input[:id]).to eq("task_due_on")
      expect(input[:value]).to eq("24.12.2026")
      expect(input[:datepicker]).to eq("")
    end

    it "sets aria-invalid when the attribute has errors" do
      render_inline(described_class.new(:title, form: form_builder(invalid_task)))

      expect(input["aria-invalid"]).to eq("true")
    end

    it "doesn't set aria-invalid when the attribute has no errors" do
      render_inline(described_class.new(:title, form: form_builder(task(title: "Kickoff"))))

      expect(input["aria-invalid"]).to be_nil
    end
  end

  describe "the default format" do
    after { I18n.reload! }

    def render_in_german(date_format, component = described_class.new)
      I18n.backend.store_translations(:de, date: { formats: { default: date_format } })
      I18n.with_locale(:de) { render_inline(component) }
    end

    it "is yyyy-mm-dd for English" do
      render_inline(described_class.new)

      expect(input["datepicker-format"]).to eq("yyyy-mm-dd")
    end

    it "follows the locale's date format" do
      render_in_german("%d.%m.%Y")

      expect(input["datepicker-format"]).to eq("dd.mm.yyyy")
    end

    it "keeps unpadded days and months" do
      render_in_german("%-d.%-m.%Y")

      expect(input["datepicker-format"]).to eq("d.m.yyyy")
    end

    it "renders a bound date in the locale's format" do
      render_in_german("%d.%m.%Y", described_class.new(:due_on, form: form_builder(task(due_on: Date.new(2026, 12, 24)))))

      expect(input[:value]).to eq("24.12.2026")
    end

    it "is yyyy-mm-dd for a locale format Rails misreads" do
      render_in_german("%m/%d/%Y")

      expect(input["datepicker-format"]).to eq("yyyy-mm-dd")
    end

    it "is yyyy-mm-dd for a locale format with a month name" do
      render_in_german("%d. %B %Y")

      expect(input["datepicker-format"]).to eq("yyyy-mm-dd")
    end

    it "is yyyy-mm-dd for a locale format with a two-digit year" do
      render_in_german("%d.%m.%y")

      expect(input["datepicker-format"]).to eq("yyyy-mm-dd")
    end

    it "gives way to the caller's format" do
      render_in_german("%d.%m.%Y", described_class.new(format: "yyyy-mm-dd"))

      expect(input["datepicker-format"]).to eq("yyyy-mm-dd")
    end
  end

  describe "the calendar's locale" do
    # The fixture keeps the German names out of this file, which the spell
    # checker reads as English.
    let(:german_dates) { YAML.load_file(File.expand_path("../../../fixtures/locales/de_dates.yml", __dir__)).fetch("de").deep_symbolize_keys }
    let(:names) { german_dates[:date] }

    def locale_value
      JSON.parse(input["data-gustwave--datepicker-locale-value"])
    end

    after { I18n.reload! }

    it "leaves English to Flowbite, without a controller" do
      render_inline(described_class.new)

      expect(input["datepicker-language"]).to be_nil
      expect(input["data-controller"]).to be_nil
      expect(input[:id]).to be_nil
    end

    context "with German day and month names" do
      before { I18n.backend.store_translations(:de, german_dates) }

      it "renders the language and the controller" do
        I18n.with_locale(:de) { render_inline(described_class.new(id: "starts_on")) }

        expect(input["datepicker-language"]).to eq("de")
        expect(input["data-controller"]).to eq("gustwave--datepicker")
        expect(input[:id]).to eq("starts_on")
      end

      it "renders the locale from the date translations and its own" do
        I18n.with_locale(:de) { render_inline(described_class.new) }

        expect(locale_value).to eq(
          "days" => names[:day_names],
          "daysShort" => names[:abbr_day_names],
          "daysMin" => names[:abbr_day_names].map { _1.first(2) },
          "months" => names[:month_names].compact,
          "monthsShort" => names[:abbr_month_names].compact,
          "today" => "Heute",
          "clear" => "Löschen",
          "weekStart" => 1
        )
      end

      it "keeps the caller's controllers" do
        I18n.with_locale(:de) { render_inline(described_class.new(data: { controller: "acme" })) }

        expect(input["data-controller"]).to eq("acme gustwave--datepicker")
      end

      it "gives an input without an ID one, for the controller to find the calendar" do
        I18n.with_locale(:de) { render_inline(described_class.new) }

        expect(input[:id]).to match(/\Adatepicker-[a-z0-9]{8}\z/)
      end

      it "keeps the ID of a bound input" do
        I18n.with_locale(:de) { render_inline(described_class.new(:due_on, form: form_builder(task))) }

        expect(input[:id]).to eq("task_due_on")
      end
    end

    it "keeps the English calendar for a locale without day names" do
      I18n.with_locale(:de) { render_inline(described_class.new) }

      expect(input["datepicker-language"]).to be_nil
      expect(input["data-controller"]).to be_nil
    end

    it "keeps the English calendar for a locale missing one list of names" do
      I18n.backend.store_translations(:de, date: german_dates[:date].except(:abbr_day_names))

      I18n.with_locale(:de) { render_inline(described_class.new) }

      expect(input["datepicker-language"]).to be_nil
    end
  end
end
