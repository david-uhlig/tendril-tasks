# frozen_string_literal: true

module Gustwave
  # Use Paragraph to render a block of text in a +<p>+ element.
  #
  # A paragraph has no margin, so it sits flush against its neighbours. Space
  # several paragraphs with a wrapper, e.g. +space-y-3+.
  #
  #   <%= render Gustwave::Paragraph.new("Track work across the enterprise.") %>
  #   <%= render Gustwave::Paragraph.new("Centered", class: "text-center") %>
  #   <%= render Gustwave::Paragraph.new("Here at Acme we focus on markets that matter.", size: :lg) %>
  #   <%= render Gustwave::Paragraph.new do %>
  #     Read the <a href="/docs">docs</a>.
  #   <% end %>
  #
  # @status alpha
  class Paragraph < Gustwave::Component
    variant :color, default: :default, values: {
      default: "text-gray-500 dark:text-gray-400"
    }

    # The font size, one step larger from the +lg+ breakpoint. +:lg+ is a leading paragraph.
    variant :size, default: :none, values: {
      sm: "text-sm font-normal lg:text-base",
      md: "text-base font-normal lg:text-lg",
      lg: "text-lg font-normal lg:text-xl"
    }

    # @param text [String, nil] the text. Without it the block is the content.
    # @param color [Symbol] Defaults to +:default+, gray. +:none+ adds no color classes.
    # @param size [Symbol] the font size, one step larger from the +lg+ breakpoint. Defaults to +:none+, which keeps the inherited size. Valid values are +:none+, +:sm+, +:md+ and +:lg+, a leading paragraph.
    # @param options [Hash] the HTML attributes of the +<p>+.
    def initialize(text = nil, color: DEFAULT, size: DEFAULT, **options)
      @text = text
      select_options(color:, size:)
      @options = attributes_for(options)
    end

    def call
      tag.p(text_or_content(text), **@options)
    end

    private

    attr_reader :text
  end
end
