module Gustwave
  module Form
    class InlineDatepickerPreview < ViewComponent::Preview
      # A sample record for the form scenario, so it doesn't depend on a host app's models.
      class SampleEvent
        include ActiveModel::Model
        include ActiveModel::Attributes

        attribute :starts_on, :date
        attribute :ends_on, :date

        validates :ends_on, presence: true
      end

      # A calendar that is always visible, with February 25, 2026 picked. Picking a day writes the date into the hidden
      # input as yyyy-mm-dd, and the calendar is centered on the page, as in Flowbite's example.
      def default
        render_with_template
      end

      # Calendars in a form with Gustwave::FormBuilder, bound to date attributes. The first has the record's date
      # selected. The second has an error, so the field shows the error message.
      def field
        event = SampleEvent.new(starts_on: Date.new(2026, 12, 24))
        event.validate
        render_with_template(locals: { event: })
      end

      # A calendar rendered in German. It shows German day and month names, starts its weeks on Monday and labels its
      # buttons "Heute" and "Löschen". The names come from the app's date translations, e.g. rails-i18n. The picked
      # date is written as yyyy-mm-dd, since the hidden input is bound to nothing here.
      def german
        render_with_template
      end

      # The calendar shows "Today" and "Clear" buttons. "Today" picks today's date, instead of only showing it.
      def action_buttons
        render_with_template
      end

      # Only dates from today until three months from now can be picked. The limits are dates relative to today.
      def min_max_dates
        render_with_template
      end

      # The calendar shows a title above the days.
      def title
        render_with_template
      end

      # A calendar with the "Buttons" and "Autoselect today" options, for trying out how they combine. "Autoselect today"
      # only works with "Buttons", so the playground drops it without them.
      # @param buttons toggle
      # @param autoselect_today toggle
      # @param title text
      def playground(buttons: false, autoselect_today: false, title: "")
        buttons = ActiveModel::Type::Boolean.new.cast(buttons)
        inline_datepicker = Gustwave::Form::InlineDatepicker.new(
          id: "playground-inline-datepicker",
          buttons:,
          autoselect_today: buttons && ActiveModel::Type::Boolean.new.cast(autoselect_today),
          title:,
          calendar_options: { aria: { label: "Date" } }
        )
        render_with_template(locals: { inline_datepicker: })
      end

      # An event with its date and place, a calendar to pick the day, and the times of that day to pick from. The
      # "Pick a time" button opens the list of times, and one time is picked at a time, as with radio buttons.
      def time_slots
        render_with_template
      end
    end
  end
end
