# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Development seeds" do
  # A method, not a memoized subject, so that every call loads the seeds again.
  def load_seeds
    load Rails.root.join("db/seeds/development.rb")
  end

  # Loading the seeds is slow, so one example checks everything they create
  # and that loading them again changes nothing.
  it "creates the users, projects, tasks, applications, site, footer and legal pages, and is idempotent",
     :aggregate_failures do
    load_seeds

    # Users of every role, projects, tasks and applications
    expect(User.distinct.pluck(:role)).to contain_exactly("admin", "editor", "user")
    expect(Project.count).to eq(8)
    expect(Task.count).to eq(23)
    expect(TaskApplication.count).to eq(11)

    # Every user has an avatar
    expect(User.all).to all(satisfy { |user| user.avatar.attached? })

    # Images are embedded in the descriptions
    project = Project.find_by!(title: "Cargo Bike Sharing")
    expect(project.description.body.attachables).to contain_exactly(an_instance_of(ActiveStorage::Blob))

    # Site, footer and legal pages
    expect(Site.instance.name).to eq("Campus Bike Collective")
    expect(Site.instance.logo).to be_attached
    expect(Footer.instance.copyright).to include("Campus Bike Collective")
    expect(Footer::Sitemap.load).to be_valid
    expect(Page.pluck(:slug)).to match_array(Page::LEGAL_SLUGS)

    # Loading them again
    expect { load_seeds }.not_to change {
      [ User.count, Project.count, Task.count, TaskApplication.count, ActiveStorage::Blob.count,
        Site.count, Footer.count, Page.count ]
    }
  end

  it "keeps the site changed in the admin" do
    Site.create!(name: "Changed")

    load_seeds

    expect(Site.find_or_create_instance.name).to eq("Changed")
  end

  it "keeps the footer changed in the admin" do
    Footer.create!(copyright: "© Changed")

    load_seeds

    expect(Footer.find_or_create_instance.copyright).to eq("© Changed")
  end
end
