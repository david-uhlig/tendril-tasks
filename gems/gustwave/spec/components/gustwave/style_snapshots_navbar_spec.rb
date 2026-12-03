require "rails_helper"
require "gustwave/test/style_snapshots"

RSpec.describe "Gustwave::Navbar style snapshot", type: :component do
  extend Gustwave::Test::StyleSnapshots
  self.style_snapshot_dir = File.expand_path("../../fixtures/style_snapshots", __dir__)

  style_snapshot "Gustwave::Navbar" do
    slots = lambda do |navbar|
      navbar.with_brand(href: "#") { "Acme" }
      navbar.with_item_link("Home", href: "#", active: true)
      navbar.with_item_link("About", href: "#")
      navbar.with_item_mega_menu_toggle("Company")
      navbar.with_mega_menu { "Panel" }
    end

    group :look, slots:, collapse: %i[md always], solid: [ true, false ], sticky: [ true, false ] do |**args|
      Gustwave::Navbar.new(menu_id: "menu", mega_menu_id: "mega-menu", **args)
    end
  end

  style_snapshot "Gustwave::Navbars::Link" do
    group :look, collapse: %i[md always], active: [ true, false ] do |collapse:, active:|
      Gustwave::Navbars::Link.new("Home", href: "#", active:).tap { _1.apply_slot_context(collapse:) }
    end
  end
end
