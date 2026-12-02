# frozen_string_literal: true

module Gustwave
  # Shapes for a Gustwave::Skeleton: its lines and its media box.
  module Skeletons
    # A rounded bar that stands in for a line of text in a Gustwave::Skeleton.
    #
    # Its width and spacing are classes:
    #
    #   <%= render Gustwave::Skeletons::Line.new(class: "max-w-[360px] mb-2.5") %>
    #   <%= render Gustwave::Skeletons::Line.new(size: :md, color: :dark, class: "w-24") %>
    #
    # @status alpha
    class Line < Gustwave::Component
      part :root, "rounded-full", unless: { color: :none }

      variant :size, default: :sm, values: {
        sm: "h-2",
        md: "h-2.5"
      }

      variant :color, default: :light, values: {
        light: "bg-gray-200 dark:bg-gray-700",
        dark: "bg-gray-300 dark:bg-gray-600"
      }

      # @param size [Symbol] the bar's height. Defaults to +:sm+, a line of body text. Valid values are +:sm+, +:md+, e.g. for a heading, and +:none+.
      # @param color [Symbol] the bar's shade. Defaults to +:light+. Valid values are +:light+, +:dark+ and +:none+, which drops all of the bar's classes.
      # @param options [Hash] HTML attributes for the bar's +<div>+, e.g. its width.
      def initialize(size: DEFAULT, color: DEFAULT, **options)
        select_options(size:, color:)
        @options = attributes_for(options)
      end

      def call
        tag.div(**@options)
      end
    end
  end
end
