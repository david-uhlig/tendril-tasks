module Gustwave
  module Form
    class DatepickerPreview < ViewComponent::Preview
      # A sample record for the form scenario, so it doesn't depend on a host app's models.
      class SampleEvent
        include ActiveModel::Model
        include ActiveModel::Attributes

        attribute :starts_on, :date
        attribute :ends_on, :date

        validates :ends_on, presence: true
      end

      # A date input with a calendar icon at its start. Focusing the input opens a calendar, and picking a day writes
      # the date into the input as yyyy-mm-dd, the format Rails reads as a date.
      def default
        render_with_template
      end

      # Datepickers in a form with Gustwave::FormBuilder, bound to date attributes. The first shows the record's date
      # in the day-first format dd.mm.yyyy, which Rails reads back as the same date. The second has an error, so the
      # field shows the error look and message.
      def field
        event = SampleEvent.new(starts_on: Date.new(2026, 12, 24))
        event.validate
        render_with_template(locals: { event: })
      end

      # A datepicker rendered in German. The calendar shows German day and month names, starts its weeks on Monday and
      # labels its buttons "Heute" and "Löschen". The names come from the app's date translations, e.g. rails-i18n.
      # Picked dates are written as dd.mm.yyyy, the format the locale's date.formats.default gives.
      def german
        render_with_template
      end

      # The calendar closes as soon as a day is picked.
      def autohide
        render_with_template
      end

      # The calendar shows "Today" and "Clear" buttons. "Today" picks today's date, instead of only showing it.
      def action_buttons
        render_with_template
      end

      # Picked dates are written as mm-dd-yyyy. That works for an input without a form attribute. A datepicker bound
      # to a Rails date attribute refuses this format, because Rails reads the parts day first.
      def date_format
        render_with_template
      end

      # Only dates from today until three months from now can be picked. The limits are dates relative to today.
      def min_max_dates
        render_with_template
      end

      # The calendar opens below the input and aligns to its right edge, instead of its left edge.
      def orientation
        render_with_template
      end

      # The calendar shows a title above the days.
      def title
        render_with_template
      end

      # A card payment form: the card number, then the expiry date and the security code in one row, and a pay
      # button. The expiry date is a datepicker that writes the month and year as mm/yy.
      def card_expiration
        render_with_template
      end

      # A due date field with the datepicker's options, for trying out how they combine. The format defaults to
      # yyyy-mm-dd, the one to use for a Rails date attribute. "Autoselect today" only works with "Buttons", so the
      # playground drops it without them.
      # @param autohide toggle
      # @param buttons toggle
      # @param autoselect_today toggle
      # @param format text
      # @param orientation select { choices: [auto, top, right, bottom, left, top_left, top_right, bottom_left, bottom_right] }
      # @param title text
      def playground(autohide: false, buttons: false, autoselect_today: false, format: "yyyy-mm-dd", orientation: :bottom, title: "")
        buttons = ActiveModel::Type::Boolean.new.cast(buttons)
        datepicker = Gustwave::Form::Datepicker.new(
          id: "playground-datepicker",
          placeholder: "Select date",
          autohide: ActiveModel::Type::Boolean.new.cast(autohide),
          buttons:,
          autoselect_today: buttons && ActiveModel::Type::Boolean.new.cast(autoselect_today),
          format:,
          orientation: orientation.to_sym,
          title:
        )
        render_with_template(locals: { datepicker: })
      end
    end
  end
end
