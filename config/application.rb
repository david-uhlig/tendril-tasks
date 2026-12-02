require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

require_relative "version"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module TendrilTasks
  class Application < Rails::Application
    # Configure the path for configuration classes that should be used before initialization
    # NOTE: path should be relative to the project root (Rails.root)
    # config.anyway_config.autoload_static_config_path = "config/configs"

    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    config.i18n.default_locale = AppConfig.default_locale

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = AppConfig.time_zone
    # config.eager_load_paths << Rails.root.join("extras")

    # Don't expose Action Cable's WebSocket endpoint (`/cable`). Nothing uses it,
    # and it would accept unauthenticated connections. Before mounting it again,
    # add an `ApplicationCable::Connection` that authenticates users.
    config.action_cable.mount_path = nil

    # Don't generate system test files.
    config.generators.system_tests = nil

    # Prevent the default `<div class="field_with_errors"></div>`
    config.action_view.field_error_proc = Proc.new { |html_tag, _| html_tag }

    # Set up previews for Gustwave's ViewComponents
    config.view_component.previews.paths << Gustwave::Engine.root.join("previews").to_s
    config.view_component.previews.default_layout = "component_preview"
  end
end
