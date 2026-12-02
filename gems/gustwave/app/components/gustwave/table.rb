# frozen_string_literal: true

module Gustwave
  # Use Table to render an HTML table element
  #
  # \Table +caption+, +head+, and +body+ can be provided through slots or by passing
  # in block content.
  # * The +caption+ slot renders a +<caption>+ HTML element
  # * The +head+ slot renders a +<thead>+ HTML element
  # * The +body+ slot renders a +<tbody>+ HTML element
  # * The +foot+ slot renders a +<tfoot>+ HTML element
  #
  # Block content gets appended at the end of any provided slots.
  #
  # === Rows
  #
  # Pass +hover: true+ to change a row's background under the pointer, and
  # +striped:+ to give every other row or column a background. The table passes
  # both down to the rows and columns set with slots:
  #
  #   <%= render Gustwave::Table.new(hover: true, striped: :rows) do |table| %>
  #     <% table.with_head do |head| %>
  #       <% head.with_column "Item" %>
  #       <% head.with_column "Amount" %>
  #     <% end %>
  #     <% table.with_body do |body| %>
  #       <% @supplies.each do |supply| %>
  #         <% body.with_row do |row| %>
  #           <% row.with_cell_th supply.item %>
  #           <% row.with_cell_td supply.amount %>
  #         <% end %>
  #       <% end %>
  #     <% end %>
  #   <% end %>
  #
  # A slot's own +hover:+ or +striped:+ wins. Block content doesn't receive
  # them, so a Gustwave::TableRow rendered there takes its own.
  #
  # Column stripes count the cells of a row, so a +colspan+ shifts them, and
  # keep their color under the pointer.
  #
  # @status alpha
  class Table < Gustwave::Component
    part :root, "w-full text-sm text-left rtl:text-right text-gray-500 dark:text-gray-400"

    # Passed down to the body's rows
    toggle :hover

    # Passed down to the head's columns and the body's rows
    option :striped, default: :none, values: %i[none rows columns]

    renders_one_extensible :caption, Gustwave::TableCaption

    renders_one_extensible :head, Gustwave::TableHead

    renders_one_extensible :body, Gustwave::TableBody

    renders_one_extensible :foot, Gustwave::TableFoot

    # @param hover [Boolean] whether a row changes its background under the pointer. Defaults to +false+.
    # @param striped [Symbol] +:rows+ gives every other row a background, +:columns+ every other column. Defaults to +:none+. Valid values are +:none+, +:rows+ and +:columns+.
    # @param options [Hash] additional options for the HTML tag.
    def initialize(hover: false, striped: DEFAULT, **options)
      select_options(hover:, striped:)
      @config = attributes_for(options)
    end

    def before_render
      [ head, body ].each do |section|
        next unless section.respond_to?(:apply_slot_context)

        section.apply_slot_context(hover: option_value(:hover), striped: option_value(:striped))
      end
    end

    def call
      tag.table **config do
        slots_and_content(caption, head, body, foot)
      end
    end

    private
    attr_reader :config
  end
end
