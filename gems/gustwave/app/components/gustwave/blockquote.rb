# frozen_string_literal: true

module Gustwave
  # Use Blockquote to quote text from another source, such as a testimonial or a review.
  #
  # A blockquote has no margin, so spacing is up to the caller.
  #
  #   <%= render Gustwave::Blockquote.new("“Acme saved our team weeks of work.”") %>
  #   <%= render Gustwave::Blockquote.new("“Acme saved our team weeks of work.”", size: :lg, align: :center) %>
  #   <%= render Gustwave::Blockquote.new("“Acme saved our team weeks of work.”", solid: true, class: "my-4") %>
  # A quote icon goes in the block. The quote mark fills two thirds of the
  # icon's width, so a 48px icon draws a 32px mark. A negative start margin
  # lines it up with the text, and a translate moves it up, since a negative
  # top margin would move the whole blockquote:
  #
  #   <%= render Gustwave::Blockquote.new do %>
  #     <%= render Gustwave::Icon.new(:quote, theme: :solid, size: :"5xl", class: "-ms-2 -translate-y-2 text-gray-400 dark:text-gray-600") %>
  #     <p>“Acme saved our team weeks of work.”</p>
  #   <% end %>
  #
  # An attribution belongs in a +<figcaption>+ outside the blockquote, with both
  # wrapped in a +<figure>+ by the caller.
  #
  # @status alpha
  class Blockquote < Gustwave::Component
    part :root, "italic text-gray-900 dark:text-white"

    variant :size, default: :md, values: {
      sm: "text-lg",
      md: "text-xl",
      lg: "text-2xl"
    }

    # Which side the text lines up with, mirrored for right-to-left text
    variant :align, default: :none, values: {
      left: "text-left rtl:text-right",
      center: "text-center",
      right: "text-right rtl:text-left"
    }

    # A gray box with a border on the start side
    toggle :solid,
           on: "p-4 border-s-4 border-gray-300 bg-gray-50 dark:border-gray-500 dark:bg-gray-800 font-medium leading-relaxed",
           off: "font-semibold"

    # @param text [String, nil] the quoted text, rendered in a +<p>+. Without it the block is the content, e.g. several paragraphs or an icon above the text.
    # @param size [Symbol] the font size. Defaults to +:md+. Valid values are +:sm+, +:md+, +:lg+ and +:none+, which adds no size classes.
    # @param align [Symbol] the side the text lines up with, mirrored for right-to-left text. Defaults to +:none+. Valid values are +:none+, +:left+, +:center+ and +:right+.
    # @param solid [Boolean] whether the quote sits in a gray box with a border on the start side. Defaults to +false+.
    # @param options [Hash] the HTML attributes of the +<blockquote>+, e.g. +cite+.
    def initialize(text = nil, size: DEFAULT, align: DEFAULT, solid: false, **options)
      @text = text
      select_options(size:, align:, solid:)
      @options = attributes_for(options)
    end

    def call
      body = text.present? ? tag.p(text) : content
      tag.blockquote(body, **@options)
    end

    private

    attr_reader :text
  end
end
