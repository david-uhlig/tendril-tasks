# frozen_string_literal: true

module Gustwave
  # Use Skeleton as a loading indicator that mimics the shape of the content
  # being loaded, such as text, images or a card.
  #
  # The skeleton is a pulsing status region that announces "Loading ..." to
  # screen readers. Build its shapes in the block from
  # Gustwave::Skeletons::Line, Gustwave::Skeletons::Media and Tailwind
  # classes. Sizes and layout are classes on the shapes and the skeleton:
  #
  #   <%= render Gustwave::Skeleton.new(class: "max-w-sm") do %>
  #     <%= render Gustwave::Skeletons::Line.new(size: :md, class: "w-48 mb-4") %>
  #     <%= render Gustwave::Skeletons::Line.new(class: "mb-2.5") %>
  #     <%= render Gustwave::Skeletons::Line.new(class: "max-w-[330px]") %>
  #   <% end %>
  #
  # Pass a text to tell screen readers what is loading:
  #
  #   <%= render Gustwave::Skeleton.new("Loading tasks ...") do %>
  #     ...
  #   <% end %>
  #
  # Stop the pulse with +class: "animate-none"+.
  #
  # @status alpha
  class Skeleton < Gustwave::Component
    part :root, "animate-pulse"

    # @param text [String, nil] the text for screen readers. Defaults to a localized "Loading ...".
    # @param options [Hash] HTML attributes for the skeleton's +<div>+, e.g. its layout classes.
    def initialize(text = nil, **options)
      @text = text
      @options = attributes_for({ role: "status" }.merge(options))
    end

    def call
      tag.div(**@options) do
        safe_join([ content, tag.span(text, class: "sr-only") ])
      end
    end

    private

    def text
      @text.presence || t(".loading")
    end
  end
end
