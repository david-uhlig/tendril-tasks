require "rails_helper"
require "gustwave/test/style_snapshots"

RSpec.describe "Gustwave::Accordion style snapshot", type: :component do
  extend Gustwave::Test::StyleSnapshots
  self.style_snapshot_dir = File.expand_path("../../fixtures/style_snapshots", __dir__)

  style_snapshot "Gustwave::Accordion" do
    group :look, style: %i[default divided], always_open: [ false, true ],
          slots: ->(accordion) {
            accordion.with_item("First", open: true) { |item| item.with_panel { "First content" } }
            accordion.with_item("Second", open: true) { |item| item.with_panel { "Second content" } }
            accordion.with_item("Third") { |item| item.with_panel { "Third content" } }
          } do |**args|
      Gustwave::Accordion.new(id: "accordion", **args)
    end

    group :single, style: %i[default divided],
          slots: ->(accordion) { accordion.with_item("Only") { |item| item.with_panel { "Only content" } } } do |**args|
      Gustwave::Accordion.new(id: "accordion", **args)
    end

    group :heading_tag, heading_tag: %i[h1 h2 h3 h4 h5 h6],
          slots: ->(accordion) { accordion.with_item("Only", open: true) { |item| item.with_panel { "Only content" } } } do |**args|
      Gustwave::Accordion.new(id: "accordion", **args)
    end

    group :state_classes, active_class: [ nil, "bg-blue-100 text-blue-600" ], inactive_class: [ nil, "text-slate-500" ],
          slots: ->(accordion) {
            accordion.with_item("First", open: true) { |item| item.with_panel { "First content" } }
            accordion.with_item("Second") { |item| item.with_panel { "Second content" } }
          } do |**args|
      Gustwave::Accordion.new(id: "accordion", **args)
    end
  end

  style_snapshot "Gustwave::Accordions::Item" do
    group :look, style: %i[default divided], position: %i[only first middle last], open: [ true, false ],
          slots: ->(item) { item.with_panel { "Content" } } do |style:, position:, open:|
      Gustwave::Accordions::Item.new("Title", open:).tap do |item|
        item.apply_slot_context(position:, style:, heading_tag: :h2, open:,
                                classes: { active: "bg-gray-100 text-gray-900", inactive: "text-gray-500" },
                                ids: { heading: "heading", body: "body" })
      end
    end

    group :parts, arrow: [ :chevron_up_compact, nil ], open: [ true, false ],
          slots: ->(item) {
            item.with_trailing_visual_icon(:question_circle)
            item.with_panel(class: "bg-gray-50", content_options: { class: "text-sm" }) { "Content" }
          } do |arrow:, open:|
      Gustwave::Accordions::Item.new("Title", arrow:, open:).tap do |item|
        item.apply_slot_context(position: :first, style: :default, heading_tag: :h2, open:,
                                classes: { active: "bg-gray-100 text-gray-900", inactive: "text-gray-500" },
                                ids: { heading: "heading", body: "body" })
      end
    end
  end
end
