# frozen_string_literal: true

module Gustwave
  # Use Paragraph to render a block of text in a +<p>+ element.
  #
  # A paragraph has no margin, so it sits flush against its neighbours. Space
  # several paragraphs with a wrapper, e.g. +space-y-3+.
  #
  #   <%= render Gustwave::Paragraph.new("Track work across the enterprise.") %>
  #   <%= render Gustwave::Paragraph.new("Centered", class: "text-center") %>
  #   <%= render Gustwave::Paragraph.new do %>
  #     Read the <a href="/docs">docs</a>.
  #   <% end %>
  #
  # @status alpha
  class Paragraph < Gustwave::Component
    variant :color, default: :default, values: {
      default: "text-gray-500 dark:text-gray-400"
    }

    # @param text [String, nil] the text. Without it the block is the content.
    # @param color [Symbol] Defaults to +:default+, gray. +:none+ adds no color classes.
    # @param options [Hash] the HTML attributes of the +<p>+.
    def initialize(text = nil, color: DEFAULT, **options)
      @text = text
      select_options(color:)
      @options = attributes_for(options)
    end

    def call
      tag.p(text_or_content(text), **@options)
    end

    private

    attr_reader :text
  end
end
