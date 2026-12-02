# frozen_string_literal: true

module Gustwave
  # Use TableRow to render an HTML table row
  #
  # \Table cells can be provided through slots or by passing in block content.
  # The +with_cell_td+ setter renders a +<td>+ HTML element. The +with_cell_th+ setter
  # renders a +<th scope="row">+ element. Block content gets
  # appended at the end of any provided cells.
  #
  # === Basic Usage
  #
  # Use +with_cell_td+ and +with_cell_th+ to pass in table cells.
  #
  #   <%= render Gustwave::TableRow.new do |tr| %>
  #     <% tr.with_cell_th do %>John Doe<% end %>
  #     <% tr.with_cell_td do %>Software Engineer<% end %>
  #   <% end %>
  #
  # === Usage with Block
  #
  # Alternatively, you can pass in block content..
  #
  #   <%= render Gustwave::TableRow.new do %>
  #     <th>John Doe</th>
  #     <td>Software Engineer</td>
  #   <% end %>
  #
  # @status alpha
  class TableRow < Gustwave::Component
    # The last row has no border. Pass <tt>class: "last:border-b"</tt> to keep it.
    part :root, "border-b dark:border-gray-700 border-gray-200 last:border-b-0"

    part :header_cell, "font-medium text-gray-900 dark:text-white whitespace-nowrap"

    # The background of the row. With +:columns+ its cells have it.
    variant :striped, default: :none, values: {
      none: "bg-white dark:bg-gray-800",
      rows: "odd:bg-white odd:dark:bg-gray-900 even:bg-gray-50 even:dark:bg-gray-800",
      columns: ""
    }

    # Striped rows turn darker than their gray stripe, so that it shows on every row
    toggle :hover, per: :striped, values: {
      none: "hover:bg-gray-50 dark:hover:bg-gray-600",
      rows: "hover:bg-gray-100 dark:hover:bg-gray-600",
      columns: "hover:bg-gray-50 dark:hover:bg-gray-600"
    }

    renders_many_extensible :cells, types: {
      td: ->(text = nil, **options) {
        Gustwave::TableCell.new(text, tag: :td, **options)
      },
      th: ->(text = nil, **options) {
        config = { tag: :th, scope: "row" }.merge(attributes_for(:header_cell, options))
        Gustwave::TableCell.new(text, **config)
      }
    }

    # @param hover [Boolean] whether a row changes its background under the pointer. Defaults to +false+, or the table's.
    # @param striped [Symbol] +:rows+ gives every other row a background, +:columns+ every other column. Defaults to +:none+, or the table's. Valid values are +:none+, +:rows+ and +:columns+.
    # @param options [Hash] additional options for the HTML tag.
    def initialize(hover: DEFAULT, striped: DEFAULT, **options)
      @hover_given = !hover.nil? && !hover.equal?(DEFAULT)
      @striped_given = !striped.nil? && !striped.equal?(DEFAULT)
      select_options(hover:, striped:)
      @options = options
    end

    # Called by Gustwave::TableBody. The caller's own arguments win.
    #
    # @param hover [Boolean, nil] whether a row changes its background under the pointer.
    # @param striped [Symbol, nil] +:none+, +:rows+ or +:columns+.
    # @return [void]
    def apply_slot_context(hover: nil, striped: nil, **)
      select_options(hover:) unless hover.nil? || @hover_given
      select_options(striped:) unless striped.nil? || @striped_given
    end

    def before_render
      @config = attributes_for(@options)
      cells.each do |cell|
        cell.apply_slot_context(striped: option_value(:striped) == :columns) if cell.respond_to?(:apply_slot_context)
      end
    end

    def call
      tag.tr **config do
        slots_and_content(cells)
      end
    end

    private
    attr_reader :config
  end
end
