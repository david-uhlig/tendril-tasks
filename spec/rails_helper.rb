# This file is copied to spec/ when you run 'rails generate rspec:install'
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
# Prevent database truncation if the environment is production
abort("The Rails environment is running in production mode!") if Rails.env.production?
# Uncomment the line below in case you have `--require rails_helper` in the `.rspec` file
# that will avoid rails generators crashing because migrations haven't been run yet
# return unless Rails.env.test?
require 'rspec/rails'
# Add additional requires below this line. Rails is not loaded until this point!

# Require all spec files that are present in the spec/support folder
Dir[Rails.root.join('spec/support/**/*.rb')].each { |f| require f }
require "test_prof/recipes/rspec/let_it_be"

# ViewComponent helpers
require "view_component/test_helpers"
require "view_component/system_test_helpers"
require "gustwave/test/single_set_slots"
ViewComponent::Base.prepend(Gustwave::Test::SingleSetSlots)
require "capybara/rspec"

# ActionText helpers
require "action_text/system_test_helper"

# Requires supporting ruby files with custom matchers and macros, etc, in
# spec/support/ and its subdirectories. Files matching `spec/**/*_spec.rb` are
# run as spec files by default. This means that files in spec/support that end
# in _spec.rb will both be required and run as specs, causing the specs to be
# run twice. It is recommended that you do not name files matching this glob to
# end with _spec.rb. You can configure this pattern with the --pattern
# option on the command line or in ~/.rspec, .rspec or `.rspec-local`.
#
# The following line is provided for convenience purposes. It has the downside
# of increasing the boot-up time by auto-requiring all files in the support
# directory. Alternatively, in the individual `*_spec.rb` files, manually
# require only the support files necessary.
#
# Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |f| require f }

# Checks for pending migrations and applies them before tests are run.
# If you are not using ActiveRecord, you can remove these lines.
begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end
# Devise defines helpers like `user_signed_in?` when the routes load. Rails
# loads routes lazily, so component specs would fail when they run first in a
# process, e.g. with parallel_tests.
Rails.application.reload_routes_unless_loaded
RSpec.configure do |config|
  # Remove this line if you're not using ActiveRecord or ActiveRecord fixtures
  config.fixture_paths = [
    Rails.root.join('spec/fixtures')
  ]

  # ActionText helpers
  config.include ActionText::SystemTestHelper, type: :system
  config.include LexxySystemTestHelper, type: :system

  # ViewComponent helpers
  config.include ComponentTestHelpers, type: :component
  config.include ViewComponent::TestHelpers, type: :component
  config.include ViewComponent::SystemTestHelpers, type: :component
  config.include Capybara::RSpecMatchers, type: :component
  # Devise’s controller helpers
  config.include Devise::Test::ControllerHelpers, type: :component
  config.before(:each, type: :component) do
    @request = vc_test_controller.request
  end

  # The test adapter keeps enqueued and performed jobs across examples. Clear
  # them, so that matchers like `have_been_enqueued` only see the jobs of the
  # current example. Records of previous examples may share ids with the
  # current ones, because the transactions are rolled back.
  config.before do
    adapter = ActiveJob::Base.queue_adapter
    if adapter.respond_to?(:enqueued_jobs)
      adapter.enqueued_jobs.clear
      adapter.performed_jobs.clear
    end
  end

  # rspec-rails only resets CurrentAttributes in typed example groups, so
  # cached values like `Current.singleton_records` would leak into untyped ones.
  config.before { Current.reset }

  # Devise sign-in helpers
  # https://github.com/heartcombo/devise#integration-tests
  config.include Devise::Test::IntegrationHelpers, type: :request

  # Warden test helpers
  config.include Warden::Test::Helpers, type: :system
  config.include Warden::Test::Helpers, type: :request
  config.after(type: :system) { Warden.test_reset! }  # Clean up after each test
  config.after(type: :request) { Warden.test_reset! }

  # Custom request helpers
  config.include RequestHelpers, type: :request

  # System tests
  config.before(:each, type: :system) do
    # This doesn't take any screenshots on failed tests, so we might
    # have to switch to :selenium_chrome_headless for improved CI
    driven_by :rack_test # rack_test by default, for performance
    # driven_by :selenium_chrome_headless
  end

  # Visual snapshots only run when a label for the screenshots is given,
  # see `spec/visual/screenshots_spec.rb`.
  config.filter_run_excluding visual: true unless ENV["VISUAL_LABEL"]

  # Optional specs cover UI polish and third-party widgets rather than core
  # flows. To keep the default run fast, they only run with `OPTIONAL_SPECS=1`,
  # e.g. `mise run test:optional`.
  config.filter_run_excluding optional: true unless ENV["OPTIONAL_SPECS"]

  config.before(:each, type: :system, js: true) do
    driven_by :selenium_chrome_headless # selenium when we need javascript
    # to be used when debugging tests
    # driven_by :selenium_chrome
  end

  # If you're not using ActiveRecord, or you'd prefer not to run each of your
  # examples within a transaction, remove the following line or assign false
  # instead of true.
  config.use_transactional_fixtures = true

  # You can uncomment this line to turn off ActiveRecord support entirely.
  # config.use_active_record = false

  # RSpec Rails uses metadata to mix in different behaviours to your tests,
  # for example enabling you to call `get` and `post` in request specs. e.g.:
  #
  #     RSpec.describe UsersController, type: :request do
  #       # ...
  #     end
  #
  # The different available types are documented in the features, such as in
  # https://rspec.info/features/7-0/rspec-rails
  #
  # You can also this infer these behaviours automatically by location, e.g.
  # /spec/models would pull in the same behaviour as `type: :model` but this
  # behaviour is considered legacy and will be removed in a future version.
  #
  # To enable this behaviour uncomment the line below.
  # config.infer_spec_type_from_file_location!

  # Filter lines from Rails gems in backtraces.
  config.filter_rails_from_backtrace!
  # arbitrary gems may also be filtered via:
  # config.filter_gems_from_backtrace("gem name")
end
