# frozen_string_literal: true

module Gustwave
  # Use TableCell to render an HTML table data cell (td) or a table header
  # element (th)
  #
  # === Basic Usage
  #
  #   <%= render Gustwave::TableCell.new("John Doe") %>
  #   # => <td class="px-6 py-4">John Doe</td>
  #
  # === Usage with block
  #
  # Supply a block for complex content.
  #
  #   <%= render Gustwave::TableCell.new do %>
  #     <span>John Doe</span>
  #   <% end %>
  #   # => <td class="px-6 py-4"><span>John Doe</span></td>
  #
  # @status alpha
  class TableCell < Gustwave::Component
    part :root, "px-6 py-4"

    option :tag, default: :td, values: %i[td th]

    # Set by a Gustwave::TableRow with striped columns
    toggle :striped, "odd:bg-gray-50 odd:dark:bg-gray-800", internal: true

    # @param text [String] text to display inside the cell. Takes precedent over block content.
    # @param tag [Symbol] HTML tag for the table cell, usually :td or :th.
    # @param options [Hash] additional options for the HTML tag.
    def initialize(text = nil, tag: DEFAULT, **options)
      select_options(tag:)
      @tag = option_value(:tag)
      @text = text
      @options = options
    end

    # Called by Gustwave::TableRow.
    #
    # @param striped [Boolean, nil] whether the cell has a background in every other column.
    # @return [void]
    def apply_slot_context(striped: nil, **)
      select_options(striped:) unless striped.nil?
    end

    def before_render
      @config = attributes_for(@options)
    end

    def call
      content_tag(tag, **config) do
        text_or_content(text)
      end
    end

    private
    attr_reader :config, :tag, :text
  end
end
