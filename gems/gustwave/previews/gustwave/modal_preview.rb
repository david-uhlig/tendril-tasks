module Gustwave
  # A modal is fixed to the viewport and adds no height to the page, so each
  # frame gets the height Flowbite's docs give the example.
  #
  # @display min_height 600px
  class ModalPreview < ViewComponent::Preview
    # @param size select { choices: [sm, md, lg, xl] }
    # @param placement select { choices: [top-left, top-center, top-right, center-left, center, center-right, bottom-left, bottom-center, bottom-right] }
    # @param backdrop select { choices: [dynamic, static] }
    def default(size: :md, placement: :center, backdrop: :dynamic)
      render_with_template(locals: { size:, placement:, backdrop: })
    end

    def static_backdrop
      render_with_template
    end

    def not_dismissible
      render_with_template
    end

    # The header's close button customized with +with_close_button+.
    def custom_close_button
      render_with_template
    end

    # @display min_height 500px
    def popup
      render_with_template
    end

    def with_form
      render_with_template
    end

    # A product form with a grid of fields, a select, a textarea and a submit button with an icon.
    def crud
      render_with_template
    end

    # Radio buttons drawn as cards, each one's label a sibling of its hidden radio.
    def radio_cards
      render_with_template
    end

    def with_timeline
      render_with_template
    end

    # A storage warning with a progress bar and a close button in the corner instead of a header.
    def with_progress
      render_with_template
    end

    # @display min_height 700px
    def crypto_wallet
      render_with_template
    end

    # @display min_height 900px
    def sizes
      render_with_template
    end

    # @display min_height 800px
    def placement
      render_with_template
    end

    # A modal to schedule an appointment: a calendar to pick the day, a grid of times to pick from, and Save and
    # Discard buttons.
    # @display min_height 880px
    def timepicker
      render_with_template
    end
  end
end
