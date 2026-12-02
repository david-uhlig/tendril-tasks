require "rails_helper"
require "gustwave/test/style_snapshots"

RSpec.describe "Gustwave::Skeleton style snapshot", type: :component do
  extend Gustwave::Test::StyleSnapshots
  self.style_snapshot_dir = File.expand_path("../../fixtures/style_snapshots", __dir__)

  style_snapshot "Gustwave::Skeleton" do
    group :skeleton, content: '<div class="h-2 w-48"></div>'.html_safe do
      Gustwave::Skeleton.new(class: "max-w-sm")
    end

    group :line, size: %i[sm md none], color: %i[light dark none] do |**args|
      Gustwave::Skeletons::Line.new(**args)
    end

    group :media do
      Gustwave::Skeletons::Media.new(class: "h-48")
    end

    group :media_without_icon do
      Gustwave::Skeletons::Media.new(icon: nil, class: "h-48")
    end
  end
end
