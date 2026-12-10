require "rails_helper"

RSpec.describe "Lookbook's Flowbite coverage", type: :request do
  let(:coverage) { Gustwave::FlowbiteCoverage.current }

  # Rendering the overview is slow, so one request serves all expectations.
  describe "the overview" do
    it "is the landing page, with the computed totals, page links and ranked gaps", :aggregate_failures do
      get "/lookbook/pages"
      follow_redirect!

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("<strong>#{coverage.possible_count}</strong>")
      expect(response.body).to include(coverage.in_scope_count.to_s)
      # A page with a hyphen in its name
      expect(response.body).to include("/lookbook/pages/flowbite/components/device_mockups")
      expect(response.body).to include(coverage.gaps.first[:need])
    end
  end

  describe "the Flowbite pages" do
    # Rendering every page is slow, and only developers see these pages, so
    # this runs nightly with the other optional specs.
    it "shows every example of every page", optional: true do
      failures = coverage.page_keys.flat_map do |key|
        get "/lookbook/pages/flowbite/#{key.tr("-", "_")}"
        next [ "#{key} returned #{response.status}" ] unless response.ok?

        coverage.examples(key).filter_map do |example|
          "#{key} misses #{example.title}" unless response.body.include?(ERB::Util.html_escape(example.title))
        end
      end

      expect(failures).to be_empty
    end

    it "embeds a live preview of every example that has one" do
      get "/lookbook/pages/flowbite/components/tabs"

      expect(response.body.scan("<lookbook-embed").size).to eq(coverage.examples("components/tabs").count(&:preview))
      expect(response.body).to include("Gustwave::TabsPreview")
    end

    it "says what an example is waiting for" do
      get "/lookbook/pages/flowbite/components/navbar"

      expect(response.body).to include("search-input")
    end
  end

  describe "the Flowbite panel" do
    it "lists the examples a scenario reproduces" do
      get "/lookbook/inspect/gustwave/tabs/default"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Reproduces these Flowbite examples")
      expect(response.body).to include("Default tabs")
    end

    it "lists nothing for a scenario without examples" do
      get "/lookbook/inspect/gustwave/icon/gallery"

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Default tabs")
    end
  end

  describe "the status panel" do
    it "shows the status of the component a preview is named after" do
      get "/lookbook/inspect/gustwave/tabs/default"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("<code>Gustwave::Tabs</code> is <strong>alpha</strong>")
      expect(response.body).to include("/lookbook/pages/design#component-lifecycle")
    end

    it "shows no status for a preview not named after a component" do
      get "/lookbook/inspect/gustwave/button/playground"

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("</code> is <strong>")
    end
  end
end
