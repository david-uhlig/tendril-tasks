require "rails_helper"

RSpec.describe Gustwave::Skeleton, type: :component do
  with_options selector: "div" do
    it_behaves_like "a component with configurable html attributes"
  end

  context "with default options" do
    before(:each) do
      render_inline(described_class.new) { '<div class="h-2 w-48"></div>'.html_safe }
    end

    it "renders a div with the status role" do
      expect(rendered_content).to have_selector("div[role='status']")
    end

    it "pulses" do
      expect(rendered_content).to have_selector("div.animate-pulse")
    end

    it "renders the block content" do
      expect(rendered_content).to have_selector("div[role='status'] > div.h-2.w-48")
    end

    it "renders the block content before the sr-only label" do
      expect(rendered_content).to have_selector("div[role='status'] > div.h-2 + span.sr-only")
    end

    it "labels the skeleton with the default text" do
      expect(rendered_content).to have_selector("span.sr-only", exact_text: "Loading ...")
    end
  end

  context "with the default text in German" do
    it "labels the skeleton in German" do
      I18n.with_locale(:de) { render_inline(described_class.new) }

      expect(rendered_content).to have_selector("span.sr-only", exact_text: "Lädt ...")
    end
  end

  context "with text argument" do
    it "renders the text as the screen reader label" do
      render_inline(described_class.new("Loading tasks ..."))

      expect(rendered_content).to have_selector("div[role='status'] > span.sr-only", exact_text: "Loading tasks ...")
    end

    it "does not render the default label" do
      render_inline(described_class.new("Loading tasks ..."))

      expect(rendered_content).not_to have_content("Loading ...")
    end
  end

  context "with caller classes" do
    it "merges the caller's classes with the pulse" do
      render_inline(described_class.new(class: "max-w-sm"))

      expect(rendered_content).to have_selector("div.animate-pulse.max-w-sm")
    end

    it "replaces the pulse with animate-none" do
      render_inline(described_class.new(class: "animate-none"))

      expect(rendered_content).to have_selector("div.animate-none")
      expect(rendered_content).not_to have_selector("div.animate-pulse")
    end
  end

  context "with html attributes" do
    it "passes the attributes to the root" do
      render_inline(described_class.new(data: { testid: "loading" }, aria: { busy: "true" }))

      expect(rendered_content).to have_selector("div[role='status'][data-testid='loading'][aria-busy='true']")
    end
  end
end
