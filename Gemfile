source "https://gem.coop"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.2"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use sqlite3 as the database for Active Record
gem "sqlite3", ">= 2.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 7.0"
# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem "jbuilder"
# Renders HTML+ERB templates with Herb::Engine [https://reactionview.dev]
gem "reactionview", "~> 0.6.2"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Use the database-backed adapters for Rails.cache, Active Job, and Action Cable
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem "kamal", "~> 2.8", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

# Authentication through Devise and Omniauth
gem "devise"
gem "omniauth"
gem "omniauth-rails_csrf_protection"
gem "omniauth-rocketchat"

# TailwindCSS framework
gem "tailwindcss-rails", "~> 4.6"

# Rich text editor for Action Text [https://lexxy.dev]
gem "lexxy", "~> 1.0"

# Create reusable, testable & encapsulated view components
# See https://viewcomponent.org/
gem "view_component", "~> 4.15"

# Flowbite components built with ViewComponent
gem "gustwave", path: "gems/gustwave"

# Authorization
gem "cancancan"

# Configuration
gem "anyway_config", "~> 2.7"

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
gem "image_processing", "~> 2.0"
gem "ruby-vips", "~> 2.0"

# Active Storage validations
gem "active_storage_validations", "~> 4.1"

# Notifications
gem "noticed", "~> 3.0"

# ActiveJob Dashboard [https://github.com/rails/mission_control-jobs]
gem "mission_control-jobs"
# ActiveStorage Dashboard [https://github.com/giovapanasiti/active_storage_dashboard]
gem "active_storage_dashboard"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false

  # HTML+ERB parser, linter and formatter [https://herb-tools.dev]
  gem "herb", "~> 0.11.1", require: false

  # Builds and checks Gustwave's API docs [https://yardoc.org]
  gem "yard", require: false

  # Runs the specs in parallel processes [https://github.com/grosser/parallel_tests]
  gem "parallel_tests"

  # Component explorer for the ViewComponent previews [https://lookbook.build]
  gem "lookbook", "~> 2.3"
end

group :development do
  # Load configuration from `.env` files [https://github.com/bkeepers/dotenv]
  # Development only, so local configuration doesn't leak into the tests.
  gem "dotenv-rails"

  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"

  # Help to kill N+1 queries and unused eager loading [https://github.com/flyerhzm/bullet]
  gem "bullet"

  # Hot reloading [https://github.com/hotwired/spark]
  gem "hotwire-spark"

  # Find and manage missing and unused translations [https://github.com/glebm/i18n-tasks]
  gem "i18n-tasks", "~> 1.0", require: false
end

group :test do
  # Testing framework
  gem "rspec-rails", "~> 8.0"
  gem "factory_bot_rails"
  gem "simplecov"
  gem "capybara"
  gem "selenium-webdriver"
  gem "rspec-ai-formatter", require: false
  # Stub HTTP requests, e.g. avatar downloads [https://github.com/bblimke/webmock]
  gem "webmock", require: false
  # Profile the suite: slow factories, events, let_it_be [https://test-prof.evilmartians.io]
  gem "test-prof", require: false
  gem "stackprof", require: false
end
