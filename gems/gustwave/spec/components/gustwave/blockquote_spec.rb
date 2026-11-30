# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Blockquote, type: :component do
  it "renders a paragraph inside the blockquote from the text argument" do
    render_inline(described_class.new("Some text"))

    expect(page).to have_selector("blockquote > p", text: "Some text")
  end

  it "renders the block as the content without an added paragraph" do
    render_inline(described_class.new) { "<p>Quote</p><span>Acme</span>".html_safe }

    expect(page).to have_selector("blockquote", count: 1)
    expect(page).to have_selector("blockquote p", count: 1, text: "Quote")
    expect(page).to have_selector("blockquote > span", text: "Acme")
  end

  it "has the default classes" do
    render_inline(described_class.new("Some text"))

    expect(page).to have_selector("blockquote.italic.text-gray-900.dark\\:text-white.text-xl.font-semibold")
  end

  it "has no solid classes by default" do
    render_inline(described_class.new("Some text"))

    expect(page).to have_no_selector("blockquote[class*='p-4']")
    expect(page).to have_no_selector("blockquote[class*='bg-gray-50']")
  end

  describe "size" do
    it "is medium by default" do
      render_inline(described_class.new("Some text"))

      expect(page).to have_selector("blockquote.text-xl")
    end

    it "is small" do
      render_inline(described_class.new("Some text", size: :sm))

      expect(page).to have_selector("blockquote.text-lg")
      expect(page).to have_no_selector("blockquote[class*='text-xl']")
    end

    it "is medium" do
      render_inline(described_class.new("Some text", size: :md))

      expect(page).to have_selector("blockquote.text-xl")
      expect(page).to have_no_selector("blockquote[class*='text-lg']")
    end

    it "is large" do
      render_inline(described_class.new("Some text", size: :lg))

      expect(page).to have_selector("blockquote.text-2xl")
      expect(page).to have_no_selector("blockquote[class*='text-xl']")
    end

    it "adds no size classes for the none size" do
      render_inline(described_class.new("Some text", size: :none))

      expect(page).to have_selector("blockquote", text: "Some text")
      expect(page).to have_no_selector("blockquote[class*='text-lg']")
      expect(page).to have_no_selector("blockquote[class*='text-xl']")
      expect(page).to have_no_selector("blockquote[class*='text-2xl']")
    end
  end

  describe "align" do
    it "isn't aligned by default" do
      render_inline(described_class.new("Some text"))

      expect(page).to have_no_selector("blockquote[class*='text-left']")
      expect(page).to have_no_selector("blockquote[class*='text-center']")
      expect(page).to have_no_selector("blockquote[class*='text-right']")
    end

    it "aligns left, mirrored for right-to-left text" do
      render_inline(described_class.new("Some text", align: :left))

      expect(page).to have_selector("blockquote.text-left.rtl\\:text-right")
    end

    it "centers" do
      render_inline(described_class.new("Some text", align: :center))

      expect(page).to have_selector("blockquote.text-center")
    end

    it "aligns right, mirrored for right-to-left text" do
      render_inline(described_class.new("Some text", align: :right))

      expect(page).to have_selector("blockquote.text-right.rtl\\:text-left")
    end
  end

  describe "solid" do
    it "is not solid by default" do
      render_inline(described_class.new("Some text"))

      expect(page).to have_selector("blockquote.font-semibold")
    end

    it "sits in a gray box with a border on the start side" do
      render_inline(described_class.new("Some text", solid: true))

      expect(page).to have_selector(
        "blockquote.p-4.border-s-4.border-gray-300.bg-gray-50.dark\\:border-gray-500.dark\\:bg-gray-800"
      )
    end

    it "keeps the font weight, which the caller's classes override" do
      render_inline(described_class.new("Some text", solid: true, class: "font-medium leading-relaxed"))

      expect(page).to have_selector("blockquote.font-medium.leading-relaxed")
      expect(page).to have_no_selector("blockquote[class*='font-semibold']")
    end
  end

  it "lets the caller's classes win conflicts" do
    render_inline(described_class.new("Some text", class: "font-medium"))

    expect(page).to have_selector("blockquote.font-medium")
    expect(page).to have_no_selector("blockquote[class*='font-semibold']")
  end

  it "lets the caller's classes win the italic conflict" do
    render_inline(described_class.new("Some text", class: "not-italic"))

    expect(page).to have_selector("blockquote.not-italic")
    expect(page).to have_no_selector("blockquote.italic")
  end

  it "passes HTML attributes through" do
    render_inline(described_class.new("Some text", cite: "https://acme.example/review", id: "review"))

    expect(page).to have_selector("blockquote#review[cite='https://acme.example/review']", text: "Some text")
  end
end
