require "rails_helper"

RSpec.describe Gustwave::Skeletons::Media, type: :component do
  with_options selector: "div" do
    it_behaves_like "a component with configurable html attributes"
  end

  def icon_paths(selector = "svg")
    Nokogiri::HTML.fragment(rendered_content).at_css(selector).css("path").map { _1["d"] }
  end

  def paths_of(icon)
    render_inline(Gustwave::Icon.new(icon, theme: :solid))
    icon_paths
  end

  context "with default options" do
    before(:each) do
      render_inline(described_class.new)
    end

    it "renders the gray box" do
      expect(rendered_content).to have_selector("div.flex.items-center.justify-center.bg-gray-300.dark\\:bg-gray-700")
    end

    it "renders the default image icon" do
      expect(rendered_content).to have_selector("div > svg", count: 1)
    end

    it "hides the icon from screen readers" do
      expect(rendered_content).to have_selector("svg[aria-hidden='true']")
    end

    it "sizes the icon" do
      expect(rendered_content).to have_selector("svg.w-10.h-10.text-gray-200.dark\\:text-gray-600")
    end

    it "renders the solid image icon" do
      expected = paths_of(:image)

      render_inline(described_class.new)

      expect(expected).not_to be_empty
      expect(icon_paths).to eq expected
      expect(rendered_content).to have_selector("svg[fill='currentColor']")
    end
  end

  context "with icon: :file_video" do
    it "renders the file_video icon" do
      expected = paths_of(:file_video)

      render_inline(described_class.new(icon: :file_video, class: "h-56 rounded-lg"))

      expect(icon_paths).to eq expected
      expect(rendered_content).to have_selector("div > svg", count: 1)
    end

    it "does not render the default image icon" do
      default = paths_of(:image)

      render_inline(described_class.new(icon: :file_video))

      expect(icon_paths).not_to eq default
    end
  end

  context "with icon: nil" do
    it "renders no svg" do
      render_inline(described_class.new(icon: nil, class: "h-48"))

      expect(rendered_content).not_to have_selector("svg")
      expect(rendered_content).to have_selector("div.bg-gray-300.h-48", count: 1)
    end
  end

  context "with a visual icon set in the block" do
    it "replaces the default icon" do
      render_inline(described_class.new(class: "h-48")) { |media| media.with_visual_icon(:camera_photo) }

      expect(rendered_content).to have_selector("div > svg", count: 1)
      expect(icon_paths).to eq paths_of(:camera_photo)
    end
  end

  context "with caller classes" do
    it "merges the caller's classes on the root" do
      render_inline(described_class.new(class: "h-56 rounded-lg"))

      expect(rendered_content).to have_selector("div.h-56.rounded-lg.bg-gray-300")
    end
  end
end
