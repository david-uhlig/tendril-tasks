require "rails_helper"
require "gustwave/test/style_snapshots"

RSpec.describe "Gustwave::Dropdowns::MenuItems::InlineField style snapshot", type: :component do
  extend Gustwave::Test::StyleSnapshots
  self.style_snapshot_dir = File.expand_path("../../fixtures/style_snapshots", __dir__)

  style_snapshot "Gustwave::Dropdowns::MenuItems::InlineField" do
    group :checkbox, background_hover: [ true, false ], validation: %i[none error],
          slots: ->(item) {
            item.with_label("Email digest")
            item.with_control_checkbox
            item.with_helper_text("Once a week.")
          } do |**args|
      Gustwave::Dropdowns::MenuItems::InlineField.new(**args)
    end

    group :radio, background_hover: [ true, false ],
          slots: ->(item) {
            item.with_label("Company")
            item.with_control_radio(value: "company")
          } do |**args|
      Gustwave::Dropdowns::MenuItems::InlineField.new(**args)
    end

    group :toggle, background_hover: [ true, false ],
          slots: ->(item) {
            item.with_label("Mentions")
            item.with_control_toggle(size: :sm)
          } do |**args|
      Gustwave::Dropdowns::MenuItems::InlineField.new(**args)
    end

    group :disabled, background_hover: [ true ],
          slots: ->(item) {
            item.with_label("Email digest")
            item.with_control_checkbox(disabled: true)
          } do |**args|
      Gustwave::Dropdowns::MenuItems::InlineField.new(**args)
    end
  end
end
