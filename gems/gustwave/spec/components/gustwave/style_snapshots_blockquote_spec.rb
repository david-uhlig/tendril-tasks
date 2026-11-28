require "rails_helper"
require "gustwave/test/style_snapshots"

RSpec.describe "Gustwave::Blockquote style snapshot", type: :component do
  extend Gustwave::Test::StyleSnapshots
  self.style_snapshot_dir = File.expand_path("../../fixtures/style_snapshots", __dir__)

  style_snapshot "Gustwave::Blockquote" do
    quote = "“Acme saved our team weeks of work.”"

    group :look, size: %i[sm md lg none], solid: [ false, true ] do |**args|
      Gustwave::Blockquote.new(quote, **args)
    end

    group :align, align: %i[none left center right] do |**args|
      Gustwave::Blockquote.new(quote, **args)
    end
  end
end
