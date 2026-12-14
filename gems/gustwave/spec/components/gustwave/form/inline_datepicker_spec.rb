# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Form::InlineDatepicker, type: :component do
  def calendar = page.find("div[role='group']")

  def input = page.find("input[type='hidden']", visible: :all)

  def locale_value
    JSON.parse(calendar["data-gustwave--datepicker-locale-value"])
  end

  describe "the calendar" do
    it "renders a group with the inline calendar and the datepicker controller" do
      render_inline(described_class.new)

      expect(calendar["inline-datepicker"]).to eq("")
      expect(calendar["datepicker-format"]).to eq("yyyy-mm-dd")
      expect(calendar["data-controller"]).to eq("gustwave--datepicker")
      expect(calendar["data-action"]).to eq("changeDate->gustwave--datepicker#write")
    end

    it "renders a unique generated ID when the input has none" do
      render_inline(described_class.new)
      first = calendar[:id]

      render_inline(described_class.new)

      expect(first).to start_with("inline-datepicker")
      expect(calendar[:id]).to start_with("inline-datepicker")
      expect(calendar[:id]).not_to eq(first)
    end

    it "renders the flags only when they are on" do
      render_inline(described_class.new(buttons: true, autoselect_today: true))

      expect(calendar["datepicker-buttons"]).to eq("")
      expect(calendar["datepicker-autoselect-today"]).to eq("")
    end

    it "omits the flags when they are off" do
      render_inline(described_class.new(buttons: false, autoselect_today: false))

      expect(calendar["datepicker-buttons"]).to be_nil
      expect(calendar["datepicker-autoselect-today"]).to be_nil
    end

    it "drops autoselect_today without buttons when Gustwave isn't strict" do
      Gustwave.strict = false
      render_inline(described_class.new(autoselect_today: true))

      expect(calendar["datepicker-autoselect-today"]).to be_nil
    ensure
      Gustwave.strict = nil
    end

    it "raises for autoselect_today without buttons in strict mode" do
      expect { described_class.new(autoselect_today: true) }
        .to raise_error(ArgumentError, /autoselect_today needs buttons: true/)
    end

    it "renders min and max dates from Dates, formatted as yyyy-mm-dd" do
      render_inline(described_class.new(min_date: Date.new(2026, 12, 1), max_date: Date.new(2027, 1, 5)))

      expect(calendar["datepicker-min-date"]).to eq("2026-12-01")
      expect(calendar["datepicker-max-date"]).to eq("2027-01-05")
    end

    it "renders String min and max dates as they are" do
      render_inline(described_class.new(min_date: "2026-12-01", max_date: "2027-01-05"))

      expect(calendar["datepicker-min-date"]).to eq("2026-12-01")
      expect(calendar["datepicker-max-date"]).to eq("2027-01-05")
    end

    it "renders the title" do
      render_inline(described_class.new(title: "Pick a day"))

      expect(calendar["datepicker-title"]).to eq("Pick a day")
    end

    it "sets aria-invalid on the calendar for the error state" do
      render_inline(described_class.new(validation: :error))

      expect(calendar["aria-invalid"]).to eq("true")
      expect(input["aria-invalid"]).to be_nil
    end

    it "doesn't set aria-invalid for the none and success states" do
      render_inline(described_class.new(validation: :success))

      expect(calendar["aria-invalid"]).to be_nil
    end

    it "puts calendar_options on the calendar and options on the input" do
      render_inline(described_class.new(name: "due_on", id: "due_on", class: "input-class",
                                        calendar_options: { class: "calendar-class", aria: { label: "Due date" } }))

      expect(calendar[:class]).to eq("calendar-class")
      expect(calendar["aria-label"]).to eq("Due date")
      expect(input[:class]).to eq("input-class")
      expect(input[:name]).to eq("due_on")
      expect(calendar[:class]).not_to include("input-class")
    end

    it "renders the German locale and the language" do
      german_dates = YAML.load_file(File.expand_path("../../../fixtures/locales/de_dates.yml", __dir__)).fetch("de")
      I18n.backend.store_translations(:de, german_dates)

      I18n.with_locale(:de) { render_inline(described_class.new) }

      expect(calendar["datepicker-language"]).to eq("de")
      expect(calendar["data-controller"]).to eq("gustwave--datepicker")
      expect(locale_value).to include("today" => "Heute", "clear" => "Löschen", "weekStart" => 1)
    ensure
      I18n.reload!
    end

    it "renders no locale and no language in English" do
      render_inline(described_class.new)

      expect(calendar["datepicker-language"]).to be_nil
      expect(calendar["data-gustwave--datepicker-locale-value"]).to be_nil
    end

    it "is not labelable" do
      expect(described_class.new).not_to be_labelable
    end
  end

  describe "the hidden input" do
    it "renders a hidden input in the calendar with the datepicker's field target" do
      render_inline(described_class.new(name: "task[due_on]", id: "task_due_on"))

      expect(calendar).to have_css("input[type='hidden'][name='task[due_on]'][id='task_due_on']", visible: :all)
      expect(input["data-gustwave--datepicker-target"]).to eq("field")
    end

    it "keeps the caller's data on the input" do
      render_inline(described_class.new(name: "due_on", data: { action: "change->acme#run" }))

      expect(input["data-action"]).to eq("change->acme#run")
      expect(input["data-gustwave--datepicker-target"]).to eq("field")
    end

    it "renders the value given as a String" do
      render_inline(described_class.new(name: "due_on", id: "due_on", value: "2026-12-24"))

      expect(input[:value]).to eq("2026-12-24")
      expect(calendar["data-date"]).to eq("2026-12-24")
    end

    it "renders the value given as a Date" do
      render_inline(described_class.new(name: "due_on", id: "due_on", value: Date.new(2026, 12, 24)))

      expect(input[:value]).to eq("2026-12-24")
      expect(calendar["data-date"]).to eq("2026-12-24")
    end
  end

  describe "bound to a form" do
    let(:due_on) { Date.new(2026, 12, 24) }

    it "renders the hidden input bound to the attribute, with the ISO value" do
      render_inline(described_class.new(:due_on, form: form_builder(task(due_on:))))

      expect(input[:name]).to eq("task[due_on]")
      expect(input[:id]).to eq("task_due_on")
      expect(input[:value]).to eq("2026-12-24")
      expect(input["data-gustwave--datepicker-target"]).to eq("field")
    end

    it "names the calendar after the input's ID, and dates it with the attribute's date" do
      render_inline(described_class.new(:due_on, form: form_builder(task(due_on:))))

      expect(calendar[:id]).to eq("task_due_on_calendar")
      expect(calendar["data-date"]).to eq("2026-12-24")
    end

    it "lets the caller's value win over the attribute's date" do
      render_inline(described_class.new(:due_on, form: form_builder(task(due_on:)), value: "2027-01-02"))

      expect(input[:value]).to eq("2027-01-02")
      expect(calendar["data-date"]).to eq("2027-01-02")
    end

    it "renders no date for an empty attribute" do
      render_inline(described_class.new(:due_on, form: form_builder(task)))

      expect(input[:value]).to be_nil
      expect(calendar["data-date"]).to be_nil
    end

    it "renders a bound German calendar in the locale" do
      german_dates = YAML.load_file(File.expand_path("../../../fixtures/locales/de_dates.yml", __dir__)).fetch("de")
      I18n.backend.store_translations(:de, german_dates)

      I18n.with_locale(:de) { render_inline(described_class.new(:due_on, form: form_builder(task(due_on:)))) }

      expect(calendar["datepicker-language"]).to eq("de")
      expect(input[:value]).to eq("2026-12-24")
    ensure
      I18n.reload!
    end

    it "sets aria-invalid on the calendar when the attribute has errors" do
      render_inline(described_class.new(:title, form: form_builder(invalid_task)))

      expect(calendar["aria-invalid"]).to eq("true")
      expect(input["aria-invalid"]).to be_nil
    end

    it "renders inside a Field, labelled by the field's label and described by its helper text" do
      render_inline(Gustwave::Form::Field.new(:due_on, form: form_builder(task(due_on:)), label: "Due on",
                                                       helper_text: "Pick a day.")) do |field|
        field.with_control_renderable(described_class.new)
      end

      label = page.find("label")
      helper = page.find("p", text: "Pick a day.")
      expect(label[:id]).to be_present
      expect(label[:for]).to be_nil
      expect(calendar["aria-labelledby"]).to eq(label[:id])
      expect(calendar["aria-describedby"]).to eq(helper[:id])
    end
  end
end
