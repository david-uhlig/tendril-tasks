require "rails_helper"

RSpec.describe Gustwave::Collapse, type: :component do
  it_behaves_like "a component with configurable html attributes", selector: "div"

  it "has a random id by default" do
    expect(described_class.new.id).to match(/\Acollapse-[a-z0-9]{8}\z/)
  end

  it "keeps a given id" do
    expect(described_class.new(id: "details").id).to eq "details"
  end

  describe "target" do
    it "renders the block in a hidden div with the id" do
      render_inline(described_class.new(id: "details")) { "Acme details" }

      expect(page).to have_selector("div#details.hidden", text: "Acme details")
    end

    it "is shown when open" do
      render_inline(described_class.new(id: "details", open: true)) { "Acme details" }

      expect(page).to have_selector("div#details")
      expect(page).to have_no_selector("div#details.hidden")
    end

    it "merges the caller's attributes" do
      render_inline(described_class.new(id: "details", class: "mb-2", data: { x: "1" }))

      expect(page).to have_selector("div#details.hidden.mb-2[data-x='1']")
    end

    it "renders no trigger without a trigger slot" do
      render_inline(described_class.new(id: "details")) { "Acme details" }

      expect(page).to have_no_selector("button")
    end
  end

  describe "trigger" do
    it "renders a generic trigger as a button wired to the target, right before it" do
      render_inline(described_class.new(id: "details")) do |collapse|
        collapse.with_trigger_generic { "Show" }
        "Acme details"
      end

      expect(page).to have_selector("button[type='button'][data-collapse-toggle='details'][aria-controls='details'][aria-expanded='false']", text: "Show")
      expect(page).to have_selector("button + div#details")
      expect(Nokogiri::HTML.fragment(rendered_content).children.map(&:name)).to eq %w[button div]
    end

    it "merges the attributes of a generic trigger with the wiring" do
      render_inline(described_class.new(id: "details")) do |collapse|
        collapse.with_trigger_generic(class: "underline", data: { x: "1" }, aria: { label: "Toggle" }) { "Show" }
      end

      expect(page).to have_selector("button.underline[data-x='1'][data-collapse-toggle='details'][aria-label='Toggle'][aria-controls='details']")
    end

    it "lets a generic trigger replace its type" do
      render_inline(described_class.new(id: "details")) { |collapse| collapse.with_trigger_generic(type: "submit") { "Show" } }

      expect(page).to have_selector("button[type='submit']")
    end

    it "renders a component trigger, Buttons::Inline by default" do
      render_inline(described_class.new(id: "details")) { |collapse| collapse.with_trigger_component("Show", class: "underline") }

      expect(page).to have_selector("button.underline[data-collapse-toggle='details'][aria-controls='details'][aria-expanded='false']", text: "Show")
    end

    it "renders another component as the trigger with the wiring merged into its options" do
      render_inline(described_class.new(id: "details")) do |collapse|
        collapse.with_trigger_component("Show", component: Gustwave::Buttons::Default, color: :none, size: :none, data: { x: "1" })
      end

      expect(page).to have_selector("button[data-x='1'][data-collapse-toggle='details'][aria-controls='details']", text: "Show")
    end

    it "passes the block of a component trigger on as its content" do
      render_inline(described_class.new(id: "details")) do |collapse|
        collapse.with_trigger_component(component: Gustwave::Buttons::Inline) { "Show" }
      end

      expect(page).to have_selector("button[data-collapse-toggle='details']", text: "Show")
    end

    it "marks a generic trigger expanded when the collapse is open" do
      render_inline(described_class.new(id: "details", open: true)) { |collapse| collapse.with_trigger_generic { "Hide" } }

      expect(page).to have_selector("button[aria-expanded='true']")
      expect(page).to have_no_selector("div#details.hidden")
    end

    it "marks a component trigger expanded when the collapse is open" do
      render_inline(described_class.new(id: "details", open: true)) { |collapse| collapse.with_trigger_component("Hide") }

      expect(page).to have_selector("button[aria-expanded='true']")
    end
  end

  describe "#trigger_options" do
    it "returns the wiring of the collapse" do
      expect(described_class.new(id: "details").trigger_options)
        .to eq(data: { collapse_toggle: "details" }, aria: { controls: "details", expanded: false })
    end

    it "uses the open state" do
      expect(described_class.new(id: "details", open: true).trigger_options[:aria]).to include(expanded: true)
    end

    it "merges the trigger's attributes, and adds to data and aria" do
      options = described_class.new(id: "details").trigger_options(class: "underline", data: { x: "1" }, aria: { label: "Toggle" })

      expect(options).to eq(
        class: "underline",
        data: { collapse_toggle: "details", x: "1" },
        aria: { controls: "details", expanded: false, label: "Toggle" }
      )
    end
  end

  describe ".trigger_options" do
    it "returns the wiring of the collapse with the given id" do
      expect(described_class.trigger_options("details"))
        .to eq(data: { collapse_toggle: "details" }, aria: { controls: "details", expanded: false })
    end

    it "takes the open state and the trigger's attributes" do
      options = described_class.trigger_options("details", open: true, class: "underline")

      expect(options).to eq(class: "underline", data: { collapse_toggle: "details" }, aria: { controls: "details", expanded: true })
    end

    it "wires a trigger rendered elsewhere" do
      render_inline(Gustwave::Buttons::Default.new("Show", **described_class.trigger_options("details")))

      expect(page).to have_selector("button[data-collapse-toggle='details'][aria-controls='details'][aria-expanded='false']")
    end
  end
end
