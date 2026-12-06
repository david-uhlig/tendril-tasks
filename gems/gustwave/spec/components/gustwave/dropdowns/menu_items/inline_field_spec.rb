# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Dropdowns::MenuItems::InlineField, type: :component do
  def row
    page.find("div > div", match: :first)
  end

  def classes_of(node)
    class_set(node[:class])
  end

  it "is an inline field" do
    expect(described_class).to be < Gustwave::Form::InlineField
  end

  describe "row" do
    it "gets the menu's background on hover, with padding, by default" do
      render_inline(described_class.new(label: "Email digest")) { |item| item.with_control_checkbox }

      expect(classes_of(row)).to eq(class_set("flex p-2 rounded-sm hover:bg-gray-100 dark:hover:bg-gray-600"))
    end

    it "is the plain row with background_hover: false" do
      render_inline(described_class.new(label: "Email digest", background_hover: false)) { |item| item.with_control_checkbox }

      expect(classes_of(row)).to eq(class_set("flex"))
    end

    it "takes the caller's row classes" do
      render_inline(described_class.new(label: "Email digest", row_options: { class: "py-1" })) { |item| item.with_control_checkbox }

      expect(classes_of(row)).to include("p-2", "py-1", "hover:bg-gray-100")
    end
  end

  describe "label" do
    it "fills the row, so the row is its click target" do
      render_inline(described_class.new(label: "Email digest")) { |item| item.with_control_checkbox }

      expect(page).to have_css("div.grow > label.block.font-medium", text: "Email digest")
    end

    it "keeps the validation state's colors" do
      render_inline(described_class.new(label: "Email digest", validation: :error)) { |item| item.with_control_checkbox }

      expect(classes_of(page.find("label"))).to include("text-red-700")
    end
  end

  describe "control" do
    it "keeps the control's own classes" do
      render_inline(described_class.new(label: "Email digest")) { |item| item.with_control_checkbox }
      item_input = page.find("input[type='checkbox']")

      render_inline(Gustwave::Form::Checkbox.new)
      expect(classes_of(item_input)).to eq(classes_of(page.find("input[type='checkbox']")))
    end

    it "is tied to the label and the helper text" do
      render_inline(described_class.new(label: "Email digest", helper_text: "Once a week.")) { |item| item.with_control_checkbox }

      input = page.find("input[type='checkbox']")
      expect(page.find("label")[:for]).to eq(input[:id])
      expect(input["aria-describedby"]).to eq(page.find("p", text: "Once a week.")[:id])
    end

    it "is bound to the form through the field" do
      render_inline(described_class.new(:country, form: form_builder(task(country: "de")))) do |item|
        item.with_control_radio(value: "de")
      end

      expect(page).to have_css("input[type='radio'][name='task[country]'][value='de'][checked][id='task_country_de']")
      expect(page).to have_css("label[for='task_country_de']", text: "De")
    end
  end
end
