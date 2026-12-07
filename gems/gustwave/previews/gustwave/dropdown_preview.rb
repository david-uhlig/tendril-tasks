module Gustwave
  # @display min_height 300px
  class DropdownPreview < ViewComponent::Preview
    def default
      render Gustwave::Dropdown.new("Options") do |dropdown|
        dropdown.with_menu_list do |menu|
          menu.with_item_link "Dashboard", href: "#"
          menu.with_item_link "Settings", href: "#"
          menu.with_item_link "Earnings", href: "#"
          menu.with_item_link "Sign out", href: "#"
        end
      end
    end

    def with_icons_and_divider
      render Gustwave::Dropdown.new("Options") do |dropdown|
        dropdown.with_menu_list do |menu|
          menu.with_item_link "Dashboard", href: "#"
          menu.with_item_link "Settings", href: "#", icon: :cog
          menu.with_item_divider
          menu.with_item_link "Sign out", href: "#", icon: :arrow_left_to_bracket
        end
      end
    end

    # @display min_height 380px
    def with_header_and_footer
      render_with_template
    end

    # @display min_height 350px
    def with_submenu
      render_with_template
    end

    def opens_on_hover
      render Gustwave::Dropdown.new("Hover me", trigger_event: :hover) do |dropdown|
        dropdown.with_menu_list do |menu|
          menu.with_item_link "Dashboard", href: "#"
          menu.with_item_link "Settings", href: "#"
          menu.with_item_link "Earnings", href: "#"
          menu.with_item_link "Sign out", href: "#"
        end
      end
    end

    # The trailing chevron points in the direction of the menu.
    def placements
      render_with_template(locals: { placements: %i[bottom top right left] })
    end

    def inline
      render_with_template
    end

    def custom_trigger
      render_with_template
    end

    def generic_menu
      render_with_template
    end

    # Opens 500 milliseconds after the pointer rests on the trigger.
    def delay
      render Gustwave::Dropdown.new("Hover me", trigger_event: :hover, delay: 500) do |dropdown|
        dropdown.with_menu_list do |menu|
          menu.with_item_link "Dashboard", href: "#"
          menu.with_item_link "Settings", href: "#"
          menu.with_item_link "Earnings", href: "#"
          menu.with_item_link "Sign out", href: "#"
        end
      end
    end

    # A link below the list, in the menu's footer, separated by the menu's divider.
    # @display min_height 320px
    def with_divider
      render_with_template
    end

    # Checkboxes beside their labels, without a background on hover: +background_hover: false+. The list is
    # padded and spaced with classes.
    # @display min_height 290px
    def checkboxes
      render_with_template
    end

    # Checkboxes whose rows get the menu's background on hover. The label fills the row, so a click anywhere
    # beside the checkbox toggles it.
    def checkboxes_background_hover
      render_with_template
    end

    # A helper text under each checkbox's label. The checkbox's +aria-describedby+ names it.
    # @display min_height 380px
    def checkboxes_helper_text
      render_with_template
    end

    # Radio buttons of one group, without a background on hover.
    # @display min_height 250px
    def radios
      render_with_template
    end

    # Radio buttons whose rows get the menu's background on hover.
    # @display min_height 280px
    def radios_background_hover
      render_with_template
    end

    # A helper text under each radio button's label.
    # @display min_height 380px
    def radios_helper_text
      render_with_template
    end

    # Small toggles with their labels. The text is a label of its own beside the switch, so the gap between them
    # doesn't toggle.
    # @display min_height 280px
    def toggles
      render_with_template
    end

    # A search input in the menu's header above a scrolling list of checkboxes, and a link in the footer. The
    # input doesn't filter the list.
    # @display min_height 440px
    def search
      render_with_template
    end

    # A scrolling list of links with avatars, and a link in the footer.
    # @display min_height 380px
    def scrolling
      render_with_template(locals: { people: PEOPLE })
    end

    # Icon-only triggers: the default trigger without its colors, size and chevron, with an icon as its content.
    # @display min_height 320px
    def menu_icon
      render_with_template
    end

    # A bell with an indicator as the trigger, and notifications with avatars as generic items.
    # @display min_height 660px
    def notification_bell
      render_with_template(locals: { notifications: NOTIFICATIONS })
    end

    # An avatar as the trigger, and the user's name and email in the header.
    # @display min_height 370px
    def user_avatar
      render_with_template
    end

    # An avatar with the user's name and a chevron as the trigger.
    # @display min_height 370px
    def user_avatar_with_name
      render_with_template
    end

    # The default trigger's button sizes, set with +size:+.
    # @display min_height 380px
    def sizes
      render_with_template
    end

    # Placements that combine a side with an alignment along it.
    # @display min_height 240px
    def double_placements
      render_with_template(template: "gustwave/dropdown_preview/placements", locals: { placements: %i[left-end right-end] })
    end

    # The menu 35 pixels away from the trigger.
    # @display min_height 320px
    def offset_distance
      render Gustwave::Dropdown.new("Dropdown", offset_distance: 35, offset_skidding: 0) do |dropdown|
        dropdown.with_menu_list do |menu|
          menu.with_item_link "Dashboard", href: "#"
          menu.with_item_link "Settings", href: "#"
          menu.with_item_link "Earnings", href: "#"
          menu.with_item_link "Sign out", href: "#"
        end
      end
    end

    # The menu moved 100 pixels along the trigger's side.
    # @display min_height 320px
    def offset_skidding
      render Gustwave::Dropdown.new("Dropdown", placement: :right, offset_distance: 10, offset_skidding: 100) do |dropdown|
        dropdown.with_menu_list do |menu|
          menu.with_item_link "Dashboard", href: "#"
          menu.with_item_link "Settings", href: "#"
          menu.with_item_link "Earnings", href: "#"
          menu.with_item_link "Sign out", href: "#"
        end
      end
    end

    # The checkbox, radio and toggle items with their options.
    # @param control select { choices: [checkbox, radio, toggle] }
    # @param background_hover toggle
    # @param helper_text text
    # @param validation select { choices: [none, success, error] }
    def menu_item_playground(control: :checkbox, background_hover: true, helper_text: "", validation: :none)
      render_with_template(locals: {
        control: control.to_sym,
        background_hover: ActiveModel::Type::Boolean.new.cast(background_hover),
        helper_text:,
        validation: validation.to_sym
      })
    end

    # A generic menu with a start and an end time input, each with a clock at its end, and a button to save the
    # times. The button doesn't close the menu: that takes a script of the page's own.
    # @display min_height 260px
    def time_range
      render_with_template
    end

    PEOPLE = [
      [ "Ada Lovelace", "ada-lovelace" ], [ "Alex Morgan", "alex-morgan" ], [ "Ben Okafor", "ben-okafor" ],
      [ "Bonnie Green", "bonnie-green" ], [ "Daniel Weber", "daniel-weber" ], [ "Elif Yilmaz", "elif-yilmaz" ],
      [ "Grace Hopper", "grace-hopper" ], [ "Neil Sims", "neil-sims" ]
    ].freeze

    NOTIFICATIONS = [
      { name: "Grace Hopper", photo: "grace-hopper", icon: :envelope, badge: "bg-blue-600",
        text: "commented on Ship the release notes: \"Looks good, merging after lunch.\"", time: "a few moments ago" },
      { name: "Ben Okafor", photo: "ben-okafor", icon: :user_add, badge: "bg-gray-900",
        text: "and 5 others joined Gustwave.", time: "10 minutes ago" },
      { name: "Elif Yilmaz", photo: "elif-yilmaz", icon: :heart, badge: "bg-red-600",
        text: "and 14 others liked your update.", time: "44 minutes ago" },
      { name: "Daniel Weber", photo: "daniel-weber", icon: :messages, badge: "bg-green-400",
        text: "mentioned you in Plan the sprint.", time: "1 hour ago" },
      { name: "Alex Morgan", photo: "alex-morgan", icon: :video_camera, badge: "bg-purple-500",
        text: "shared a recording of the design review.", time: "3 hours ago" }
    ].freeze
  end
end
