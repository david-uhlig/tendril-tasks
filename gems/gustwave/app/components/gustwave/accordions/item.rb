# frozen_string_literal: true

module Gustwave
  # Parts of Gustwave::Accordion, i.e. its items.
  module Accordions
    # One item of Gustwave::Accordion: a heading with a button that shows or
    # hides the item's +panel+. Renders only inside a Gustwave::Accordion; the
    # accordion sets its position, state classes and IDs.
    #
    # Add an item with the accordion's +with_item+. Its text, or else its
    # block, is the title, and the +panel+ slot is what the button shows:
    #
    #   <%= render Gustwave::Accordion.new do |accordion| %>
    #     <% accordion.with_item("What is Acme?", open: true) do |item| %>
    #       <% item.with_panel do %>Acme is a company.<% end %>
    #     <% end %>
    #     <% accordion.with_item do |item| %>
    #       <strong>Where</strong> is Acme?
    #       <% item.with_panel(class: "bg-gray-50", content_options: { class: "text-sm" }) do %>Acme is in the desert.<% end %>
    #     <% end %>
    #   <% end %>
    #
    # The arrow beside the title rotates when the item opens and closes. Pick
    # another icon with +arrow:+, or +nil+ for none. The +arrow+ slot does the
    # same and takes the icon's options:
    #
    #   <%= render Gustwave::Accordion.new do |accordion| %>
    #     <% accordion.with_item("Without an arrow", arrow: nil) { |item| item.with_panel { "Acme is a company." } } %>
    #     <% accordion.with_item("With another arrow") do |item| %>
    #       <% item.with_arrow(:chevron_down_compact, class: "text-blue-600") %>
    #       <% item.with_panel { "Acme is in the desert." } %>
    #     <% end %>
    #   <% end %>
    #
    # Icons that don't rotate go before the title or after it, before the arrow:
    #
    #   <%= render Gustwave::Accordion.new do |accordion| %>
    #     <% accordion.with_item("Need help?", arrow: nil) do |item| %>
    #       <% item.with_leading_visual_icon(:info_circle) %>
    #       <% item.with_trailing_visual_icon(:question_circle) %>
    #       <% item.with_panel { "Ask Acme." } %>
    #     <% end %>
    #   <% end %>
    #
    # @status alpha
    class Item < Gustwave::Component
      include Gustwave::Visuals

      # Set when a leading visual is present: the title lines it up with the text.
      # Declared before +renders_visuals+, so it replaces the concern's toggle.
      toggle :has_visual, { title: "flex items-center gap-2" }, internal: true

      renders_visuals :leading_visuals, :trailing_visuals

      # The heading level of the button, selected by Gustwave::Accordion.
      option :heading_tag, default: :h2, values: %i[h1 h2 h3 h4 h5 h6], internal: true

      # The element around the button
      part :heading
      # The button that shows and hides the panel. The accordion adds the classes of its state.
      part :button
      # The title inside the button
      part :title
      # The arrow beside the title
      part :arrow, "w-3 h-3 shrink-0"
      # The element Flowbite's JS shows and hides. Its +hidden+ class is added apart from these.
      part :panel
      # The element inside the panel that holds its content
      part :panel_content
      # The visuals' size. Replaces Gustwave::Visuals' part.
      part :visual, "w-5 h-5 shrink-0"

      # Selected by Gustwave::Accordion: the box of the default style, or the plain lines of the divided style.
      variant :style, default: :default, allow_none: false, internal: true, values: {
        default: {
          button: "flex items-center justify-between w-full p-5 font-medium text-start border border-b-0 border-gray-200 focus:ring-4 focus:ring-gray-200 dark:focus:ring-gray-800 dark:border-gray-700 hover:bg-gray-100 dark:hover:bg-gray-800 gap-3",
          panel_content: "p-5 border border-b-0 border-gray-200 dark:border-gray-700"
        },
        divided: {
          button: "flex items-center justify-between w-full py-5 font-medium text-start border-b border-gray-200 dark:border-gray-700 gap-3",
          panel_content: "py-5 border-b border-gray-200 dark:border-gray-700"
        }
      }

      # Selected by Gustwave::Accordion. The box of the default style rounds
      # its first button and closes at the last item. The divided style has no
      # edges.
      variant :position, default: :only, allow_none: false, internal: true, unless: { style: :divided }, values: {
        only: { button: "rounded-t-xl border-b", panel_content: "border-b border-t-0" },
        first: { button: "rounded-t-xl" },
        middle: "",
        last: { button: "border-b", panel_content: "border-b border-t-0" }
      }

      # Whether the item is open when it's rendered. The accordion decides which
      # items open: only the first one asking to be, or all of them when it's
      # +multiple+. A closed item points its arrow down.
      toggle :open, off: { arrow: "rotate-180" }

      # The panel of the item, shown while the item is open. Its options are
      # HTML attributes of the outer element, which Flowbite's JS shows and
      # hides, also in +html:+. +content_options+ are the HTML attributes of
      # the element inside it, which has the padding and borders.
      #
      #   item.with_panel(class: "bg-gray-50", content_options: { class: "text-sm" }) do
      #     "Acme is a company."
      #   end
      #
      # @param content_options [Hash] HTML attributes of the element inside the panel, e.g. +class+.
      # @param options [Hash] HTML attributes of the panel element, e.g. +class+.
      renders_one_extensible :panel, ->(content_options: {}, **options, &block) {
        @panel_options = configure_html_attributes(options)
        @panel_content_options = configure_html_attributes(content_options)
        block ? capture(&block) : ""
      }

      # The arrow beside the title, which rotates with the state. It's an icon
      # that Flowbite's JS finds through +data-accordion-icon+. Rendered by
      # default, see +arrow:+ to change or remove it.
      #
      #   item.with_arrow(:chevron_down_compact, class: "text-blue-600")
      #
      # @param name [Symbol] the icon to use. Defaults to +:chevron_up_compact+.
      # @param options [Hash] additional HTML attributes of the icon.
      renders_one_extensible :arrow, ->(name = :chevron_up_compact, **options) {
        options = configure_html_attributes(options, aria: { hidden: true }, data: { "accordion-icon": true })
        Gustwave::Icon.new(name, **attributes_for(:arrow, options))
      }

      # The arrow rendered when no +arrow+ is set. Public, because
      # ViewComponent only finds +default_<slot>+ methods that are public.
      #
      # @return [Gustwave::Icon, nil] the arrow, or +nil+ for an item given +arrow: nil+.
      def default_arrow
        build_slot_arrow(@arrow) if @arrow
      end

      # @param text [String, nil] the title of the item. Takes precedence over block content.
      # @param open [Boolean] whether the item is open. Unless the accordion is +multiple+, only the first item given +open: true+ is.
      # @param arrow [Symbol, nil] the icon of the arrow, a shorthand for the +arrow+ slot. Defaults to +:chevron_up_compact+. Pass +nil+ for no arrow.
      # @param options [Hash] additional HTML attributes of the button.
      def initialize(text = nil, open: false, arrow: :chevron_up_compact, **options)
        @text = text
        @arrow = arrow
        @options = options

        select_options(open:)
      end

      # @return [Boolean] whether the item asks to be open. Before Gustwave::Accordion renders it, this is the +open:+ it was given.
      def open?
        option_value(:open)
      end

      # Called by Gustwave::Accordion before rendering each item. This is
      # extension API: a parent may pass more keywords later, so unknown
      # keywords are ignored.
      #
      # @param position [Symbol] +:only+, +:first+, +:middle+ or +:last+, the item's place in the accordion.
      # @param style [Symbol] +:default+ or +:divided+, the accordion's +style+.
      # @param heading_tag [Symbol] +:h1+ to +:h6+, the accordion's +heading_tag+.
      # @param open [Boolean] whether the item is open.
      # @param classes [Hash] the classes of the item's button in each state, with the keys below.
      # @option classes [String, nil] :active the classes of an open item's button.
      # @option classes [String, nil] :inactive the classes of a closed item's button.
      # @param ids [Hash] the ids of the item's elements, with the keys below.
      # @option ids [String] :heading the id of the heading, which the panel is labelled by.
      # @option ids [String] :body the id of the panel, which the button toggles.
      # @return [void]
      def apply_slot_context(position:, style:, heading_tag:, open:, classes:, ids:, **)
        select_options(position:, style:, heading_tag:, open:)
        @states = classes
        @ids = ids
      end

      def before_render
        raise ArgumentError, "Gustwave::Accordions::Item renders only inside a Gustwave::Accordion" unless @ids

        # Evaluates the block first, so the arrow, the visuals and the panel are set
        content
        select_options(has_visual: leading_visuals?)
      end

      def call
        safe_join([ heading_element, panel_element ])
      end

      private

      attr_reader :text

      def heading_element
        tag.public_send(option_value(:heading_tag), button_element, id: @ids[:heading], class: classes(:heading))
      end

      def button_element
        title = tag.span(slots_and_content(leading_visuals, text.presence || content.presence, append_content: false), class: classes(:title))
        tag.button(slots_and_content(title, trailing_visuals, arrow, append_content: false), **button_attributes)
      end

      # The state classes win conflicts with the button's own classes, and the
      # caller's class: wins conflicts with both. A caller's class: that
      # conflicts with the state's classes breaks the swap Flowbite's JS does,
      # see Gustwave::Accordion.
      def button_attributes
        state = @states[open? ? :active : :inactive]

        {
          **@options.except(:class),
          type: "button",
          class: classes(:button, class: [ state, @options[:class] ]),
          "data-accordion-target": "##{@ids[:body]}",
          "aria-expanded": open?.to_s,
          "aria-controls": @ids[:body]
        }
      end

      # The +hidden+ class is added apart from the panel's classes, which could
      # replace it, e.g. +flex+.
      def panel_element
        attributes = attributes_for(:panel, @panel_options || {})
        hidden = ("hidden" unless open?)

        tag.div(
          tag.div(panel.to_s, **attributes_for(:panel_content, @panel_content_options || {})),
          **attributes, id: @ids[:body], "aria-labelledby": @ids[:heading], class: [ hidden, attributes[:class] ].compact_blank.join(" ").presence
        )
      end
    end
  end
end
