module Gustwave
  class NavbarPreview < ViewComponent::Preview
    def default
      render_with_template
    end

    # A call to action in the actions row, next to the hamburger toggle.
    def with_actions
      render_with_template
    end

    # The navbar is fixed to the top of the viewport and overlays the page, so
    # the page content needs its own top offset.
    def sticky
      render_with_template
    end

    def solid
      render_with_template
    end

    # A dropdown is not a link, so it goes in a generic item. The dropdown's
    # trigger is inline text with the classes of an inactive link, so it lines
    # up with the links next to it, also as a row in the collapsed menu.
    def with_dropdown
      render_with_template
    end

    # Smaller text than +with_dropdown+.
    def with_compact_dropdown
      render_with_template
    end

    # A dropdown with a submenu inside its menu.
    def with_multi_level_dropdown
      render_with_template
    end

    # A mega menu: a dropdown whose menu holds columns of links in a grid. The
    # list has no box, so each row in the collapsed menu has a bottom border.
    # The open menu floats and adds no height, so the frame keeps Flowbite's
    # height for it.
    #
    # @display min_height 300px
    def with_mega_menu_dropdown
      render_with_template
    end

    # A mega menu with an icon before each link. The frame keeps room for the
    # open menu, as in +with_mega_menu_dropdown+.
    #
    # @display min_height 300px
    def with_mega_menu_dropdown_icons
      render_with_template
    end

    # A second row of links below the navbar.
    def with_submenu
      render_with_template
    end

    # A language switcher with flags in the actions row.
    def with_language_dropdown
      render_with_template
    end

    # A user avatar that opens a user menu in the actions row.
    def with_user_menu
      render_with_template
    end

    # A search field beside the actions on desktop. On mobile, a search button
    # in the actions opens the menu, where the field sits in the menu header above
    # the links.
    def with_search
      render_with_template
    end

    # The menu stays collapsed behind the hamburger toggle on every screen.
    def hamburger
      render_with_template
    end

    # A button among the links opens a full-width panel below the navbar,
    # with links in two columns. The panel starts closed.
    def with_mega_menu
      render_with_template
    end

    # A full-width panel with links in three columns. The menu's links are
    # rows with dividers on small screens, styled by the caller.
    def with_full_width_mega_menu
      render_with_template
    end

    # A full-width panel with two columns of links and a call to action.
    def with_mega_menu_cta
      render_with_template
    end

    # A full-width panel with two columns of links and a call to action on a
    # background image.
    def with_mega_menu_image
      render_with_template
    end
  end
end
