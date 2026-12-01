require "rails_helper"

RSpec.describe TendrilTasks::Heading, type: :component do
  def heading_classes(tag)
    page.find(tag.to_s)[:class].split
  end

  it "gives each tag the size Gustwave::Heading gives it" do
    %i[h1 h2 h3 h4 h5 h6].each do |tag|
      actual = render_inline(described_class.new("Title", tag:, responsive: false)).at_css(tag.to_s)[:class].split
      expected = render_inline(Gustwave::Heading.new("Title", tag:)).at_css(tag.to_s)[:class].split

      expect(actual).to include(*expected)
    end
  end

  it "renders an h6 at the 2xs size with its margin and line heights" do
    render_inline(described_class.new("Title", tag: :h6))

    expect(heading_classes(:h6)).to include("lg:text-lg", "mb-2", "md:leading-6", "lg:leading-7")
  end

  it "keeps a given size" do
    render_inline(described_class.new("Title", tag: :h6, size: :sm, responsive: false))

    expect(heading_classes(:h6)).to include("text-2xl", "mb-2")
  end
end
