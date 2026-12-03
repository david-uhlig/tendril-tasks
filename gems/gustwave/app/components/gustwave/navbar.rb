# frozen_string_literal: true

module Gustwave
  # Use Navbar to render a responsive navigation bar:
  # a brand, a row of actions, and a menu of items that collapses behind a
  # hamburger toggle on small screens.
  #
  # Slot structure (all optional)
  # - +brand+ (any HTML markup, as a link when +href+ is given)
  # - +actions+ (any HTML markup), e.g. a call to action or a user menu
  # - +menu_header+ (any HTML markup), in the collapsing menu above its items
  # - +items+, the menu's list items:
  #   - +link+ (Gustwave::Navbars::Link), set with +with_item_link+
  #   - +dropdown+ (Gustwave::Dropdown), set with +with_item_dropdown+
  #   - +mega_menu_toggle+ (a button that opens the mega menu), set with +with_item_mega_menu_toggle+
  #   - +generic+ (any HTML markup), set with +with_item_generic+
  # - +mega_menu+ (any HTML markup), a full-width panel below the navbar's row
  #
  # The actions and the hamburger toggle share a row. The toggle only renders
  # when the navbar has items or a menu header, and it controls the menu, whose
  # id is +menu_id+.
  #
  # Other items go in a +generic+ item. Use +class: "md:hidden"+ on it to show
  # it on small screens only.
  #
  # Content that belongs above the items, outside their box, e.g. a search field
  # for small screens, goes in the menu header. The caller spaces and hides it:
  #
  #   navbar.with_menu_header do
  #     tag.div(class: "mt-3 md:hidden") { render Gustwave::Form::Input.new(type: :search, aria: { label: "Search" }) }
  #   end
  #
  #   render Gustwave::Navbar.new do |navbar|
  #     navbar.with_brand(href: "/") do
  #       safe_join([
  #         render(Gustwave::Icon.new(:rocket, theme: :solid, position: :standalone, class: "size-8 text-blue-700 dark:text-blue-500")),
  #         tag.span("Acme", class: "self-center text-2xl font-semibold whitespace-nowrap dark:text-white")
  #       ])
  #     end
  #     navbar.with_item_link("Home", href: "/", active: true)
  #     navbar.with_item_link("About", href: "/about")
  #   end
  #
  # A +dropdown+ item is a Gustwave::Dropdown whose inline trigger looks like
  # an inactive link. Its keywords are the Dropdown's, and the block receives
  # the dropdown, to set its menu:
  #
  #   render Gustwave::Navbar.new do |navbar|
  #     navbar.with_brand(href: "/") { "Acme" }
  #     navbar.with_item_dropdown("Account") do |dropdown|
  #       dropdown.with_menu_list { |menu| menu.with_item_link("Settings", href: "/settings") }
  #     end
  #   end
  #
  # A full-width mega menu is a panel below the navbar's row, inside the
  # +nav+, so it stays with a sticky navbar. A +mega_menu_toggle+ item opens
  # and closes it, the panel starts closed, and the first toggle labels it.
  # Toggles have the navbar's ids, from +mega_menu_toggle_id+. The panel's container lines
  # its block up with the navbar's row; the grid inside is the caller's:
  #
  #   render Gustwave::Navbar.new(mega_menu_container_options: { class: "grid sm:grid-cols-2" }) do |navbar|
  #     navbar.with_item_link("Home", href: "/")
  #     navbar.with_item_mega_menu_toggle("Company")
  #     navbar.with_mega_menu do
  #       safe_join([tag.ul { ... }, tag.ul { ... }]) # links in columns
  #     end
  #   end
  #
  # A mega menu that floats below its trigger instead is a +dropdown+ item
  # with a +generic+ menu. Put the menu's grid on an element inside it: a
  # display class on the menu itself would replace its +hidden+ class, so it
  # would show on load.
  #
  # With <tt>collapse: :always</tt> the menu stays collapsed behind the toggle
  # on every screen. Links, dropdown triggers and mega menu toggles follow it;
  # the classes of +generic+ items are the caller's.
  #
  # @status alpha
  class Navbar < Gustwave::Component
    part :root, "bg-white border-gray-200 dark:bg-gray-900"

    part :container, "max-w-screen-xl flex flex-wrap items-center justify-between mx-auto p-4"
    part :brand, "flex items-center space-x-3 rtl:space-x-reverse"
    part :actions, "flex space-x-3 rtl:space-x-reverse"
    part :menu, "items-center justify-between hidden w-full"
    part :list, "flex flex-col font-medium p-4 mt-4 border border-gray-100 rounded-lg bg-gray-50 dark:bg-gray-800 dark:border-gray-700"
    part :toggle, "size-10 p-0 rounded-lg text-gray-500 hover:bg-gray-100 hover:text-gray-500 focus:ring-gray-200 dark:text-gray-400 dark:hover:bg-gray-700 dark:hover:text-gray-400 dark:focus:ring-gray-600"
    # The buttons among the items, a dropdown's trigger and a mega menu toggle,
    # have the colors of an inactive Gustwave::Navbars::Link.
    part :item_button, "flex items-center justify-between w-full py-2 px-3 rounded-sm text-gray-900 hover:bg-gray-100 dark:text-white dark:hover:bg-gray-700 dark:hover:text-white"
    # The gap spaces the chevron.
    part :mega_menu_toggle, "gap-2.5"
    part :mega_menu_chevron, "h-2.5 w-2.5"
    part :mega_menu, "mt-1 bg-white border-gray-200 shadow-xs border-y dark:bg-gray-800 dark:border-gray-600 hidden"
    part :mega_menu_container, "max-w-screen-xl px-4 py-5 mx-auto md:px-6"

    # With +:md+ the menu collapses behind the toggle below the md breakpoint
    # and is a row from there up. With +:always+ it's collapsed on every
    # screen.
    variant :collapse, default: :md, allow_none: false, values: {
      md: {
        actions: "md:order-2 md:space-x-0",
        menu: "md:flex md:w-auto md:order-1",
        list: "md:p-0 md:flex-row md:gap-8 md:mt-0 md:border-0 md:bg-white md:dark:bg-gray-900",
        toggle: "md:hidden",
        item_button: "md:w-auto md:p-0 md:hover:bg-transparent md:hover:text-blue-700 md:dark:hover:bg-transparent md:dark:hover:text-blue-500"
      },
      always: {
        item_button: "dark:text-gray-400"
      }
    }

    toggle :sticky, "fixed w-full z-20 top-0 start-0 border-b border-gray-200 dark:border-gray-600"

    toggle :solid, per: :collapse, values: {
      md: {
        root: "bg-gray-50 dark:bg-gray-800 dark:border-gray-700",
        list: "p-0 border-0 md:bg-transparent md:dark:bg-transparent"
      },
      always: {
        root: "bg-gray-50 dark:bg-gray-800 dark:border-gray-700",
        list: "p-0 border-0"
      }
    }

    renders_one_extensible :brand, ->(href: nil, **options, &block) do
      brand = capture(&block)
      attributes = attributes_for(:brand, options)
      href ? render(Gustwave::Link.new(brand, href:, color: :none, underline: :none, **attributes)) : tag.div(brand, **attributes)
    end

    renders_one_extensible :actions, ->(&block) { capture(&block) }

    # Content in the collapsing menu above its items, outside the items' box.
    renders_one_extensible :menu_header, ->(&block) { capture(&block) }

    # A full-width panel below the navbar's row, which +mega_menu_toggle+
    # items open and close. Its id is always +mega_menu_id+, and the first
    # toggle labels it.
    renders_one_extensible :mega_menu, ->(**options, &block) do
      attributes = attributes_for(:mega_menu, options).merge(id: mega_menu_id)
      attributes[:aria] = (attributes[:aria] || {}).merge(labelledby: mega_menu_toggle_id)
      tag.div(**attributes) do
        tag.div(**mega_menu_container_config) { capture(&block) if block }
      end
    end

    renders_many_extensible :items, types: {
      link: ->(text = nil, href:, active: false, **options, &block) do
        link = Gustwave::Navbars::Link.new(text, href:, active:, **options)
        link.apply_slot_context(collapse: option_value(:collapse))
        link.with_content(capture(&block)) if block
        tag.li { render(link) }
      end,
      dropdown: ->(text = nil, **options, &block) do
        dropdown = Gustwave::Dropdown.new(text, inline: true, **attributes_for(:item_button, options))
        tag.li { render(dropdown, &block) }
      end,
      mega_menu_toggle: ->(text = nil, **options, &block) do
        wiring = { data: { collapse_toggle: mega_menu_id }, aria: { controls: mega_menu_id, expanded: false } }
        attributes = attributes_for(:item_button, configure_html_attributes(options, **wiring))
        attributes = attributes_for(:mega_menu_toggle, attributes).merge(id: next_mega_menu_toggle_id)
        button = Gustwave::Buttons::Inline.new(text, color: :none, size: :none, **attributes)
        button.with_trailing_visual_icon(:chevron_down_compact, class: classes(:mega_menu_chevron))
        button.with_content(capture(&block)) if block
        tag.li { render(button) }
      end,
      generic: ->(**options, &block) do
        tag.li(**configure_html_attributes(options)) { capture(&block) if block }
      end
    }

    attr_reader :menu_id, :mega_menu_id

    # @return [String] the id of the first mega menu toggle, which labels the mega menu. Later toggles add a number.
    def mega_menu_toggle_id = "#{mega_menu_id}-toggle"

    # @param menu_id [String, nil] the id of the menu, which the toggle controls. Generated if +nil+.
    # @param mega_menu_id [String, nil] the id of the mega menu, which +mega_menu_toggle+ items control. Generated if +nil+.
    # @param collapse [Symbol] where the menu collapses behind the toggle: +:md+ below the md breakpoint, +:always+ on every screen. Defaults to +:md+.
    # @param sticky [Boolean] whether the navbar sticks to the top of the viewport. It then overlays the page, so the page content needs its own top offset. Defaults to +false+.
    # @param solid [Boolean] whether the navbar has a solid grey background. Defaults to +false+.
    # @param container_options [Hash] additional HTML attributes passed to the container element, which holds the brand, actions and menu.
    # @param menu_options [Hash] additional HTML attributes passed to the menu element, which holds the menu header and the list of items. Its +id+ is always +menu_id+.
    # @param list_options [Hash] additional HTML attributes passed to the list element, which holds the items, e.g. +class+ to drop its box.
    # @param mega_menu_container_options [Hash] additional HTML attributes passed to the mega menu's container, which holds its block, e.g. grid classes.
    # @param options [Hash] additional HTML attributes passed to the +nav+ element.
    def initialize(menu_id: nil, mega_menu_id: nil, collapse: DEFAULT, sticky: false, solid: false,
                   container_options: {}, menu_options: {}, list_options: {}, mega_menu_container_options: {}, **options)
      @menu_id = menu_id || generate_random_id(prefix: "navbar")
      @mega_menu_id = mega_menu_id || generate_random_id(prefix: "navbar-mega-menu")
      select_options(collapse:, sticky:, solid:)
      @config = attributes_for(options)
      @container_config = attributes_for(:container, container_options)
      @menu_config = attributes_for(:menu, menu_options).merge(id: @menu_id)
      @list_config = attributes_for(:list, list_options)
      @mega_menu_container_config = attributes_for(:mega_menu_container, mega_menu_container_options)
    end

    def before_render
      # With only the toggle inside, the empty container would keep the menu
      # from the end of the row on wide screens, where the toggle is hidden.
      @actions_config = attributes_for(:actions, actions? || always_collapsed? ? {} : { class: "md:hidden" })
      @toggle = Gustwave::Buttons::Inline.new(sr_only(t(".open_main_menu")), color: :dark, **attributes_for(:toggle, {
        data: { collapse_toggle: menu_id },
        aria: { controls: menu_id, expanded: false }
      }))
      @toggle.with_leading_visual_icon(:bars, stroke_width: 2, class: "h-7 w-7")
    end

    private

    # Whether the navbar has a collapsing menu, and with it the toggle.
    def menu? = items? || menu_header?

    def always_collapsed? = option_value(:collapse) == :always

    # The id of each mega menu toggle, in the order they're set: the first
    # labels the mega menu, so it has no number.
    def next_mega_menu_toggle_id
      @mega_menu_toggle_count = (@mega_menu_toggle_count || 0) + 1
      @mega_menu_toggle_count == 1 ? mega_menu_toggle_id : "#{mega_menu_toggle_id}-#{@mega_menu_toggle_count}"
    end

    attr_reader :config, :container_config, :actions_config, :menu_config, :list_config,
                :mega_menu_container_config, :toggle
  end
end
