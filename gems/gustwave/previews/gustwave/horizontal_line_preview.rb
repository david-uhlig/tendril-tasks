module Gustwave
  class HorizontalLinePreview < ViewComponent::Preview
    # Every shape, one below the other.
    def shapes
      render_with_template(locals: { shapes: Gustwave::HorizontalLine.option_values(:shape).excluding(:none) })
    end

    # A rule between two paragraphs.
    def default
      render_with_template
    end

    # A trimmed rule between two paragraphs.
    def trimmed
      render_with_template
    end

    # A rule with an icon in the middle.
    def icon
      render_with_template
    end

    # A rule with text in the middle.
    def with_text
      render_with_template
    end

    # A line with text in a column that isn't centered on the page.
    def with_text_beside_sidebar
      render_with_template
    end

    # A squared rule above a quote.
    def squared
      render_with_template
    end

    # Semibold text in the middle of the line, styled with +content_options+.
    def with_styled_text
      render Gustwave::HorizontalLine.new("Section", class: "my-8", content_options: { class: "font-semibold" })
    end

    # Try the options together.
    #
    # @param shape select { choices: [default, trimmed, squared, none] }
    # @param text text
    def playground(shape: :default, text: "or")
      render_with_template(locals: { shape: shape.to_sym, text: })
    end
  end
end
