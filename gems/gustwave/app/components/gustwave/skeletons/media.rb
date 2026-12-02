# frozen_string_literal: true

module Gustwave
  module Skeletons
    # A gray box with an icon that stands in for an image or a video in a
    # Gustwave::Skeleton.
    #
    # It shows an image icon. Pick another with +icon:+, or set any visual
    # with +with_visual_icon+ and the other visual types of
    # Gustwave::Visuals. Its height and width are classes:
    #
    #   <%= render Gustwave::Skeletons::Media.new(class: "h-48") %>
    #   <%= render Gustwave::Skeletons::Media.new(icon: :file_video, class: "h-56 rounded-lg") %>
    #   <%= render Gustwave::Skeletons::Media.new(icon: nil, class: "h-48") %>
    #   <%= render Gustwave::Skeletons::Media.new(class: "h-48") { |media| media.with_visual_icon(:camera_photo) } %>
    #
    # @status alpha
    class Media < Gustwave::Component
      include Gustwave::Visuals
      renders_visuals :visuals
      self.visual_icon_theme = :solid

      part :root, "flex items-center justify-center bg-gray-300 rounded-sm dark:bg-gray-700"
      part :visual, "w-10 h-10 text-gray-200 dark:text-gray-600"

      # @param icon [Symbol, nil] shorthand for +with_visual_icon+, solid by default. Defaults to +:image+; +nil+ shows no icon.
      # @param options [Hash] HTML attributes for the box's +<div>+, e.g. its height.
      def initialize(icon: :image, **options)
        @icon = icon
        @options = attributes_for(options)
      end

      def before_render
        with_visual_icon(@icon) if @icon && !visuals?
      end

      def call
        tag.div(safe_join(visuals), **@options)
      end
    end
  end
end
