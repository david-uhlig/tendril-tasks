# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Heading, type: :component do
  it "renders the given tag" do
    render_inline(described_class.new("Title", tag: :h3))

    expect(page).to have_selector("h3#title", text: "Title")
  end

  it "defaults to h2 when no tag is given" do
    render_inline(described_class.new("Title"))

    expect(page).to have_selector("h2", text: "Title")
  end

  it "defaults to h2 for a nil tag" do
    render_inline(described_class.new("Title", tag: nil))

    expect(page).to have_selector("h2", text: "Title")
  end

  describe "size" do
    it "derives the size from the tag" do
      render_inline(described_class.new("Title", tag: :h4))

      expect(page).to have_selector("h4.text-2xl")
    end

    it "sizes an h6 a step below an h5" do
      render_inline(described_class.new("Title", tag: :h6))

      expect(page).to have_selector("h6.text-lg.font-bold")
      expect(page).not_to have_selector("h6.text-xl")
    end

    it "derives the size from the fallback tag" do
      render_inline(described_class.new("Title", tag: nil))

      expect(page).to have_selector("h2.text-4xl")
    end

    it "keeps an explicit size" do
      render_inline(described_class.new("Title", tag: :h1, size: :xs))

      expect(page).to have_selector("h1.text-xl")
    end

    it "renders the sm and xs sizes in bold" do
      render_inline(described_class.new("Title", tag: :h2, size: :sm))

      expect(page).to have_selector("h2.text-2xl.font-bold")

      render_inline(described_class.new("Title", tag: :h2, size: :xs))

      expect(page).to have_selector("h2.text-xl.font-bold")
    end

    it "keeps the color without size classes" do
      render_inline(described_class.new("Title", size: :none, class: "text-lg"))

      expect(page.find("h2")[:class].split).to contain_exactly("text-gray-900", "dark:text-white", "text-lg")
    end
  end

  describe "color" do
    it "defaults to near-black, white in dark mode" do
      render_inline(described_class.new("Title"))

      expect(page).to have_selector("h2.text-gray-900.dark\\:text-white")
    end

    it "keeps the size without color classes" do
      render_inline(described_class.new("Title", color: :none, size: :sm, class: "text-blue-600"))

      expect(page.find("h2")[:class].split).to contain_exactly("text-2xl", "font-bold", "text-blue-600")
    end

    it "renders no classes with neither color nor size" do
      render_inline(described_class.new("Title", color: :none, size: :none))

      expect(page.find("h2")[:class]).to be_blank
    end
  end

  describe "id" do
    it "falls back when the text produces an empty id" do
      render_inline(described_class.new("???", tag: :h2))

      expect(page).to have_selector("h2[id^='heading-']")
    end

    it "makes the fallback id unique" do
      ids = 2.times.map do
        render_inline(described_class.new("???", tag: :h2)).css("h2").first["id"]
      end

      expect(ids.uniq.size).to eq(2)
    end

    it "derives the id from the text" do
      render_inline(described_class.new("Getting Started", tag: :h2))

      expect(page).to have_selector("h2#getting-started")
    end

    it "derives the id from the content block" do
      render_inline(described_class.new(tag: :h2)) { "From a Block" }

      expect(page).to have_selector("h2#from-a-block")
    end

    it "strips tags from the id" do
      render_inline(described_class.new(tag: :h2)) { "Hello <em>World</em>".html_safe }

      expect(page).to have_selector("h2#hello-world")
    end

    it "keeps an explicit id" do
      render_inline(described_class.new("Title", tag: :h2, id: "custom"))

      expect(page).to have_selector("h2#custom")
    end

    describe "on a page with repeated headings" do
      def render_page(*headings)
        render_inline(TestPage.new(headings))
      end

      before do
        stub_const("TestPage", Class.new(ViewComponent::Base) do
          def initialize(headings)
            @headings = headings
          end

          def call
            safe_join(@headings.map { render _1 })
          end
        end)
      end

      it "numbers a repeated text's id" do
        render_page(*3.times.map { described_class.new("Details") })

        expect(page.all("h2").map { _1[:id] }).to eq(%w[details details-1 details-2])
      end

      it "doesn't take an explicit id" do
        render_page(described_class.new("Custom", id: "details"), described_class.new("Details"))

        expect(page.all("h2").map { _1[:id] }).to eq(%w[details details-1])
      end

      it "skips a number an explicit id took" do
        render_page(described_class.new("Details"), described_class.new("Custom", id: "details-1"), described_class.new("Details"))

        expect(page.all("h2").map { _1[:id] }).to eq(%w[details details-1 details-2])
      end

      it "starts over on another page" do
        2.times { render_inline(described_class.new("Details")) }

        expect(page).to have_selector("h2#details")
      end
    end
  end

  describe "responsive" do
    it "renders the responsive sizes" do
      render_inline(described_class.new("Title", tag: :h2, responsive: true))

      expect(page).to have_selector("h2[class~='md:text-3xl']")
    end

    it "renders no responsive sizes by default" do
      render_inline(described_class.new("Title", tag: :h2))

      expect(page).not_to have_selector("h2[class~='md:text-3xl']")
    end
  end

  it_behaves_like "a text and block content renderer", selector: "h2"

  it "falls back to h2 for an unknown tag when Gustwave isn't strict" do
    Gustwave.strict = false
    render_inline(described_class.new("Title", tag: :h7))

    expect(page).to have_selector("h2", text: "Title")
  end
end
