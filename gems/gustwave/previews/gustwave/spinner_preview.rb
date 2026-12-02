module Gustwave
  class SpinnerPreview < ViewComponent::Preview
    def default
      render Gustwave::Spinner.new
    end

    def colors
      render_with_template(locals: { colors: Gustwave::Spinner.option_values(:color).excluding(:base, :none) })
    end

    def sizes
      render_with_template(locals: { sizes: %i[xs md 2xl 4xl] })
    end

    # The spinner is inline, so a +text-start+, +text-center+ or +text-end+
    # class aligns it.
    def alignment
      render_with_template
    end

    # The spinner centered on a +relative+ card while its content loads.
    def card
      render_with_template
    end

    # A spinner marks the step in progress in a list of steps.
    def progress
      render_with_template
    end
  end
end
