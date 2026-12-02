require "rails_helper"

RSpec.describe Gustwave::Skeletons::Line, type: :component do
  with_options selector: "div" do
    it_behaves_like "a component with configurable html attributes"
  end

  context "with default options" do
    before(:each) do
      render_inline(described_class.new)
    end

    it "renders an empty div" do
      expect(rendered_content).to have_selector("div:empty", count: 1)
    end

    it "renders the small height" do
      expect(rendered_content).to have_selector("div.h-2")
    end

    it "renders the light background" do
      expect(rendered_content).to have_selector("div.bg-gray-200.dark\\:bg-gray-700")
    end

    it "renders a rounded shape" do
      expect(rendered_content).to have_selector("div.rounded-full")
    end
  end

  context "with size :md" do
    it "renders the medium height" do
      render_inline(described_class.new(size: :md))

      expect(rendered_content).to have_selector("div.h-2\\.5")
      expect(rendered_content).not_to have_selector("div.h-2")
    end
  end

  context "with size :none" do
    it "drops the height" do
      render_inline(described_class.new(size: :none))

      expect(rendered_content).not_to have_selector("div[class*='h-']")
      expect(rendered_content).to have_selector("div.rounded-full.bg-gray-200")
    end
  end

  context "with color :dark" do
    it "renders the dark background" do
      render_inline(described_class.new(color: :dark))

      expect(rendered_content).to have_selector("div.bg-gray-300.dark\\:bg-gray-600")
      expect(rendered_content).not_to have_selector("div.bg-gray-200")
    end
  end

  context "with color :none" do
    it "drops the rounded shape and the colors" do
      render_inline(described_class.new(color: :none))

      expect(rendered_content).not_to have_selector("div.rounded-full")
      expect(rendered_content).not_to have_selector("div[class*='bg-']")
      expect(rendered_content).not_to have_selector("div[class*='dark:bg-']")
    end

    it "keeps the height" do
      render_inline(described_class.new(color: :none))

      expect(rendered_content).to have_selector("div.h-2")
    end
  end

  context "with caller classes" do
    it "keeps the caller's width class" do
      render_inline(described_class.new(class: "w-24"))

      expect(rendered_content).to have_selector("div.w-24")
    end

    it "lets the caller's dark background override the component's" do
      render_inline(described_class.new(size: :md, color: :dark, class: "w-24 dark:bg-gray-700"))

      expect(rendered_content).to have_selector("div.h-2\\.5.w-24.bg-gray-300.dark\\:bg-gray-700")
      expect(rendered_content).not_to have_selector("div.dark\\:bg-gray-600")
    end
  end

  context "with an unknown option value" do
    it "raises for an unknown size when Gustwave is strict" do
      expect { described_class.new(size: :xl) }
        .to raise_error(Gustwave::Options::UnknownValueError, /Unknown value :xl for :size/)
    end

    it "raises for an unknown color when Gustwave is strict" do
      expect { described_class.new(color: :red) }
        .to raise_error(Gustwave::Options::UnknownValueError, /Unknown value :red for :color/)
    end
  end
end
