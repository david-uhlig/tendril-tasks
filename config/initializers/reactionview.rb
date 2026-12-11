# frozen_string_literal: true

ReActionView.configure do |config|
  # Intercept .html.erb templates and process them with `Herb::Engine` for enhanced features
  config.intercept_erb = true

  # Debug mode would add debug attributes and the dev tools in development, but it builds the dev tools'
  # script tag without a request, and our CSP adds a nonce to script tags, which needs one: every page
  # using the application layout raised NoMethodError for `content_security_policy_nonce` (reactionview 0.6.2).
  config.debug_mode = false

  # Path used for editor "open in editor" links (optional, defaults to Rails.root)
  # config.project_path = ENV.fetch('PROJECT_PATH', Rails.root.to_s)

  # Validation mode (:raise, :overlay, or :none) — defaults to :raise in test, :overlay otherwise
  # config.validation_mode = :overlay

  # How to handle templates that come from gems (:fallback, :skip, or :compile), defaults to :fallback
  # Keep :fallback: Lookbook's embed and viewport components and active_storage_dashboard's
  # index pages put ERB output in attribute position, which Herb refuses, so they render with Erubi.
  # config.external_template_mode = :skip

  # Measure what a page does while it renders, and show it in the dev tools.
  # Follows development unless you say otherwise, and each measurement can be turned off.
  # config.instrumentation.enabled = Rails.env.development?
  # config.instrumentation.sql_queries = false
  # config.instrumentation.render_times = false
  # config.instrumentation.translations = false

  # Add visitors to the compile. Place them with `insert_before` and `insert_after`.
  # config.engine.visitors.use(Herb::Visitor.new)

  # Parser options for every compile, merged over the ones in .herb.yml
  # config.engine.parser_options = { strict_locals: true }
end
