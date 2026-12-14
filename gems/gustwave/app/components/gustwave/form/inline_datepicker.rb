# frozen_string_literal: true

module Gustwave
  module Form
    # Use InlineDatepicker to show a calendar that is always visible, so the
    # user picks a date by clicking a day in it. Picking a day writes the date
    # as +yyyy-mm-dd+ into a hidden input that Rails binds to the attribute,
    # through the +gustwave--datepicker+ Stimulus controller. Like every
    # control, it renders on its own or bound to a form builder.
    #
    # The calendar always uses +yyyy-mm-dd+, so a String +value+, +min_date+
    # or +max_date+ must be in that format. Dates are formatted for you.
    #
    # The calendar's locale works as in Gustwave::Form::Datepicker.
    #
    # In Gustwave::Form::Field the calendar is labelled with +aria-labelledby+
    # on its +role="group"+ <div>, since a label can't point at a <div>. On
    # its own, name it with <tt>calendar_options: { aria: { label: "…" } }</tt>.
    #
    # *Known gaps:*
    #
    # * The days can't be picked with the keyboard: Flowbite's datepicker only
    #   handles keys on an input.
    # * Without JavaScript no calendar is drawn, and the hidden input keeps its
    #   value.
    # * The browser can't check +required+ on a hidden input.
    #
    # Examples:
    #
    # Binds the calendar to a date attribute:
    #
    #   <%= render Gustwave::Form::InlineDatepicker.new(:due_on, form: f, buttons: true) %>
    #
    # Renders a calendar without a form builder, with a value and a label on the group:
    #
    #   <%= render Gustwave::Form::InlineDatepicker.new(name: "due_on", id: "due_on", value: "2026-12-24", calendar_options: { aria: { label: "Due date" } }) %>
    #
    # @status alpha
    class InlineDatepicker < Gustwave::Component
      include Gustwave::Form::BoundControl
      include Gustwave::Form::CalendarSettings

      # The calendar's +<div>+. Flowbite puts no classes on it, but the caller's +class+ lands there.
      part :calendar

      # The validation state. Flowbite shows no validation look for the calendar, so the state only sets +aria-invalid+.
      option :validation, default: :none, values: %i[none success error]

      # @param attribute [Symbol, String, nil] the attribute of the form's object the calendar is for. Requires +form+.
      # @param form [ActionView::Helpers::FormBuilder, nil] a Rails form builder, or any subclass. Without it the hidden input takes +name+, +id+ and +value+ as HTML attributes.
      # @param validation [Symbol] the state of the calendar: +:none+, +:success+ or +:error+. Defaults to +:error+ while a bound attribute has errors, otherwise +:none+. +:error+ sets +aria-invalid+ on the calendar, not on the input.
      # @param buttons [Boolean] whether the calendar shows the "Today" and "Clear" buttons. Defaults to +false+.
      # @param autoselect_today [Boolean] whether the "Today" button picks today, instead of only showing it. Only valid with +buttons: true+. Defaults to +false+.
      # @param min_date [String, Date, Time, nil] the first date that can be picked. Dates are formatted as +yyyy-mm-dd+.
      # @param max_date [String, Date, Time, nil] the last date that can be picked. Dates are formatted as +yyyy-mm-dd+.
      # @param title [String, nil] a title shown above the calendar.
      # @param calendar_options [Hash] the HTML attributes of the calendar's +<div>+, e.g. +class+ or <tt>aria: { label: "…" }</tt>.
      # @param options [Hash] the HTML attributes of the hidden +<input>+, e.g. +name+, +id+ and +value+. A +value+ is a String in +yyyy-mm-dd+, or a Date, and wins over the bound attribute's date.
      # @raise [ArgumentError] for an +attribute+ without +form+, and for +autoselect_today+ without +buttons+ in strict mode.
      def initialize(attribute = nil, form: nil, validation: DEFAULT, buttons: false, autoselect_today: false,
                     min_date: nil, max_date: nil, title: nil, calendar_options: {}, **options)
        require_form_for_attribute(attribute, form)

        @attribute = attribute
        @form = form
        @options = options
        @calendar_options = calendar_options
        @validation_given = !validation.nil? && !validation.equal?(DEFAULT)
        @format = ISO_FORMAT
        calendar_settings(buttons:, autoselect_today:, min_date:, max_date:, title:)
        select_options(validation:)
      end

      # Takes the labelled-by ID of the field's label, which the calendar names
      # in +aria-labelledby+, and passes the rest of the context on to the
      # control, see Gustwave::Form::BoundControl.
      #
      # @param labelled_by [String, nil] the ID of the label, from a field that can't point its +for+ at the calendar.
      # @param context [Hash] the context a parent passes on, see Gustwave::Form::BoundControl#apply_slot_context.
      # @return [void]
      def apply_slot_context(labelled_by: nil, **context)
        @labelled_by = labelled_by.presence
        super(**context)
      end

      # A +<label for>+ can't point at the calendar's +<div>+, so a field
      # labels the calendar with +aria-labelledby+ instead.
      #
      # @return [Boolean] +false+.
      def labelable? = false

      # @return [void]
      def before_render
        resolve_calendar_dates
        @value = calendar_value
        input_id = html_id
        @calendar_id = input_id.present? ? "#{input_id}_calendar" : generate_random_id(prefix: "inline-datepicker")
        @input_options = input_options
        @root_attributes = root_attributes
      end

      # @return [ActiveSupport::SafeBuffer] the calendar with the hidden input in it.
      def call
        tag.div(**@root_attributes) { hidden_input }
      end

      private

      # The value the input and the calendar show: the caller's +value+ when
      # given, else the bound attribute's date, in +yyyy-mm-dd+.
      #
      # @return [String, nil]
      def calendar_value
        return format_date(@options[:value]) if @options.key?(:value)

        bound_date_value
      end

      # The attribute's date in +yyyy-mm-dd+, when the bound object has one.
      #
      # @return [String, nil]
      def bound_date_value
        return unless bound?

        object = bound_form.object
        return unless object.respond_to?(bound_attribute)

        value = object.public_send(bound_attribute)
        format_date(value) if value.respond_to?(:strftime)
      end

      # The hidden input's attributes: the caller's, its ID, its value, and
      # the target the controller fills it through.
      #
      # @return [Hash]
      def input_options
        options = Gustwave::HtmlAttributesHelper.merge_html(@options.to_h.symbolize_keys)
        options[:id] = explicit_id if explicit_id
        options[:value] = @value unless @value.nil?
        options[:data] = { "gustwave--datepicker-target": "field" }.merge(options[:data].to_h.symbolize_keys)
        options
      end

      # The calendar's attributes: its ID and role, the labelled-by and
      # described-by IDs with the caller's +aria+ and the invalid state, the
      # calendar settings, the date, the controller wiring and the locale.
      #
      # @return [Hash]
      def root_attributes
        options = attributes_for(:calendar, @calendar_options).except(:id, :role)
        options[:aria] = { labelledby: @labelled_by }.compact.merge(options[:aria].to_h.symbolize_keys)
        options = merge_aria(options)
        aria = options.delete(:aria).presence
        data = { date: @value }.compact.merge(options.delete(:data).to_h.symbolize_keys)
        attributes = { id: @calendar_id, role: "group", aria:, "inline-datepicker" => "" }
                     .merge(options, calendar_attributes)
                     .merge(data:)
        attributes = merge_data_tokens(attributes, controller: CONTROLLER, action: "changeDate->#{CONTROLLER}#write")
        locale = calendar_locale
        locale ? with_calendar_locale(attributes, locale) : attributes
      end

      # The hidden input the calendar writes the picked date into, bound to
      # the form's attribute, or a plain one.
      #
      # @return [ActiveSupport::SafeBuffer]
      def hidden_input
        if bound?
          render_bound_element(:hidden_field, bound_form, bound_attribute, @input_options)
        else
          tag.input(type: :hidden, **@input_options)
        end
      end
    end
  end
end
