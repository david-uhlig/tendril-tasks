module Gustwave
  class SkeletonPreview < ViewComponent::Preview
    # A few lines of text while the content loads.
    def default
      render_with_template
    end

    # An image beside a block of text, stacked on phones.
    def image
      render_with_template
    end

    # A video box while the video loads; the status wrapper sits around the box.
    def video
      render_with_template
    end

    # Paragraph lines of text while an article loads.
    def text
      render_with_template
    end

    # A card with an image, a title, a description and an author while its content loads.
    def card
      render_with_template
    end

    # A dashboard widget with a title and a bar chart while its data loads.
    def widget
      render_with_template
    end

    # A list of items, each with a title, a subtitle and a value, while the list loads.
    def list
      render_with_template
    end

    # A centered quote with an avatar and a name while the testimonial loads.
    def testimonial
      render_with_template
    end

    # Lines of the chosen size and shade in a skeleton, to try the line variants.
    # @param size select { choices: [sm, md] }
    # @param color select { choices: [light, dark] }
    def playground(size: :sm, color: :light)
      render_with_template(locals: { size: size.to_sym, color: color.to_sym })
    end
  end
end
