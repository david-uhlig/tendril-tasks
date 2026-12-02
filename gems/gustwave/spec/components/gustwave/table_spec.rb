require "rails_helper"

RSpec.describe Gustwave::Table, type: :component do
  it_behaves_like "a component with configurable html attributes", selector: "table"

  context "with default options" do
    before(:each) do
      render_inline(described_class.new) { "content" }
    end

    it "renders default styling" do
      expect(rendered_content).to have_selector("table.w-full.text-sm.text-left.text-gray-500")
    end

    it "renders block content" do
      expect(rendered_content).to have_content("content")
    end
  end

  context "with slotted content" do
    it "renders a caption tag with content when using with_caption" do
      render_inline(described_class.new) do |component|
        component.with_caption { "caption_content" }
      end
      expect(rendered_content).to have_selector("caption", text: "caption_content")
    end

    it "renders a thead tag with content when using with_head" do
      render_inline(described_class.new) do |component|
        component.with_head { "head_content" }
      end
      expect(rendered_content).to have_selector("thead", text: "head_content")
    end

    it "renders a tbody tag with content when using with_body" do
      render_inline(described_class.new) do |component|
        component.with_body { "body_content" }
      end
      expect(rendered_content).to have_selector("tbody", text: "body_content")
    end

    it "renders a tfoot tag after the tbody when using with_foot" do
      render_inline(described_class.new) do |component|
        component.with_body { "body_content" }
        component.with_foot { "foot_content" }
      end
      expect(rendered_content).to have_selector("tfoot", text: "foot_content")
      expect(rendered_content).to match(/body_content.*foot_content/)
    end
  end

  context "with slotted content and block content" do
    it "appends block content after the slot content" do
      render_inline(described_class.new) do |component|
        component.with_caption { "caption_content" }
        component.with_head { "head_content" }
        component.with_body { "body_content" }
        "<tfoot>block_content</tfoot>".html_safe
      end
      expect(rendered_content).to have_selector("caption", text: "caption_content")
      expect(rendered_content).to have_selector("thead", text: "head_content")
      expect(rendered_content).to have_selector("tbody", text: "body_content")
      expect(rendered_content).to have_selector("tfoot", text: "block_content")
      expect(rendered_content).to match(/caption_content.*head_content.*body_content.*block_content/)
    end
  end

  context "with hover and striped" do
    def render_table(row_options: {}, head_options: {}, body_options: {}, **options)
      render_inline(described_class.new(**options)) do |table|
        table.with_head(**head_options) { |head| head.with_column "Item" }
        table.with_body(**body_options) do |body|
          body.with_row(**row_options) { |row| row.with_cell_td "Candles" }
        end
      end
    end

    it "passes nothing down by default" do
      render_table
      expect(page.find("tr", text: "Candles")[:class]).not_to match(/hover:|odd:|even:/)
      expect(page.find("td")[:class]).not_to include("odd:")
    end

    it "passes hover down to the rows" do
      render_table(hover: true)
      expect(page.find("tr", text: "Candles")[:class]).to include("hover:bg-gray-50")
    end

    it "passes striped rows down to the rows, and leaves the head as it is" do
      render_table(striped: :rows)
      expect(page.find("tr", text: "Candles")[:class]).to include("odd:bg-white", "even:bg-gray-50")
      expect(page.find("thead")[:class].split).to include("bg-gray-50")
      expect(page.find("td")[:class]).not_to include("odd:")
    end

    it "passes striped columns down to the head's columns and the rows' cells" do
      render_table(striped: :columns)
      expect(page.find("th")[:class]).to include("odd:bg-gray-50")
      expect(page.find("td")[:class]).to include("odd:bg-gray-50")
      expect(page.find("thead")[:class]).not_to include("bg-gray-50")
      expect(page.find("tr", text: "Candles")[:class]).not_to include("bg-white")
    end

    it "lets the body and its rows win over the table" do
      render_table(hover: true, striped: :rows, body_options: { striped: :none }, row_options: { hover: false })
      expect(page.find("tr", text: "Candles")[:class]).not_to match(/hover:|odd:/)
    end

    it "lets the head win over the table" do
      render_table(striped: :columns, head_options: { striped: :none })
      expect(page.find("th")[:class]).not_to include("odd:")
      expect(page.find("td")[:class]).to include("odd:bg-gray-50")
    end

    it "lets a row's own classes win" do
      render_table(hover: true, row_options: { class: "hover:bg-blue-500" })
      expect(page.find("tr", text: "Candles")[:class].split).to include("hover:bg-blue-500").and(satisfy { |classes| classes.exclude?("hover:bg-gray-50") })
    end

    it "leaves rows in block content as they are" do
      row = Gustwave::TableRow.new
      render_inline(described_class.new(hover: true)) do |table|
        table.with_body { vc_test_controller.view_context.render(row) { "block row" } }
      end
      expect(page.find("tr", text: "block row")[:class]).not_to include("hover:")
    end
  end
end
