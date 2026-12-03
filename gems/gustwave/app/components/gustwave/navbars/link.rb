# frozen_string_literal: true

module Gustwave
  # Parts of Gustwave::Navbar, e.g. its links.
  module Navbars
    # A link in a navbar. Renders an +a+ only: the navbar wraps it in a list
    # item.
    #
    # Whether the link is active is up to the caller. In a navbar, the navbar
    # sets whether the link lines up in a row on wide screens.
    #
    #   render Gustwave::Navbars::Link.new("Home", href: "/", active: true)
    #
    # @status alpha
    class Link < Gustwave::Component
      part :root, "block py-2 px-3 rounded-sm"

      # Selected by Gustwave::Navbar. With +:md+ the link sits in a row from
      # the md breakpoint up. Its classes for an inactive link come before
      # +active+, whose classes win a conflict.
      variant :collapse, default: :md, allow_none: false, internal: true, values: {
        md: "md:p-0 dark:text-white md:hover:bg-transparent md:hover:text-blue-700 md:dark:hover:bg-transparent md:dark:hover:text-blue-500",
        always: "dark:text-gray-400"
      }

      toggle :active, per: :collapse, values: {
        md: "text-white bg-blue-700 md:bg-transparent md:text-blue-700 dark:text-white dark:bg-blue-600 md:dark:bg-transparent md:dark:text-blue-500",
        always: "text-white bg-blue-700 dark:text-white dark:bg-blue-600"
      }, off: "text-gray-900 hover:bg-gray-100 dark:hover:bg-gray-700 dark:hover:text-white"

      # @param text [String, nil] Text to display within the link. Takes precedence over block content.
      # @param href [String] The URL the link points to.
      # @param active [Boolean] Whether the link is the current page, marked with +aria-current="page"+. Defaults to +false+.
      # @param options [Hash] Additional HTML attributes passed to the +a+ element.
      def initialize(text = nil, href:, active: false, **options)
        @text = text
        select_options(active:)
        @options = options.merge(href:)
      end

      # Called by Gustwave::Navbar before rendering
      #
      # @param collapse [Symbol] +:md+ or +:always+, the navbar's +collapse+.
      # @return [void]
      def apply_slot_context(collapse:, **)
        select_options(collapse:)
      end

      def before_render
        @config = attributes_for(@options)
        @config[:"aria-current"] = "page" if option_value(:active)
      end

      def call
        render Gustwave::Link.new(text_or_content(@text), color: :none, underline: :none, **@config)
      end
    end
  end
end
