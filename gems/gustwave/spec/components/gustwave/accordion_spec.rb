require "rails_helper"

RSpec.describe Gustwave::Accordion, type: :component do
  def classes_of(selector)
    page.find(selector)[:class].to_s.split
  end

  def render_items(open: [ true, false, false ], **options)
    render_inline(described_class.new(id: "acc", **options)) do |accordion|
      open.each_with_index do |is_open, index|
        accordion.with_item("Question #{index + 1}", open: is_open) { |item| item.with_panel { "Answer #{index + 1}" } }
      end
    end
  end

  describe "the root" do
    before { render_items }

    it "wires Flowbite's accordion" do
      expect(page).to have_css("div#acc[data-accordion=collapse]")
    end

    it "always sets the state classes the script swaps" do
      root = page.find("#acc")

      expect(root["data-active-classes"].split).to contain_exactly("bg-gray-100", "dark:bg-gray-800", "text-gray-900", "dark:text-white")
      expect(root["data-inactive-classes"].split).to contain_exactly("text-gray-500", "dark:text-gray-400")
    end

    it "has no classes of its own" do
      expect(page.find("#acc")[:class]).to be_nil
    end

    it "generates an id" do
      render_inline(described_class.new) { |accordion| accordion.with_item("Question") }

      expect(page).to have_css("div[id^=accordion-][data-accordion]")
    end

    it "passes HTML attributes to the root" do
      render_inline(described_class.new(id: "acc", class: "mb-4", data: { controller: "x" }, aria: { label: "FAQ" })) do |accordion|
        accordion.with_item("Question")
      end

      expect(page).to have_css("div#acc.mb-4[data-controller=x][aria-label=FAQ][data-accordion=collapse]")
    end
  end

  describe "always_open" do
    it "keeps several items open" do
      render_items(always_open: true, open: [ true, false, true ])

      expect(page).to have_css("#acc[data-accordion=open]")
      expect(page).to have_css("button[aria-expanded=true]", count: 2)
      expect(page).to have_css("#acc-body-1:not(.hidden)")
      expect(page).to have_css("#acc-body-3:not(.hidden)")
      expect(page).to have_css("#acc-body-2.hidden")
    end

    it "opens only the first item asking to be in an accordion that isn't always_open" do
      render_items(open: [ false, true, true ])

      expect(page).to have_css("button[aria-expanded=true]", count: 1)
      expect(page).to have_css("h2#acc-heading-2 button[aria-expanded=true]")
      expect(page).to have_css("#acc-body-2:not(.hidden)")
      expect(page).to have_css("#acc-body-3.hidden")
    end

    it "opens nothing when no item asks to be" do
      render_items(open: [ false, false ])

      expect(page).to have_css("button[aria-expanded=false]", count: 2)
      expect(page).to have_css("[aria-labelledby].hidden", count: 2)
    end
  end

  describe "items" do
    before { render_items }

    it "wraps each button in a heading" do
      expect(page).to have_css("div#acc > h2#acc-heading-1 > button[type=button]", text: "Question 1")
      expect(page).to have_css("div#acc > h2", count: 3)
    end

    it "wires each button to its panel and back" do
      expect(page).to have_css("button[data-accordion-target='#acc-body-2'][aria-controls=acc-body-2]", text: "Question 2")
      expect(page).to have_css("div#acc-body-2[aria-labelledby=acc-heading-2]", text: "Answer 2")
    end

    it "renders the open item with the active classes and a visible panel" do
      button = page.find("#acc-heading-1 button")

      expect(button["aria-expanded"]).to eq("true")
      expect(button[:class].split).to include("bg-gray-100", "text-gray-900", "dark:text-white")
      expect(button[:class].split).not_to include("text-gray-500")
      expect(page).to have_css("#acc-body-1:not(.hidden)")
    end

    it "renders a closed item with the inactive classes and a hidden panel" do
      button = page.find("#acc-heading-2 button")

      expect(button["aria-expanded"]).to eq("false")
      expect(button[:class].split).to include("text-gray-500", "dark:text-gray-400")
      expect(button[:class].split).not_to include("bg-gray-100", "text-gray-900")
      expect(page).to have_css("#acc-body-2.hidden")
    end

    it "keeps the state's text colors out of the button's own classes" do
      render_inline(described_class.new(id: "acc", active_class: "text-blue-600")) do |accordion|
        accordion.with_item("Question", open: true)
      end

      expect(classes_of("button")).to include("text-blue-600")
      expect(classes_of("button")).not_to include("text-gray-500")
    end

    it "puts the title in a span" do
      expect(page).to have_css("button > span", text: "Question 1")
    end

    it "wraps the panel's content in a padded element" do
      expect(page).to have_css("#acc-body-1 > div.p-5", text: "Answer 1")
    end

    it "lays out the title and arrow" do
      expect(classes_of("#acc-heading-1 button")).to include("flex", "items-center", "justify-between", "w-full", "p-5", "gap-3", "text-start")
      expect(classes_of("#acc-heading-1 button")).not_to include("rtl:text-right")
    end
  end

  describe "positions in the default style" do
    before { render_items }

    it "rounds the first button" do
      expect(classes_of("#acc-heading-1 button")).to include("rounded-t-xl", "border-b-0")
      expect(classes_of("#acc-heading-2 button")).not_to include("rounded-t-xl")
    end

    it "closes the box at the last item" do
      expect(classes_of("#acc-heading-3 button")).to include("border-b")
      expect(classes_of("#acc-heading-3 button")).not_to include("border-b-0")
      expect(classes_of("#acc-body-3 > div")).to include("border-b", "border-t-0")
      expect(classes_of("#acc-body-3 > div")).not_to include("border-b-0")
    end

    it "leaves the bottom border off the others" do
      expect(classes_of("#acc-heading-2 button")).to include("border-b-0")
      expect(classes_of("#acc-body-1 > div")).to include("border-b-0")
      expect(classes_of("#acc-body-2 > div")).to include("border-b-0")
    end

    it "does both for a single item" do
      render_items(open: [ true ])

      expect(classes_of("#acc-heading-1 button")).to include("rounded-t-xl", "border-b")
      expect(classes_of("#acc-body-1 > div")).to include("border-b", "border-t-0")
    end

    it "has no dark panel background" do
      expect(classes_of("#acc-body-1 > div")).not_to include("dark:bg-gray-900")
    end
  end

  describe "style: :divided" do
    before { render_items(style: :divided) }

    it "sets the classes of the divided state" do
      root = page.find("#acc")

      expect(root["data-active-classes"].split).to contain_exactly("bg-white", "dark:bg-gray-900", "text-gray-900", "dark:text-white")
      expect(root["data-inactive-classes"].split).to contain_exactly("text-gray-500", "dark:text-gray-400")
    end

    it "draws lines instead of a box" do
      first = classes_of("#acc-heading-1 button")

      expect(first).to include("py-5", "border-b", "border-gray-200", "dark:border-gray-700")
      expect(first).not_to include("p-5", "border", "rounded-t-xl", "focus:ring-4")
      expect(first).not_to include("hover:bg-gray-100")
      expect(classes_of("#acc-body-1 > div")).to include("py-5", "border-b")
      expect(classes_of("#acc-body-1 > div")).not_to include("p-5", "border", "border-t-0")
    end

    it "treats every position alike" do
      expect(classes_of("#acc-heading-1 button") - %w[bg-white dark:bg-gray-900 text-gray-900 dark:text-white])
        .to match_array(classes_of("#acc-heading-3 button") - %w[text-gray-500 dark:text-gray-400])
    end
  end

  describe "active_class and inactive_class" do
    before do
      render_inline(described_class.new(id: "acc", active_class: "bg-blue-100 text-blue-600", inactive_class: "text-slate-500")) do |accordion|
        accordion.with_item("One", open: true)
        accordion.with_item("Two")
      end
    end

    it "wins conflicts with the style's classes in the data attributes" do
      root = page.find("#acc")

      expect(root["data-active-classes"].split).to contain_exactly("dark:bg-gray-800", "dark:text-white", "bg-blue-100", "text-blue-600")
      expect(root["data-inactive-classes"].split).to contain_exactly("dark:text-gray-400", "text-slate-500")
    end

    it "renders them on the buttons" do
      expect(classes_of("#acc-heading-1 button")).to include("bg-blue-100", "text-blue-600")
      expect(classes_of("#acc-heading-1 button")).not_to include("bg-gray-100", "text-gray-900")
      expect(classes_of("#acc-heading-2 button")).to include("text-slate-500")
      expect(classes_of("#acc-heading-2 button")).not_to include("text-gray-500")
    end
  end

  describe "heading_tag" do
    it "defaults to h2" do
      render_items

      expect(page).to have_css("h2#acc-heading-1 > button")
    end

    it "wraps the buttons in the heading level" do
      render_items(heading_tag: :h3)

      expect(page).to have_css("h3", count: 3)
      expect(page).not_to have_css("h2")
    end

    it "rejects an unknown level" do
      expect { described_class.new(heading_tag: :h7) }.to raise_error(Gustwave::Options::UnknownValueError)
    end
  end

  describe "style" do
    it "rejects an unknown style" do
      expect { described_class.new(style: :flush) }.to raise_error(Gustwave::Options::UnknownValueError)
    end
  end

  describe "the arrow" do
    before { render_items }

    it "renders the arrow icon by default, rotated while the item is closed" do
      expect(page).to have_css("button svg[data-accordion-icon][aria-hidden=true]", count: 3)
      expect(classes_of("#acc-heading-1 svg")).to include("w-3", "h-3", "shrink-0")
      expect(classes_of("#acc-heading-1 svg")).not_to include("rotate-180")
      expect(classes_of("#acc-heading-2 svg")).to include("rotate-180")
    end

    it "comes after the title" do
      expect(page).to have_css("button > span + svg")
    end

    it "takes another icon through arrow:" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question", arrow: :chevron_down_compact)
      end

      expect(page).to have_css("button svg[data-accordion-icon]")
    end

    it "renders no arrow for arrow: nil" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question", arrow: nil)
      end

      expect(page).to have_css("button", text: "Question")
      expect(page).not_to have_css("svg")
    end

    it "takes the arrow slot, with options" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question") { |item| item.with_arrow(:chevron_down_compact, class: "text-blue-600") }
      end

      expect(page).to have_css("button svg[data-accordion-icon].text-blue-600.w-3.rotate-180")
    end

    it "lets the slot win over arrow:" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question", arrow: nil) { |item| item.with_arrow(:chevron_down_compact) }
      end

      expect(page).to have_css("button svg[data-accordion-icon]")
    end
  end

  describe "trailing visuals" do
    before do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question") do |item|
          item.with_trailing_visual_icon(:question_circle, class: "-me-0.5")
          item.with_panel { "Answer" }
        end
      end
    end

    it "renders them between the title and the arrow, without the rotation" do
      expect(page).to have_css("button > span + svg:not([data-accordion-icon]) + svg[data-accordion-icon]")
      expect(classes_of("button svg:not([data-accordion-icon])")).to include("w-5", "h-5", "shrink-0", "-me-0.5")
      expect(classes_of("button svg:not([data-accordion-icon])")).not_to include("rotate-180")
    end

    it "hides them from screen readers" do
      expect(page).to have_css("button svg:not([data-accordion-icon])[aria-hidden=true]")
    end

    it "leaves the title's classes alone" do
      expect(page).to have_css("button > span:not([class])")
    end
  end

  describe "leading visuals" do
    before do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question") do |item|
          item.with_leading_visual_icon(:question_circle, theme: :solid)
          item.with_panel { "Answer" }
        end
      end
    end

    it "renders them inside the title, before its text" do
      expect(page).to have_css("button > span > svg:first-child[aria-hidden=true]")
      expect(page.find("button > span")).to have_text("Question")
      expect(classes_of("button > span > svg")).to include("w-5", "h-5", "shrink-0")
    end

    it "lines the title up with them" do
      expect(classes_of("button > span")).to include("flex", "items-center", "gap-2")
    end
  end

  describe "the title" do
    it "is the block content without text" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item { |item| item.with_panel { "Answer" } }
        accordion.with_item { "Block <b>title</b>".html_safe }
      end

      expect(page).to have_css("#acc-heading-1 button > span", text: "")
      expect(page).to have_css("#acc-heading-2 button > span", text: "Block title")
      expect(page).to have_css("#acc-heading-2 button > span b", text: "title")
    end

    it "takes the text over the block" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Text") { "Block" }
      end

      expect(page).to have_css("button > span", text: "Text")
      expect(page).not_to have_text("Block")
    end

    it "counts whitespace-only content as none" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item { |item| item.with_panel { "Answer" } && "  \n  " }
      end

      expect(page.find("button > span", visible: :all)).to have_no_text(/\S/)
    end
  end

  describe "the panel" do
    it "takes options for the outer element and content_options for the inner one" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question", open: true) do |item|
          item.with_panel(class: "bg-gray-50", data: { test: "outer" }, content_options: { class: "text-sm", id: "inner" }) { "Answer" }
        end
      end

      expect(page).to have_css("div#acc-body-1.bg-gray-50[data-test=outer][aria-labelledby=acc-heading-1] > div#inner.text-sm.p-5", text: "Answer")
      expect(classes_of("#acc-body-1")).not_to include("hidden")
    end

    it "keeps hidden when the panel's classes set a display" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question") { |item| item.with_panel(class: "flex") { "Answer" } }
      end

      expect(classes_of("#acc-body-1")).to include("hidden", "flex")
    end

    it "takes html:" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question") { |item| item.with_panel(html: { title: "Outer" }, content_options: { html: { title: "Inner" } }) { "Answer" } }
      end

      expect(page).to have_css("#acc-body-1[title=Outer] > div[title=Inner]")
    end

    it "is still rendered, for the button to target, when none is set" do
      render_inline(described_class.new(id: "acc")) { |accordion| accordion.with_item("Question") }

      expect(page).to have_css("button[data-accordion-target='#acc-body-1']")
      expect(page).to have_css("div#acc-body-1.hidden > div")
    end
  end

  describe "the button's options" do
    it "go to the button" do
      render_inline(described_class.new(id: "acc")) do |accordion|
        accordion.with_item("Question", class: "hover:bg-blue-100", data: { test: "x" }, html: { title: "Title" })
      end

      expect(page).to have_css("button.hover\\:bg-blue-100[data-test=x][title=Title][type=button]")
      expect(classes_of("button")).to include("flex", "justify-between")
    end

    it "wins conflicts with the item's classes" do
      render_inline(described_class.new(id: "acc")) { |accordion| accordion.with_item("Question", class: "p-2") }

      expect(classes_of("button")).to include("p-2")
      expect(classes_of("button")).not_to include("p-5")
    end
  end

  describe "nesting" do
    before do
      render_inline(described_class.new(id: "outer")) do |outer|
        outer.with_item("Outer", open: true) do |item|
          item.with_panel do
            item.render(described_class.new(id: "inner", heading_tag: :h3)) { |inner| inner.with_item("Inner", open: true) }
          end
        end
      end
    end

    it "renders the nested accordion inside the panel with its own wiring" do
      expect(page).to have_css("#outer-body-1 #inner[data-accordion=collapse]")
      expect(page).to have_css("#inner h3#inner-heading-1 > button[data-accordion-target='#inner-body-1']")
      expect(page).to have_css("#outer > h2#outer-heading-1")
    end
  end

  describe "outside an accordion" do
    it "raises when an item is rendered on its own" do
      expect { render_inline(Gustwave::Accordions::Item.new("Question")) }.to raise_error(ArgumentError, /only inside a Gustwave::Accordion/)
    end
  end
end
