# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Paragraph, type: :component do
  it "renders a paragraph from the text argument" do
    render_inline(described_class.new("Some text"))

    expect(page).to have_selector("p", text: "Some text")
  end

  it "renders a paragraph from a block" do
    render_inline(described_class.new) { "Block text" }

    expect(page).to have_selector("p", text: "Block text")
  end

  it "is gray by default" do
    render_inline(described_class.new("Some text"))

    expect(page).to have_selector("p.text-gray-500.dark\\:text-gray-400")
  end

  it "renders no color classes for the none color" do
    render_inline(described_class.new("Some text", color: :none))

    expect(page).to have_selector("p", text: "Some text")
    expect(page).to have_no_selector("p[class*='text-gray']")
  end

  it "lets the caller's classes win conflicts" do
    render_inline(described_class.new("Some text", class: "text-gray-900"))

    expect(page).to have_selector("p.text-gray-900")
    expect(page).to have_no_selector("p.text-gray-500")
  end

  it "passes HTML attributes through" do
    render_inline(described_class.new("Some text", id: "intro"))

    expect(page).to have_selector("p#intro", text: "Some text")
  end
end
