require "rails_helper"

RSpec.describe TendrilTasks::HorizontalLine, type: :component do
  it "renders an hr with my-8, hidden and sm:flex" do
    render_inline(described_class.new)

    expect(rendered_content).to have_selector("hr.my-8.hidden.sm\\:flex")
  end

  it "lets a caller's class replace my-8" do
    render_inline(described_class.new(class: "my-2"))

    expect(rendered_content).to have_selector("hr.my-2")
    expect(rendered_content).to have_no_selector("hr.my-8")
  end

  it "keeps my-8 without hidden when hide_below is nil" do
    render_inline(described_class.new(hide_below: nil))

    expect(rendered_content).to have_selector("hr.my-8")
    expect(rendered_content).to have_no_selector("hr.hidden")
  end
end
