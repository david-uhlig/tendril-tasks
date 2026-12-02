# frozen_string_literal: true

require "rails_helper"

RSpec.describe TendrilTasks::Home::StatsCard, type: :component do
  before { as(nil) }

  it "shows the count with its label and description" do
    render_inline(described_class.new(:open_tasks, count: 2, href: "/tasks"))

    expect(page).to have_css("#home-stats-open-tasks span", exact_text: "2")
    expect(page).to have_css("span", exact_text: "offene Aufgaben")
    expect(page).to have_css("span", exact_text: "warten auf Leute wie dich")
  end

  it "uses the singular for a single item" do
    render_inline(described_class.new(:initiatives, count: 1, href: "/projects"))

    expect(page).to have_css("#home-stats-initiatives span", exact_text: "Thema")
  end

  it "describes the items in English" do
    I18n.with_locale(:en) { render_inline(described_class.new(:new_tasks, count: 2, href: "/tasks")) }

    expect(page).to have_css("#home-stats-new-tasks span", exact_text: "fresh tasks to look at")
  end

  it "doesn't link to the list for visitors" do
    render_inline(described_class.new(:open_tasks, count: 2, href: "/tasks"))

    expect(page).to have_no_css("a, [href], [class*='hover:']")
  end

  it "links to the list for signed in users, with a blue border on hover instead of the card's gray background" do
    as(build(:user))
    render_inline(described_class.new(:open_tasks, count: 2, href: "/tasks"))

    expect(page).to have_css("a#home-stats-open-tasks[href='/tasks'][class~='hover:border-blue-300']")
    expect(page).to have_no_css("[class~='hover:bg-gray-100'], [class~='dark:hover:bg-gray-700']")
  end
end
