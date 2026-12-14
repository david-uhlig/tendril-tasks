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
    it "renders the trigger as a button wired to the target, right before it" do
      render_inline(described_class.new(id: "details")) do |collapse|
        collapse.with_trigger { "Show" }
        "Acme details"
      end

      expect(page).to have_selector("button[type='button'][data-collapse-toggle='details'][aria-controls='details'][aria-expanded='false']", text: "Show")
      expect(page).to have_selector("button + div#details")
      expect(Nokogiri::HTML.fragment(rendered_content).children.map(&:name)).to eq %w[button div]
    end

    it "merges the attributes of the trigger with the wiring" do
      render_inline(described_class.new(id: "details")) do |collapse|
        collapse.with_trigger(class: "underline", data: { x: "1" }, aria: { label: "Toggle" }) { "Show" }
      end

      expect(page).to have_selector("button.underline[data-x='1'][data-collapse-toggle='details'][aria-label='Toggle'][aria-controls='details']")
    end

    it "lets the trigger replace its type" do
      render_inline(described_class.new(id: "details")) { |collapse| collapse.with_trigger(type: "submit") { "Show" } }

      expect(page).to have_selector("button[type='submit']")
    end

    it "marks the trigger expanded when the collapse is open" do
      render_inline(described_class.new(id: "details", open: true)) { |collapse| collapse.with_trigger { "Hide" } }

      expect(page).to have_selector("button[aria-expanded='true']")
      expect(page).to have_no_selector("div#details.hidden")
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
