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
  #     collapse.with_trigger { "Details" }
  #     tag.p("Acme ships on Friday.")
  #   end
  #
  # The block is hidden with the +hidden+ class, which a display class on the
  # block would replace: +grid+ or +flex+ in +class+ shows the block on load.
  # Put layout classes on an element inside the block instead.
  #
  #   render Gustwave::Collapse.new(id: "times") do |collapse|
  #     collapse.with_trigger { "Times" }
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

    # The button that toggles the block, with its block as the content of a
    # <tt>button</tt> of type +button+. Its options are HTML attributes of that
    # button, merged with the wiring. Without it, the block has no trigger of
    # its own: render one elsewhere with +trigger_options+.
    #
    #   <%= render Gustwave::Collapse.new do |collapse| %>
    #     <% collapse.with_trigger(class: "underline") { "Show details" } %>
    #     Details for Acme.
    #   <% end %>
    #
    # To use a component as the trigger, render it right before the collapse
    # with +trigger_options+, which gives the same markup:
    #
    #   <%= render Gustwave::Buttons::Inline.new("Show details", **Gustwave::Collapse.trigger_options("details")) do |button| %>
    #     <% button.with_trailing_visual_icon :chevron_down %>
    #   <% end %>
    #   <%= render Gustwave::Collapse.new(id: "details") do %>
    #     Details for Acme.
    #   <% end %>
    #
    # @param options [Hash] HTML attributes of the trigger button, merged with the wiring.
    renders_one_extensible :trigger, ->(**options, &block) {
      config = configure_html_attributes(options, type: "button", **trigger_options)
      tag.button(**config) { capture(&block) if block }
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
