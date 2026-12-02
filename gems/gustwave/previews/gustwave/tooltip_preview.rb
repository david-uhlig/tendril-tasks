module Gustwave
  class TooltipPreview < ViewComponent::Preview
    # Spread +trigger_options+ into the triggering element.
    # @param placement select { choices: [auto, auto-start, auto-end, top, top-start, top-end, bottom, bottom-start, bottom-end, right, right-start, right-end, left, left-start, left-end] }
    # @param trigger_event select { choices: [hover, click] }
    # @param color select { choices: [dark, light] }
    # @param arrow toggle
    def default(placement: :top, trigger_event: :hover, color: :dark, arrow: true)
      render_with_template(locals: { placement:, trigger_event:, color:, arrow: })
    end

    # A light and a dark tooltip.
    def styles; end

    # Each placement on its own trigger.
    def placement; end

    # Opens on hover or on click.
    def triggering; end

    # Fades in, through the transition every tooltip has. Pass a duration class
    # to the tooltip to change how long the fade takes.
    def animation; end

    # Leaves out the arrow.
    def no_arrow; end

    # The tooltip doesn't have to follow its trigger. The arrow of a light
    # tooltip is bordered nonetheless.
    # @param placement select { choices: [auto, auto-start, auto-end, top, top-start, top-end, bottom, bottom-start, bottom-end, right, right-start, right-end, left, left-start, left-end] }
    def detached(placement: :top)
      render_with_template(locals: { placement: })
    end
  end
end
