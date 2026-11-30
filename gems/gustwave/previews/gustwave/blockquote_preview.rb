module Gustwave
  class BlockquotePreview < ViewComponent::Preview
    # A quote from a customer, in the default style.
    def default
      render_with_template
    end

    # A quote in a gray box with a border, between two paragraphs.
    def solid
      render_with_template
    end

    # A quote with a quote icon above the text.
    def icon
      render_with_template
    end

    # A quote beside a paragraph in a two-column grid.
    def paragraph_context
      render_with_template
    end

    # A customer testimonial with a quote icon, a photo and a name.
    def testimonial
      render_with_template
    end

    # A customer review with a star rating, a photo and a name.
    def review
      render_with_template
    end

    # A quote aligned to the left.
    def align_left
      render_with_template
    end

    # A quote aligned to the center.
    def align_center
      render_with_template
    end

    # A quote aligned to the right.
    def align_right
      render_with_template
    end

    # A quote in the small size.
    def size_small
      render_with_template
    end

    # A quote in the medium size.
    def size_medium
      render_with_template
    end

    # A quote in the large size.
    def size_large
      render_with_template
    end

    # Try the options together.
    #
    # @param size select { choices: [sm, md, lg, none] }
    # @param align select { choices: [none, left, center, right] }
    # @param solid toggle
    def playground(size: :md, align: :none, solid: false)
      render_with_template(locals: { size: size.to_sym, align: align.to_sym, solid: })
    end
  end
end
