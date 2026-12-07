# frozen_string_literal: true

module Gustwave
  # Use Accordion to stack headings that each show or hide a panel of
  # content. Add the headings with +with_item+, see Gustwave::Accordions::Item
  # for the parts of an item.
  #
  #   <%= render Gustwave::Accordion.new do |accordion| %>
  #     <% accordion.with_item("What is Acme?", open: true) do |item| %>
  #       <% item.with_panel do %>Acme is a company.<% end %>
  #     <% end %>
  #     <% accordion.with_item("Where is Acme?") do |item| %>
  #       <% item.with_panel do %>Acme is in the desert.<% end %>
  #     <% end %>
  #   <% end %>
  #
  # Opening an item closes the others, unless the accordion is +always_open+.
  # Then the items open and close on their own:
  #
  #   <%= render Gustwave::Accordion.new(always_open: true) do |accordion| %>
  #     <% accordion.with_item("What is Acme?", open: true) { |item| item.with_panel { "Acme is a company." } } %>
  #     <% accordion.with_item("Where is Acme?", open: true) { |item| item.with_panel { "Acme is in the desert." } } %>
  #   <% end %>
  #
  # The +style+ picks between a box (+:default+) and plain lines between the
  # items (+:divided+). The +heading_tag+ is the heading level of the items'
  # buttons in the document outline, so a nested accordion takes the next level:
  #
  #   <%= render Gustwave::Accordion.new(style: :divided, heading_tag: :h3) do |accordion| %>
  #     <% accordion.with_item("What is Acme?") { |item| item.with_panel { "Acme is a company." } } %>
  #   <% end %>
  #
  # The server renders the items' state: the first item given +open: true+ is
  # open in an accordion that isn't +always_open+, every item given it in one
  # that is. Flowbite's JavaScript opens and closes the items from there.
  #
  # === Active and inactive classes
  #
  # Flowbite's JS swaps the +active+ and +inactive+ classes of an item's button
  # when it opens and closes. The classes of the two states must not share a
  # class, and an item's own +class:+ must not conflict with its state's
  # classes, or the swap breaks.
  #
  # @status alpha
  class Accordion < Gustwave::Component
    # The classes of the open item's button, which Flowbite's JS swaps with the +inactive+ ones.
    part :active
    # The classes of the closed items' buttons, which Flowbite's JS swaps with the +active+ ones.
    part :inactive

    # The heading level of the items' buttons
    option :heading_tag, default: :h2, values: %i[h1 h2 h3 h4 h5 h6]

    # Lets several items be open at once. Opening an item closes the others otherwise.
    toggle :always_open

    # The classes of the open and closed items' buttons for each +style+. A
    # +style+ also sets the classes of the items, see Gustwave::Accordions::Item.
    variant :style, default: :default, allow_none: false, values: {
      default: {
        active: "bg-gray-100 dark:bg-gray-800 text-gray-900 dark:text-white",
        inactive: "text-gray-500 dark:text-gray-400"
      },
      divided: {
        active: "bg-white dark:bg-gray-900 text-gray-900 dark:text-white",
        inactive: "text-gray-500 dark:text-gray-400"
      }
    }

    # Adds an item to the accordion. The accordion sets its position, state
    # classes and IDs once all items are added.
    #
    #   accordion.with_item("What is Acme?", open: true) do |item|
    #     item.with_panel { "Acme is a company." }
    #   end
    #
    # @param text [String, nil] the title of the item. Takes precedence over block content.
    # @param options [Hash] arguments of Gustwave::Accordions::Item, e.g. +open+ and +arrow+, and the HTML attributes of its button.
    renders_many_extensible :items, ->(text = nil, **options) {
      Gustwave::Accordions::Item.new(text, **options)
    }

    # @param id [String, nil] the id of the root element, which the ids of the items derive from. Defaults to a random id.
    # @param always_open [Boolean] whether several items can be open at once. Defaults to +false+: opening an item closes the others.
    # @param style [Symbol] the look of the accordion. Defaults to +:default+, a box. Valid values are +:default+ and +:divided+, plain lines between the items.
    # @param heading_tag [Symbol] the element around each item's button, i.e. its heading level. Defaults to +:h2+. Valid values are +:h1+ to +:h6+.
    # @param active_class [String, nil] classes of the open item's button that replace the style's, e.g. +"bg-blue-100 text-blue-600"+. They win conflicts with the style's classes.
    # @param inactive_class [String, nil] classes of the closed items' buttons that replace the style's. They win conflicts with the style's classes.
    # @param options [Hash] additional HTML attributes of the root element.
    def initialize(id: nil, always_open: false, style: DEFAULT, heading_tag: DEFAULT, active_class: nil, inactive_class: nil, **options)
      @id = id || generate_random_id(prefix: "accordion")
      @active_class = active_class
      @inactive_class = inactive_class
      @options = options

      select_options(always_open:, style:, heading_tag:)
    end

    def before_render
      # Evaluates the block first, so the items are set
      content

      @active_classes = classes(:active, class: @active_class)
      @inactive_classes = classes(:inactive, class: @inactive_class)
      configure_items
    end

    def call
      tag.div(**root_attributes) { safe_join(items) }
    end

    private

    attr_reader :id

    def configure_items
      open = open_indexes

      items.each_with_index do |item, index|
        item.apply_slot_context(position: position(index), style: option_value(:style), heading_tag: option_value(:heading_tag),
                                open: open.include?(index), classes: { active: @active_classes, inactive: @inactive_classes },
                                ids: { heading: "#{id}-heading-#{index + 1}", body: "#{id}-body-#{index + 1}" })
      end
    end

    # Every item that asks to be open when several can be, else the first.
    def open_indexes
      requested = items.each_index.select { |index| items[index].open? }
      option_value(:always_open) ? requested : requested.first(1)
    end

    # :only for a single item, otherwise :first, :middle or :last
    def position(index)
      return :only if items.size == 1
      return :first if index.zero?
      return :last if index == items.size - 1

      :middle
    end

    def root_attributes
      data = (@options[:data] || {}).merge(
        accordion: option_value(:always_open) ? "open" : "collapse",
        "active-classes": @active_classes,
        "inactive-classes": @inactive_classes
      )
      attributes_for(@options.merge(id:, data:))
    end
  end
end
