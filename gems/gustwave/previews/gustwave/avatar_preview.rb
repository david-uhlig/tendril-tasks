module Gustwave
  class AvatarPreview < ViewComponent::Preview
    def default
      render_with_template
    end

    # @param size select { choices: [xs, sm, md, lg, xl, 2xl, 3xl, 4xl] }
    def with_border(size: :md)
      render Gustwave::Avatar.new(src: "gustwave/previews/profiles/ada-lovelace.webp", size: size, border: true, class: "p-1")
    end

    def sizes
      render_with_template(locals: { sizes: Gustwave::Avatar.option_values(:size).excluding(:none, :original) })
    end

    def square
      render Gustwave::Avatar.new(src: "gustwave/previews/profiles/neil-sims.webp", shape: :square, size: :lg)
    end

    # Placeholder and initials, for users without a picture
    def placeholder_and_text
      render_with_template
    end

    def group
      render_with_template
    end

    def placeholder
      render Gustwave::AvatarPlaceholder.new
    end

    def initials
      render Gustwave::AvatarText.new("JL")
    end

    def stacked
      render_with_template
    end

    def with_text
      render_with_template
    end

    def square_sizes
      render_with_template
    end

    def with_tooltip
      render_with_template
    end

    def with_indicator
      render_with_template
    end

    def with_dropdown
      render_with_template
    end
  end
end
