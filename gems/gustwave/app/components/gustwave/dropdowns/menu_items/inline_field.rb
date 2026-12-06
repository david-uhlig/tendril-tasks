# frozen_string_literal: true

module Gustwave
  module Dropdowns
    module MenuItems
      # Use InlineField to render a checkbox, a radio button or a toggle in a
      # dropdown menu, with its label beside it and an optional helper text.
      # It is a Gustwave::Form::InlineField whose row is the menu item: the
      # row gets the menu's background on hover, and the label fills the
      # row, so a click anywhere beside the control reaches it. The control
      # keeps its own look.
      #
      # A list menu renders it through its +checkbox+, +radio+ and +toggle+
      # items, see Gustwave::Dropdowns::Menus::List:
      #
      #   <%= render Gustwave::Dropdown.new("Notifications") do |dropdown| %>
      #     <% dropdown.with_menu_list(list_options: { class: "p-3 space-y-1" }) do |menu| %>
      #       <% menu.with_item_checkbox(:email_digest, form: f, helper_text: "Once a week.") %>
      #       <% menu.with_item_toggle(:mentions, form: f, size: :sm) %>
      #     <% end %>
      #   <% end %>
      #
      # Its arguments, slots and parts are those of
      # Gustwave::Form::InlineField, so it binds to a form the same way: with
      # +attribute+ and +form:+ the field hands both to its control, and
      # Rails' helpers render the name, the ID and the checked state. The
      # controls must be inside the +<form>+, so render such a menu right
      # after its trigger, not elsewhere with +content_for:+.
      #
      #   <% menu.with_item_radio(:plan, form: f, value: "company") do |item| %>
      #     <% item.with_helper_text { "Billed per #{tag.strong("seat")}.".html_safe } %>
      #   <% end %>
      #
      # The radios of a group and +multiple+ checkboxes leave the attribute's
      # error message to their group (D15 in docs/design.md). Render it once
      # in the menu, e.g. with Gustwave::Form::ValidationMessage in the
      # list's block.
      #
      # @status alpha
      class InlineField < Gustwave::Form::InlineField
        # The keywords of a list's +checkbox+, +radio+ and +toggle+ items that
        # go to the item. The other keywords go to the control.
        ITEM_KEYWORDS = %i[
          label helper_text validation validation_message background_hover
          row_options control_cell_options text_options
        ].freeze

        # The column beside the control. It grows, so the label fills the row.
        part :text, "text-sm grow"

        # The label, a block, so it fills the column and the row is its click target
        part :label, "block font-medium"

        # The menu's background on hover, with room around the control and the text
        toggle :background_hover, { row: "p-2 rounded-sm hover:bg-gray-100 dark:hover:bg-gray-600" }, default: true

        # @param attribute [Symbol, String, nil] the attribute of the form's object the item is for. Requires +form+.
        # @param form [ActionView::Helpers::FormBuilder, nil] a Rails form builder, or any subclass. Passed to the control with the attribute.
        # @param background_hover [Boolean] whether the row gets the menu's background on hover, with padding around it. Defaults to +true+.
        # @param options [Hash] the other arguments of Gustwave::Form::InlineField, e.g. +label+, +helper_text+, +row_options+, and the HTML attributes of its +<div>+.
        # @raise [ArgumentError] for an +attribute+ without +form+.
        def initialize(attribute = nil, form: nil, background_hover: DEFAULT, **options)
          super(attribute, form:, **options)
          select_options(background_hover:)
        end
      end
    end
  end
end
