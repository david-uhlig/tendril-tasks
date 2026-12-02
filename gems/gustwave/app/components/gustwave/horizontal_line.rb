# frozen_string_literal: true

module Gustwave
  # Use HorizontalLine to separate sections of content with a horizontal line.
  #
  # Spacing around the line is up to the caller, e.g. +class: "my-8"+.
  #
  #   <%= render Gustwave::HorizontalLine.new(class: "my-8") %>
  #   <%= render Gustwave::HorizontalLine.new(shape: :trimmed, class: "my-4 md:my-10") %>
  #
  # Pass a text to show it in the middle of the line:
  #
  #   <%= render Gustwave::HorizontalLine.new("or", class: "w-64 my-8") %>
  #
  # An icon or any other component goes in the block:
  #
  #   <%= render Gustwave::HorizontalLine.new(class: "w-64 h-1 my-8 rounded-sm", content_options: { class: "px-4" }) do %>
  #     <%= render Gustwave::Icon.new(:quote, theme: :solid, class: "-m-1 text-gray-700 dark:text-gray-300") %>
  #   <% end %>
  #
  # The text or block covers the line with the page's background. Match another
  # background, e.g. a card's, with +content_options+:
  #
  #   <%= render Gustwave::HorizontalLine.new("or", content_options: { class: "dark:bg-gray-800" }) %>
  #
  # With a text or block, a margin in +class+ adds to the spacing of a parent
  # with +space-y-*+ or +gap-*+. Leave it out there, or space the element around
  # the line with +wrapper_options+.
  #
  # @status alpha
  class HorizontalLine < Gustwave::Component
    part :root, "mx-auto border-0 dark:bg-gray-700", unless: { shape: :none }

    variant :shape, default: :default, values: {
      default: "w-full h-px bg-gray-200",
      trimmed: "w-48 h-1 bg-gray-100 rounded-sm",
      squared: "w-8 h-8 bg-gray-200 rounded-sm"
    }

    # Unlike Flowbite's: relative, so the content centers on the line and not on
    # the nearest positioned ancestor, and flex instead of inline-flex, which
    # sits on a text baseline with uneven space above and below
    part :wrapper, "relative flex items-center justify-center w-full"

    part :content, "absolute px-3 font-medium text-gray-900 -translate-x-1/2 bg-white left-1/2 dark:text-white dark:bg-gray-900"

    # @param text [String, nil] the text in the middle of the line. Without it the block is the content.
    # @param shape [Symbol] the shape of the line. Defaults to +:default+, a thin gray line. Valid values are +:default+, +:trimmed+, +:squared+ and +:none+, which adds no classes.
    # @param content_options [Hash] the HTML attributes of the element around the text or block.
    # @param wrapper_options [Hash] the HTML attributes of the +<div>+ around the line and its text or block. Only with one of them.
    # @param options [Hash] the HTML attributes of the +<hr>+, also with a text or block.
    def initialize(text = nil, shape: DEFAULT, content_options: {}, wrapper_options: {}, **options)
      @text = text
      select_options(shape:)
      @content_options = attributes_for(:content, content_options)
      @wrapper_options = attributes_for(:wrapper, wrapper_options)
      @options = attributes_for(options)
    end

    def call
      line = tag.hr(**@options)
      body = text_or_content(text)
      return line if body.blank?

      # A block may hold any element, so it goes in a div
      element = content_tag(text.present? ? :span : :div, body, **@content_options)
      tag.div(safe_join([ line, element ]), **@wrapper_options)
    end

    private

    attr_reader :text
  end
end
