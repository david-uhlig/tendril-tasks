# frozen_string_literal: true

module Gustwave
  # Use TableHead to render an HTML table thead element
  #
  # To render a single row of +<th scope='col'>+ cells, use +with_column+.
  # For more flexibility, pass in a block. The block gets appended after the
  # row of +th+ cells (if any).
  #
  # === Basic Usage
  #
  # Use the simplified text argument or supply a block to the +with_column+ setter.
  #
  #   <%= render Gustwave::TableHead.new do |thead| %>
  #     <%= thead.with_column "First Name" %>
  #     <%= thead.with_column do %>Last Name<% end %>
  #   <% end %>
  #
  # === Usage with Block
  #
  # Alternatively, you can pass in a block to the +TableHead+ component. In this
  # case, you must wrap the +<th>+ cells in a +<tr>+ element.
  #
  #   <%= render Gustwave::TableHead.new do %>
  #     <tr>
  #       <th>First Name</th>
  #       <th>Last Name</th>
  #     </tr>
  #   <% end %>
  #
  # === Mixed Usage
  #
  # When you mix the two approaches, the +with_column+ cells will be rendered first,
  # followed by the block content.
  #
  #   <%= render Gustwave::TableHead.new do |thead| %>
  #     <%= thead.with_column "First Name" %>
  #     <%= thead.with_column "Last Name" %>
  #     <tr>
  #       <th>First Name</th>
  #       <th>Last Name</th>
  #     </tr>
  #   <% end %>
  #
  # @status alpha
  class TableHead < Gustwave::Component
    part :root, "text-xs text-gray-700 uppercase dark:text-gray-400"

    # The background of the head. With +:columns+ its columns have it.
    variant :striped, default: :none, values: {
      none: "bg-gray-50 dark:bg-gray-700",
      rows: "bg-gray-50 dark:bg-gray-700",
      columns: ""
    }

    renders_many_extensible :columns, "Column"

    # @param striped [Symbol] +:columns+ gives every other column a background. Defaults to +:none+, or the table's. Valid values are +:none+, +:rows+ and +:columns+.
    # @param options [Hash] additional options for the HTML tag, like class
    def initialize(striped: DEFAULT, **options)
      @striped_given = !striped.nil? && !striped.equal?(DEFAULT)
      select_options(striped:)
      @options = options
    end

    # Called by Gustwave::Table. The caller's own arguments win.
    #
    # @param striped [Symbol, nil] +:none+, +:rows+ or +:columns+.
    # @return [void]
    def apply_slot_context(striped: nil, **)
      select_options(striped:) unless striped.nil? || @striped_given
    end

    def before_render
      @config = attributes_for(@options)
      columns.each do |column|
        column.apply_slot_context(striped: option_value(:striped) == :columns) if column.respond_to?(:apply_slot_context)
      end
    end

    def call
      tag.thead **config do
        slots_and_content(column_slots_row)
      end
    end

    private
    attr_reader :config

    def column_slots_row
      tag.tr { safe_join(columns) } if columns?
    end

    # @status alpha
    class Column < Gustwave::Component
      part :root, "px-6 py-3"

      # Set by a Gustwave::TableHead with striped columns
      toggle :striped, "odd:bg-gray-50 odd:dark:bg-gray-800", internal: true

      # @param text [String, nil] the column's heading. Without it the block is the content.
      # @param options [Hash] the arguments and HTML attributes of the Gustwave::TableCell it renders, a +<th scope="col">+ by default.
      def initialize(text = nil, **options)
        @text = text
        @options = options
      end

      # Called by Gustwave::TableHead.
      #
      # @param striped [Boolean, nil] whether the column has a background in every other column.
      # @return [void]
      def apply_slot_context(striped: nil, **)
        select_options(striped:) unless striped.nil?
      end

      def before_render
        @config = { tag: :th, scope: "col" }.merge(attributes_for(@options))
      end

      def call
        render Gustwave::TableCell.new(**config) do
          text_or_content(text)
        end
      end

      private
      attr_reader :text, :config
    end
  end
end
