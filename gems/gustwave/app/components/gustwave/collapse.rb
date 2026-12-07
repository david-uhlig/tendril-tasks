# frozen_string_literal: true

module Gustwave
  # A block that a trigger shows and hides.
  #
  # The block is the content of the collapse, and the +trigger+ slot is the
  # button that toggles it. The trigger renders right before the block, as its
  # sibling, with no element around the two. The block starts closed, unless
  # +open+ is +true+, and its id is +id+.
  #
  #   render Gustwave::Collapse.new(id: "details") do |collapse|
  #     collapse.with_trigger_generic { "Details" }
  #     tag.p("Acme ships on Friday.")
  #   end
  #
  # The block is hidden with the +hidden+ class, which a display class on the
  # block would replace: +grid+ or +flex+ in +class+ shows the block on load.
  # Put layout classes on an element inside the block instead.
  #
  #   render Gustwave::Collapse.new(id: "times") do |collapse|
  #     collapse.with_trigger_generic { "Times" }
  #     tag.div(class: "grid grid-cols-2 gap-4") { safe_join([ start_time, end_time ]) }
  #   end
  #
  # Flowbite's JavaScript is required: it reads the trigger's
  # +data-collapse-toggle+ and toggles the block's +hidden+ class and the
  # trigger's +aria-expanded+. A trigger that renders elsewhere on the page
  # takes its attributes from +trigger_options+.
  #
  # @status alpha
  class Collapse < Gustwave::Component
    # The id of the block, which the triggers target
    attr_reader :id

    # Whether the block is shown on load.
    toggle :open, off: "hidden"

    # Use the +trigger+ slot, with +with_trigger_generic+ or +with_trigger_component+, to render the button that
    # toggles the block. Without it, the block has no trigger of its own: render one elsewhere with
    # +trigger_options+.
    #
    # The generic trigger type, +with_trigger_generic+, takes any block as the content of a
    # <tt>button</tt> of type +button+, and HTML attributes for that button.
    #
    # === Example
    # Renders the trigger as a plain button:
    #
    #   <%= render Gustwave::Collapse.new do |collapse| %>
    #     <% collapse.with_trigger_generic(class: "underline") { "Show details" } %>
    #     Details for Acme.
    #   <% end %>
    #
    # The +with_trigger_component+ setter renders any component as the trigger. The collapse merges its
    # wiring into the component's options, so the component has to put its HTML attributes on the element
    # that toggles. It defaults to Gustwave::Buttons::Inline.
    #
    # === Example
    # Renders the trigger as a text button with a trailing icon:
    #
    #   <%= render Gustwave::Collapse.new do |collapse| %>
    #     <% collapse.with_trigger_component("Show details", component: Gustwave::Buttons::Inline, color: :none, size: :none) do |button| %>
    #       <% button.with_trailing_visual_icon :chevron_down %>
    #     <% end %>
    #     Details for Acme.
    #   <% end %>
    #
    # @param options [Hash] HTML attributes for the trigger element, merged with the wiring (+generic+); HTML attributes and the component's own keywords (+component+).
    # @param args [Array] the arguments to pass to the component (+component+).
    # @param component [Class] the component to render as the trigger (+component+). Defaults to Gustwave::Buttons::Inline.
    renders_one_extensible :trigger, types: {
      generic: ->(**options, &block) {
        config = configure_html_attributes(options, type: "button", **trigger_options)
        tag.button(**config) { capture(&block) if block }
      },
      component: ->(*args, component: Gustwave::Buttons::Inline, **options) {
        component.new(*args, **configure_html_attributes(options, **trigger_options))
      }
    }

    # @param id [String, nil] the id of the block, which the triggers target. Generated when blank.
    # @param open [Boolean] whether the block is shown on load. Defaults to +false+.
    # @param options [Hash] additional HTML attributes for the block, e.g. +class+ or +data+.
    def initialize(id: nil, open: false, **options)
      @id = id.presence || generate_random_id(prefix: "collapse")
      select_options(open:)
      @options = attributes_for(options)
    end

    def open? = option_value(:open)

    def call
      safe_join([ trigger, tag.div(**@options, id:) { content } ])
    end

    # Returns the HTML attributes that make a trigger toggle the block, for
    # a trigger rendered apart from it, like Modal's +trigger_options+. They
    # point +data-collapse-toggle+ and +aria-controls+ at the block, and
    # +aria-expanded+ says whether it starts open. The trigger's own
    # attributes are merged in, and +data+ and +aria+ add to the wiring.
    #
    #   <%= button_tag "Details", type: "button", **collapse.trigger_options(class: "underline") %>
    #
    # @param attributes [Hash] the trigger's own HTML attributes.
    # @return [Hash] the HTML attributes of the trigger.
    def trigger_options(**attributes)
      configure_html_attributes(attributes, data: { collapse_toggle: id }, aria: { controls: id, expanded: open? })
    end

    # Returns the trigger attributes of the collapse with the given +id+, for
    # a trigger rendered apart from it, which knows only the id and whether
    # the block starts open.
    #
    #   <%= button_tag "Search", type: "button", **Gustwave::Collapse.trigger_options("search") %>
    #
    # @param id [String] the id of the block the trigger targets.
    # @param open [Boolean] whether the block starts open. Defaults to +false+.
    # @param attributes [Hash] the trigger's own HTML attributes.
    # @return [Hash] the HTML attributes of the trigger.
    def self.trigger_options(id, open: false, **attributes) = new(id:, open:).trigger_options(**attributes)
  end
end
