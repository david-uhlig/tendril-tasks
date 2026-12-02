require "rails_helper"
require "gustwave/test/style_snapshots"

RSpec.describe "Gustwave::HorizontalLine style snapshot", type: :component do
  extend Gustwave::Test::StyleSnapshots
  self.style_snapshot_dir = File.expand_path("../../fixtures/style_snapshots", __dir__)

  style_snapshot "Gustwave::HorizontalLine" do
    group :look, shape: %i[default trimmed squared none], text: [ nil, "or" ] do |shape:, text:|
      Gustwave::HorizontalLine.new(text, shape:)
    end
  end
end
