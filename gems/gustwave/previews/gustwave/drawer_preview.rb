module Gustwave
  class DrawerPreview < ViewComponent::Preview
    # Spread +trigger_options+ into the triggering element.
    # @param placement select { choices: [left, right, top, bottom] }
    # @param backdrop toggle
    # @param body_scrolling toggle
    def default(placement: :left, backdrop: true, body_scrolling: false)
      render_with_template(locals: { placement:, backdrop:, body_scrolling: })
    end

    # A bottom drawer that peeks out by its edge offset; its handle toggles it.
    def swipeable_edge
      render_with_template
    end

    # Toggle, show and hide buttons on one drawer.
    def multiple_triggers
      render_with_template
    end

    # The header's close button customized with +with_close_button+.
    def custom_close_button
      render_with_template
    end

    # A contact form with an email, a subject and a message, and the contact details below.
    def contact_form
      render_with_template
    end

    # A weekly time schedule: a business hours toggle, a timezone select with a tooltip, and a start and an end
    # time input with a clock at its end for each working day, with a button to delete the day's interval.
    # @display min_height 880px
    def timepicker
      render_with_template
    end

    # A new event form: a title and a description, a date that opens a calendar with "Today" and "Clear" buttons and
    # closes once a day is picked, a guest search with an "Add" button inside it, the guests' avatars, and a create
    # button.
    # @display min_height 840px
    def event_form
      render_with_template
    end
  end
end
