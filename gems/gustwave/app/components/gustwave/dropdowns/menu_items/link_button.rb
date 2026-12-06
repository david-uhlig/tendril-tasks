# frozen_string_literal: true

module Gustwave
  module Dropdowns
    module MenuItems
      # Use LinkButton to render a Gustwave::Button element as an anchor.
      #
      # +icon+ and +trailing_icon+ come styled for a menu item. Visuals set
      # through the button's +leading_*+ and +trailing_*+ slots need that
      # styling from the caller. This right-aligned trailing icon:
      #
      #   <%= render Gustwave::Dropdown.new "Dropdown" do |dropdown| %>
      #     <% dropdown.with_menu_list do |menu| %>
      #       <% menu.with_item_link "Menu Item", trailing_icon: :check, href: "#" %>
      #     <% end %>
      #   <% end %>
      #
      # Is equivalent to:
      #
      #   <%= render Gustwave::Dropdown.new "Dropdown" do |dropdown| %>
      #     <% dropdown.with_menu_list do |menu| %>
      #       <% menu.with_item_link "Menu Item", href: "#" do |link| %>
      #         <% link.with_trailing_visual_icon :check, class: "ms-auto h-[1.5em]" %>
      #       <% end %>
      #     <% end %>
      #   <% end %>
      #
      # @see Gustwave::Button
      #
      # @status alpha
      class LinkButton < Gustwave::Dropdowns::MenuItems::Base
        delegate_missing_to :button_component

        part :leading_icon, "h-[1.5em]"
        part :trailing_icon, "ms-auto h-[1.5em]"

        # @param text [String, nil] the text to appear on the dropdown button. Takes precedent over block content.
        # @param href [String] the URL to link to.
        # @param icon [Symbol, nil] the icon identifier rendered as leading visual menu item. Pass in +nil+ to not render an icon.
        # @param trailing_icon [Symbol, nil] the icon identifier rendered as trailing visual on the trigger button. Pass in +nil+ to not render an icon.
        # @param options [Hash] additional options passed to the Gustwave::Button component.
        def initialize(
          text = nil,
          href: "#",
          icon: nil,
          trailing_icon: nil,
          **options
        )
          kwargs = { href: }
          @text = text
          @icon = icon
          @trailing_icon = trailing_icon
          @config = { **kwargs, color: :none, size: :none, tag: :a, tabindex: "-1" }
                      .merge(attributes_for(options))
        end

        def call
          # Evaluate the block even when +text+ replaces its output, as it may set the button's slots
          content
          render button_component do
            it.with_leading_visual_icon(icon, class: classes(:leading_icon)) if icon
            it.with_trailing_visual_icon(trailing_icon, class: classes(:trailing_icon)) if trailing_icon
            text_or_content(text)
          end
        end

        private
        attr_reader :config, :icon, :trailing_icon, :text

        def button_component
          @button_component ||= Gustwave::Button.for(config[:theme]).new(**config.except(:theme))
        end
      end
    end
  end
end
