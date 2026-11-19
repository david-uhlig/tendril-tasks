require "rails_helper"

RSpec.describe Gustwave::ListGroup, type: :component do
  it_behaves_like "a component with configurable html attributes", selector: "ul"

  context "with text items" do
    before(:each) do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_text("Profile")
        list_group.with_item_text("Settings")
        list_group.with_item_text("Download")
      end
    end

    it "renders the items as li elements in a ul" do
      expect(rendered_content).to have_selector("ul > li", count: 3)
      expect(rendered_content).to have_selector("ul > li", text: "Settings")
    end

    it "rounds only the outer corners and separates the items with a border" do
      expect(rendered_content).to have_selector("li.rounded-t-lg.border-b", text: "Profile")
      expect(rendered_content).to have_selector("li.border-b", text: "Settings")
      expect(rendered_content).to have_selector("li.rounded-b-lg", text: "Download")
      expect(rendered_content).not_to have_selector("li.rounded-b-lg.border-b")
    end

    it "styles the list" do
      expect(rendered_content).to have_selector("ul.rounded-lg.border.text-sm.font-medium")
    end
  end

  context "with a single text item" do
    it "rounds all corners of the item" do
      render_inline(described_class.new) { |list_group| list_group.with_item_text("Profile") }

      expect(rendered_content).to have_selector("li.rounded-lg", text: "Profile")
      expect(rendered_content).not_to have_selector("li.border-b")
    end
  end

  context "with a horizontal list of text items" do
    before(:each) do
      render_inline(described_class.new(orientation: :horizontal)) do |list_group|
        list_group.with_item_text("Profile")
        list_group.with_item_text("Settings")
        list_group.with_item_text("Download")
      end
    end

    it "lays the list out in a row from the sm breakpoint" do
      expect(rendered_content).to have_selector("ul.items-center.sm\\:flex")
    end

    it "stacks the items below sm with bottom borders and separates them with right borders from sm" do
      expect(rendered_content).to have_selector("li.rounded-t-lg.border-b.sm\\:border-b-0.sm\\:border-r", text: "Profile")
      expect(rendered_content).to have_selector("li.border-b.sm\\:border-b-0.sm\\:border-r", text: "Settings")
    end

    it "rounds the outer corners of the first and last items in each layout" do
      expect(rendered_content).to have_selector("li.sm\\:rounded-tr-none.sm\\:rounded-bl-lg", text: "Profile")
      expect(rendered_content).to have_selector("li.rounded-b-lg.sm\\:rounded-bl-none.sm\\:rounded-tr-lg", text: "Download")
    end

    it "gives the last item no bottom border" do
      expect(rendered_content).to have_selector("li.rounded-b-lg", text: "Download")
      expect(rendered_content).not_to have_selector("li.border-b", text: "Download")
    end
  end

  context "with a vertical list of text items" do
    it "does not add the horizontal classes to the items" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_text("Profile")
        list_group.with_item_text("Settings")
        list_group.with_item_text("Download")
      end

      expect(rendered_content).not_to have_selector("ul.sm\\:flex")
      expect(rendered_content).not_to have_selector("li.sm\\:border-r")
    end
  end

  context "with a horizontal list of link items" do
    it "lays out the links in a row and rounds the outer corners" do
      render_inline(described_class.new(orientation: :horizontal)) do |list_group|
        list_group.with_item_link("Profile", href: "/profile")
        list_group.with_item_link("Settings", href: "/settings")
      end

      expect(rendered_content).to have_selector("div.items-center.sm\\:flex")
      expect(rendered_content).to have_selector("div > a.sm\\:border-r.sm\\:rounded-bl-lg[href='/profile']", text: "Profile")
      expect(rendered_content).to have_selector("div > a.rounded-b-lg.sm\\:rounded-tr-lg[href='/settings']", text: "Settings")
      expect(rendered_content).not_to have_selector("a.rounded-b-lg.border-b", text: "Settings")
    end
  end

  context "with text from the block" do
    it "renders the block as the item content" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_text { "Messages" }
      end

      expect(rendered_content).to have_selector("li", text: "Messages")
    end

    it "prefers the text argument over the block" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_text("Messages") { "Block" }
      end

      expect(rendered_content).to have_selector("li", text: "Messages")
      expect(rendered_content).not_to have_text("Block")
    end
  end

  context "with link items" do
    before(:each) do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_link("Profile", href: "/profile", active: true)
        list_group.with_item_link("Settings", href: "/settings")
      end
    end

    it "renders the links as block a elements in a div" do
      expect(rendered_content).to have_selector("div > a.block[href='/profile']", text: "Profile")
      expect(rendered_content).to have_selector("div > a.block[href='/settings']", text: "Settings")
      expect(rendered_content).not_to have_selector("ul")
    end

    it "marks the active link as the current item" do
      expect(rendered_content).to have_selector("a[aria-current='true']", text: "Profile")
      expect(rendered_content).to have_selector("a.text-white.bg-blue-700", text: "Profile")
      expect(rendered_content).not_to have_selector("a.hover\\:bg-gray-100", text: "Profile")
    end

    it "shows the hover and focus states on the inactive link" do
      expect(rendered_content).to have_selector("a.hover\\:bg-gray-100.focus\\:ring-2", text: "Settings")
      expect(rendered_content).not_to have_selector("a[aria-current]", text: "Settings")
    end
  end

  context "with button items" do
    before(:each) do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_button("Profile", active: true)
        list_group.with_item_button("Messages")
        list_group.with_item_button("Download", disabled: true)
      end
    end

    it "renders the buttons with type button" do
      expect(rendered_content).to have_selector("div > button[type='button']", count: 3)
    end

    it "marks the active button as the current item" do
      expect(rendered_content).to have_selector("button[aria-current='true']", text: "Profile")
    end

    it "disables a disabled button without hover and focus states" do
      expect(rendered_content).to have_selector("button[disabled]", text: "Download")
      expect(rendered_content).to have_selector("button.cursor-not-allowed.bg-gray-100", text: "Download")
      expect(rendered_content).not_to have_selector("button.hover\\:bg-gray-100", text: "Download")
    end

    it "keeps the hover and focus states on an enabled button" do
      expect(rendered_content).to have_selector("button.hover\\:bg-gray-100", text: "Messages")
      expect(rendered_content).not_to have_selector("button[disabled]", text: "Messages")
    end
  end

  context "with a text item among link items" do
    it "renders the text item as a div, so the markup stays valid" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_text("Heading")
        list_group.with_item_link("Profile", href: "/profile")
      end

      expect(rendered_content).to have_selector("div > div", text: "Heading")
      expect(rendered_content).not_to have_selector("li")
    end
  end

  context "with visuals" do
    it "renders a decorative icon before the text of a button" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_button("Profile", icon: :user_circle)
      end

      expect(rendered_content).to have_selector("button.relative.inline-flex.gap-2\\.5 svg.w-4.h-4[aria-hidden='true']")
      expect(rendered_content).to have_selector("button", text: "Profile")
    end

    it "renders solid icons by default and outline icons on request" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_button("Profile") { |item| item.with_leading_visual_icon(:user_circle) }
        list_group.with_item_button("Messages") { |item| item.with_leading_visual_icon(:envelope, theme: :outline) }
      end

      expect(rendered_content).to have_selector("button:first-child svg[fill='currentColor']")
      expect(rendered_content).to have_selector("button:last-child svg[fill='none']")
    end

    it "renders a trailing visual after the text" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_link("Messages", href: "/messages", icon: :envelope) do |item|
          item.with_trailing_visual_renderable(Gustwave::Badge.new("3", class: "ms-auto"))
        end
      end

      link = page.find("a")
      expect(link).to have_selector("svg + span", text: "3")
      expect(link.native.children.map(&:name)).to eq(%w[svg text span])
      expect(link[:class].split).to include("inline-flex")
      expect(link[:class].split).not_to include("block")
    end

    it "leaves items without visuals unchanged" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_button("Profile")
      end

      expect(page.find("button")[:class].split).not_to include("inline-flex", "gap-2.5")
    end
  end

  context "with a renderable item" do
    it "renders the component as is" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_renderable(Gustwave::ListGroup::Item.new("Profile", tag: :a, href: "/profile"))
      end

      expect(rendered_content).to have_selector("a[href='/profile']", text: "Profile")
    end
  end

  context "with a block" do
    it "renders the block after the items" do
      render_inline(described_class.new) do |list_group|
        list_group.with_item_text("Profile")
        "<li>Extra</li>".html_safe
      end

      expect(rendered_content).to have_selector("ul > li", count: 2)
    end
  end
end
