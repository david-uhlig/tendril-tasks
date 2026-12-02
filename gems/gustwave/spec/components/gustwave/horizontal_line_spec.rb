require "rails_helper"

RSpec.describe Gustwave::HorizontalLine, type: :component do
  it_behaves_like "a component with configurable html attributes", selector: "hr"

  it "renders a plain horizontal line" do
    render_inline(described_class.new)

    expect(rendered_content).to have_selector("hr.w-full.h-px")
    expect(rendered_content).to have_no_selector("div")
  end

  it "renders a trimmed shape" do
    render_inline(described_class.new(shape: :trimmed))

    expect(rendered_content).to have_selector("hr.w-48")
  end

  it "renders a squared shape" do
    render_inline(described_class.new(shape: :squared))

    expect(rendered_content).to have_selector("hr.w-8")
  end

  it "leaves the default line unrounded" do
    render_inline(described_class.new)

    expect(rendered_content).to have_no_selector("hr.rounded-sm")
  end

  it "rounds the trimmed and squared shapes" do
    %i[trimmed squared].each do |shape|
      render_inline(described_class.new(shape:))

      expect(rendered_content).to have_selector("hr.rounded-sm")
    end
  end

  it "adds no vertical margin to the shapes" do
    %i[default trimmed squared].each do |shape|
      render_inline(described_class.new(shape:))

      classes = page.find("hr")[:class].split
      expect(classes.grep(/\A(?:[a-z0-9]+:)?my-/)).to be_empty
    end
  end

  it "renders positional text in the middle of the line" do
    render_inline(described_class.new("Hello!"))

    expect(rendered_content).to have_selector("div.relative.flex > hr + span.absolute.font-medium", text: "Hello!")
  end

  it "renders a block in the middle of the line" do
    render_inline(described_class.new) { "<strong>Hi</strong>".html_safe }

    expect(rendered_content).to have_selector("div.relative.flex > hr + div.absolute.font-medium > strong", text: "Hi")
    expect(rendered_content).to have_no_selector("span")
  end

  it "renders plain text in a block in a div" do
    render_inline(described_class.new) { "Hi" }

    expect(rendered_content).to have_selector("div.relative.flex > hr + div.absolute.font-medium", text: "Hi")
  end

  it "renders the text instead of a block" do
    render_inline(described_class.new("Text")) { "Block" }

    expect(rendered_content).to have_selector("span.absolute", text: "Text")
    expect(rendered_content).to have_no_text("Block")
  end

  it "renders only the line for blank text" do
    render_inline(described_class.new(""))

    expect(rendered_content).to have_selector("hr")
    expect(rendered_content).to have_no_selector("div")
  end

  it "renders only the line for a block of whitespace" do
    render_inline(described_class.new) { "  \n" }

    expect(rendered_content).to have_selector("hr")
    expect(rendered_content).to have_no_selector("div")
  end

  it "lets content_options replace the default padding and add attributes" do
    render_inline(described_class.new("Text", content_options: { class: "px-4", data: { foo: "bar" } }))

    expect(rendered_content).to have_selector("span.px-4[data-foo='bar']", text: "Text")
    expect(rendered_content).to have_no_selector("span.px-3")
  end

  it "adds wrapper_options to the wrapper div" do
    render_inline(described_class.new("Text", wrapper_options: { class: "my-4", id: "wrapper" }))

    expect(rendered_content).to have_selector("div#wrapper.relative.flex.my-4 > hr + span", text: "Text")
  end

  it "keeps the options on the line when there is text" do
    render_inline(described_class.new("Text", class: "w-64", id: "line"))

    expect(rendered_content).to have_selector("div.relative.flex > hr#line.w-64 + span", text: "Text")
  end
end
