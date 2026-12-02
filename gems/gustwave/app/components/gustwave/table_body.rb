# frozen_string_literal: true

module Gustwave
  # Use TableBody to render an HTML tbody element
  #
  # \Table rows can be provided through slots or by passing in block content.
  # The +with_row+ setter renders a +<tr>+ HTML element. Block content
  # gets appended at the end of any provided rows.
  #
  # === Basic Usage
  #
  # Use +with_row+ to pass in table rows.
  #
  #   <%= render Gustwave::TableBody.new do |tbody| %>
  #     <% tbody.with_row do %>
  #       <td>First Name</td>
  #       <td>Last Name</td>
  #     <% end %>
  #   <% end %>
  #
  # === Usage with Block
  #
  # Alternatively, you can pass in block content.
  #
  #   <%= render Gustwave::TableBody.new do %>
  #     <tr>
  #       <td>First Name</td>
  #       <td>Last Name</td>
  #     </tr>
  #   <% end %>
  #
  # @status alpha
  class TableBody < Gustwave::Component
    # Passed down to the rows
    toggle :hover

    # Passed down to the rows
    option :striped, default: :none, values: %i[none rows columns]

    renders_many_extensible :rows, Gustwave::TableRow

    # @param hover [Boolean] whether a row changes its background under the pointer. Defaults to +false+, or the table's.
    # @param striped [Symbol] +:rows+ gives every other row a background, +:columns+ every other column. Defaults to +:none+, or the table's. Valid values are +:none+, +:rows+ and +:columns+.
    # @param options [Hash] additional options for the HTML tag, like class
    def initialize(hover: DEFAULT, striped: DEFAULT, **options)
      @hover_given = !hover.nil? && !hover.equal?(DEFAULT)
      @striped_given = !striped.nil? && !striped.equal?(DEFAULT)
      select_options(hover:, striped:)
      @config = configure_html_attributes(options)
    end

    # Called by Gustwave::Table. The caller's own arguments win.
    #
    # @param hover [Boolean, nil] whether a row changes its background under the pointer.
    # @param striped [Symbol, nil] +:none+, +:rows+ or +:columns+.
    # @return [void]
    def apply_slot_context(hover: nil, striped: nil, **)
      select_options(hover:) unless hover.nil? || @hover_given
      select_options(striped:) unless striped.nil? || @striped_given
    end

    def before_render
      rows.each do |row|
        next unless row.respond_to?(:apply_slot_context)

        row.apply_slot_context(hover: option_value(:hover), striped: option_value(:striped))
      end
    end

    def call
      tag.tbody **config do
        slots_and_content(rows)
      end
    end

    private
    attr_reader :config
  end
end
