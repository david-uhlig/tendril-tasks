# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Engine do
  describe "the gustwave.preview_assets initializer" do
    let(:path) { described_class.root.join("previews/assets") }
    let(:initializer) { described_class.instance.initializers.find { |i| i.name == "gustwave.preview_assets" } }

    # The asset paths of an app after the initializer ran in it
    def asset_paths(previews_enabled:)
      config = ActiveSupport::OrderedOptions.new
      config.assets = ActiveSupport::OrderedOptions.new.merge!(paths: [])
      config.view_component = ActiveSupport::OrderedOptions.new
      config.view_component.previews = ActiveSupport::OrderedOptions.new.merge!(enabled: previews_enabled)

      initializer.bind(described_class.instance).run(Struct.new(:config).new(config))
      config.assets.paths
    end

    it "adds the previews' images where previews are enabled" do
      expect(asset_paths(previews_enabled: true)).to eq([ path ])
    end

    it "leaves the previews' images out where previews are disabled" do
      expect(asset_paths(previews_enabled: false)).to be_empty
    end

    it "serves the profile photos in this application" do
      expect(Rails.application.assets.load_path.find("gustwave/previews/profiles/ada-lovelace.webp")).to be_present
    end
  end

  %w[profiles supplies].each do |name|
    describe "the photos in #{name}" do
      let(:directory) { described_class.root.join("previews/assets/gustwave/previews", name) }

      it "are all listed in SOURCES.md" do
        expect(directory.join("SOURCES.md").read.scan(/`([\w-]+\.webp)`/).flatten)
          .to match_array(directory.glob("*.webp").map { |file| file.basename.to_s })
      end
    end
  end
end
