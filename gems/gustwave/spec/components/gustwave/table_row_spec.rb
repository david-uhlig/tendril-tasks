require "rails_helper"

RSpec.describe Gustwave::TableRow, type: :component do
  it_behaves_like "a component with configurable html attributes", selector: "tr"

  context "with default options" do
    before(:each) do
      render_inline(described_class.new) { "content" }
    end

    it "renders default styling" do
      expect(rendered_content).to have_selector("tr.border-b.border-gray-200.bg-white")
    end

    it "renders block content" do
      expect(rendered_content).to have_content("content")
    end
  end

  context "with cell slotted content" do
    it "renders a td tag with content when using the with_cell_td setter" do
      render_inline(described_class.new) do |component|
        component.with_cell_td { "cell_content" }
      end
      expect(rendered_content).to have_selector("td.px-6.py-4", text: "cell_content")
    end

    it "renders a th tag with content when using the with_cell_th setter" do
      render_inline(described_class.new) do |component|
        component.with_cell_th { "cell_content" }
      end
      expect(rendered_content).to have_selector("th.px-6.py-4", text: "cell_content")
      expect(rendered_content).to have_selector("th[scope='row']")
    end
  end

  context "with cell text" do
    it "renders the text of a td cell" do
      render_inline(described_class.new) do |component|
        component.with_cell_td "cell_text", class: "custom"
      end
      expect(rendered_content).to have_selector("td.px-6.py-4.custom", text: "cell_text")
    end

    it "renders the text of a th cell" do
      render_inline(described_class.new) do |component|
        component.with_cell_th "head_text"
      end
      expect(rendered_content).to have_selector("th.px-6.py-4[scope='row']", text: "head_text")
    end

    it "prefers the text over block content" do
      render_inline(described_class.new) do |component|
        component.with_cell_td("cell_text") { "block_text" }
      end
      expect(rendered_content).to have_selector("td", text: "cell_text")
      expect(rendered_content).not_to have_content("block_text")
    end
  end

  context "with cell slot and block content" do
    it "appends block content after the cell slot content" do
      render_inline(described_class.new) do |component|
        component.with_cell_td { "cell_content" }
        "<td>block_content</td>".html_safe
      end
      expect(rendered_content).to have_selector("td.px-6.py-4", text: "cell_content")
      expect(rendered_content).to have_selector("td", text: "block_content")
      expect(rendered_content).to match(/cell_content.*block_content/)
    end
  end

  describe "the last row's border" do
    it "has none" do
      render_inline(described_class.new) { "content" }
      expect(page.find("tr")[:class].split).to include("border-b", "last:border-b-0")
    end

    it "can be kept" do
      render_inline(described_class.new(class: "last:border-b")) { "content" }
      expect(page.find("tr")[:class]).not_to include("last:border-b-0")
    end
  end

  it "changes its background under the pointer with hover" do
    render_inline(described_class.new(hover: true)) { "content" }
    expect(page.find("tr")[:class]).to include("bg-white", "hover:bg-gray-50", "dark:hover:bg-gray-600")
  end

  it "has a darker hover background in a striped table, where every other row is gray already" do
    render_inline(described_class.new(hover: true, striped: :rows)) { "content" }
    expect(page.find("tr")[:class]).to include("hover:bg-gray-100")
  end

  it "stripes its cells with striped columns" do
    render_inline(described_class.new(striped: :columns)) do |row|
      row.with_cell_th "Candles"
      row.with_cell_td "Basement", class: "odd:bg-blue-500"
    end
    expect(page.find("th")[:class]).to include("odd:bg-gray-50", "odd:dark:bg-gray-800")
    expect(page.find("td")[:class]).to include("odd:bg-blue-500", "odd:dark:bg-gray-800")
    expect(page.find("td")[:class]).not_to include("odd:bg-gray-50")
  end
end
