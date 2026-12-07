module Gustwave
  class AccordionPreview < ViewComponent::Preview
    # Items in a box. Opening an item closes the others.
    def default
      render_with_template
    end

    # With +always_open+ the items stay open until you close them yourself.
    # Each title starts with an icon.
    def always_open
      render_with_template
    end

    # +active_class+ on the accordion swaps the gray of the open item for blue.
    # The hover and focus colors are classes of each item.
    def color
      render_with_template
    end

    # The +divided+ style has plain lines between the items instead of a box.
    def divided
      render_with_template
    end

    # An item without an arrow, one with an icon that doesn't rotate, and one
    # with a rotating arrow.
    def arrow_style
      render_with_template
    end

    # An accordion inside the panel of another one. The nested accordion's
    # items are headings one level below the outer ones.
    def nesting
      render_with_template
    end

    # @param always_open toggle
    # @param style select { choices: [default, divided] }
    # @param heading_tag select { choices: [h1, h2, h3, h4, h5, h6] }
    def playground(always_open: false, style: :default, heading_tag: :h2)
      render_with_template(locals: { always_open:, style: style.to_sym, heading_tag: heading_tag.to_sym })
    end
  end
end
