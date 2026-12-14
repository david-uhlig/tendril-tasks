# frozen_string_literal: true

module Gustwave
  module Form
    # What every field shares: the +label+, +helper_text+ and
    # +validation_message+ slots with their shorthand keywords, a bound
    # field's defaults, the validation state, and the wiring of the control,
    # which gets its binding, ID, validation state and +aria-describedby+
    # through +apply_slot_context+.
    #
    # There is one field class per label layout: Gustwave::Form::Field stacks
    # the label, the control and the texts, Gustwave::Form::InlineField puts
    # the label beside the control. A field class includes the concern,
    # declares the +label+ and +helper_text+ parts, the +validation+ variant
    # (it colors the label) and its polymorphic +control+ slot with
    # <tt>renderable: :control_context</tt>, and arranges the elements in
    # +call+ from +label_element+, +control_element+, +helper_text_element+
    # and +validation_message_element+. The message is a
    # Gustwave::Form::ValidationMessage, so it has no part of the field's own:
    # style it with the slot's HTML attributes.
    #
    # A field class without a +control+ slot, like Gustwave::Form::Fieldset,
    # wires nothing and arranges its own content.
    #
    # === Several fields for one attribute
    #
    # The checkboxes of a +multiple+ attribute and the radios of a group are
    # one field each, and the attribute's errors belong to all of them.
    # A control tells its field with +shares_attribute?+. Such a field keeps
    # the validation state, but doesn't render the attribute's error messages
    # by default: the group renders them once, with
    # Gustwave::Form::Fieldset or Gustwave::Form::ValidationMessage. A
    # +validation_message+ of the field's own is still rendered.
    #
    # === Controls a label can't point at
    #
    # A control whose element isn't labelable, like a calendar in a +<div>+
    # with a hidden input, defines +labelable?+ returning +false+. The field
    # then gives the label an ID instead of +for+, and passes that ID to the
    # control as +labelled_by:+, which the control puts into
    # +aria-labelledby+. Clicking such a label does nothing.
    module FieldWiring
      extend ActiveSupport::Concern

      # The text and HTML attributes a slot was set with, rendered once the
      # field knows the IDs.
      Content = Struct.new(:text, :options)

      included do
        # The label. Takes text or a block, and HTML attributes. Its +for+ is
        # set to the control's ID.
        #
        #   <% field.with_label("Task title") %>
        renders_one_extensible :label, ->(text = nil, **options, &block) {
          @label_content = Content.new(text || block&.call, options)
          nil
        }

        # The helper text below the control. Takes text or a block, e.g. with a
        # link, and HTML attributes. The control's +aria-describedby+ lists it.
        #
        #   <% field.with_helper_text { "Read our #{link_to("Privacy Policy", "#")}.".html_safe } %>
        renders_one_extensible :helper_text, ->(text = nil, **options, &block) {
          @helper_text_content = Content.new(text || block&.call, options)
          nil
        }

        # The validation message below the control, in the color of the
        # validation state. Takes text or a block, e.g. with a bold lead-in, and
        # HTML attributes. The control's +aria-describedby+ lists it.
        #
        #   <% field.with_validation_message("Can't be blank.") %>
        renders_one_extensible :validation_message, ->(text = nil, **options, &block) {
          @validation_message_content = Content.new(text || block&.call, options)
          nil
        }
      end

      # @param attribute [Symbol, String, nil] the attribute of the form's object the field is for. Requires +form+.
      # @param form [ActionView::Helpers::FormBuilder, nil] a Rails form builder, or any subclass. Passed to the control with the attribute.
      # @param label [String, Boolean, nil] the text of the label. Shorthand for the +label+ slot. By default a bound field renders the text of Rails' +label+ helper. +false+ or +nil+ renders no label.
      # @param helper_text [String, nil] shorthand for the +helper_text+ slot.
      # @param validation [Symbol] the validation state. Defaults to +:error+ while a bound attribute has errors, otherwise +:none+. Valid values are +:none+, +:success+ and +:error+.
      # @param validation_message [String, nil] shorthand for the +validation_message+ slot. By default a bound field renders the attribute's error messages, unless its control shares the attribute with other fields.
      # @param options [Hash] HTML attributes of the +<div>+.
      # @raise [ArgumentError] for an +attribute+ without +form+.
      # @return [void]
      def initialize(attribute = nil, form: nil, label: Gustwave::Options::DEFAULT, helper_text: nil, validation: Gustwave::Options::DEFAULT,
                     validation_message: nil, **options)
        if attribute && form.nil?
          raise ArgumentError, "#{self.class.name} needs `form:` for the attribute #{attribute.inspect}. " \
                               "Without a form builder, set the label and the control yourself."
        end

        @attribute = attribute
        @form = form
        @label = label
        @helper_text = helper_text
        @validation_message = validation_message
        @options = options
        @control_id = generate_random_id(prefix: "field")
        @validation_given = !validation.nil? && !validation.equal?(Gustwave::Options::DEFAULT)
        select_options(validation:)
      end

      def before_render
        select_options(validation: :error) if !@validation_given && error_messages.any?
        content # evaluates the block, so slots set in it are known below

        @label_content ||= keyword_label
        @helper_text_content ||= Content.new(@helper_text, {}) if @helper_text.present?
        @validation_message_content ||= keyword_validation_message

        wire_control
      end

      private

      def bound? = @form.present? && @attribute.present?

      def error_messages
        @error_messages ||= Gustwave::Form::BoundControl.error_messages(@form, @attribute)
      end

      # Passed to a renderable control when it's set. The helper text and
      # message may not be set yet, so +described_by+ follows in +wire_control+.
      def control_context
        { attribute: @attribute, form: @form, id: (@control_id unless bound?), validation: option_value(:validation) }
      end

      def keyword_label
        if @label.equal?(Gustwave::Options::DEFAULT)
          text = default_label_text if bound?
        else
          text = @label.presence if @label
        end
        Content.new(text, {}) if text.present?
      end

      # The text Rails' +label+ helper would render, from a translation or
      # the humanized attribute.
      def default_label_text
        text = label_translation
        control = wired_control
        return text unless control.respond_to?(:value) && !control.value.nil?

        # A control with a value, like a radio, is labeled by that value: the
        # translation for it, otherwise the humanized value. Rails only
        # humanizes through a model, and skips a +false+ value.
        value_text = label_translation(value: control.value)
        value_text == text ? control.value.to_s.humanize : value_text
      end

      def label_translation(**options)
        text = nil
        @form.label(@attribute, **options) { |builder| text = builder.translation; "" }
        text
      end

      def keyword_validation_message
        text = @validation_message.presence
        text ||= error_sentence unless shared_attribute?
        Content.new(text, {}) if text.present?
      end

      # Whether the control is one of several for the attribute, so the
      # attribute's errors are the group's to render.
      def shared_attribute?
        wired_control.respond_to?(:shares_attribute?) && wired_control.shares_attribute?
      end

      # The control slot, +nil+ while it isn't set or the field class has none.
      def wired_control = respond_to?(:control) ? control : nil

      def error_sentence
        Gustwave::Form::BoundControl.error_sentence(@form, @attribute)
      end

      # Whether a <label for> can point at the control. Every control can,
      # unless it says otherwise with +labelable?+, like
      # Gustwave::Form::InlineDatepicker, whose element is a <div>.
      def labelable_control?
        control = wired_control
        if control.respond_to?(:labelable?)
          control.labelable?
        else
          true
        end
      end

      # The ID the label's +for+ points at: the control's own ID, which a
      # control may only know once rendered, otherwise the field's.
      def label_target_id(control)
        if control
          (control.html_id.presence if control.respond_to?(:html_id)) || @control_id
        else
          (@control_id if bound?)
        end
      end

      # The ID of the label, which a control that isn't labelable names as
      # +labelled_by+. +nil+ while no label is rendered.
      def label_id
        return unless @label_content

        @label_content.options[:id] || text_id(:label)
      end

      # Ties the control to the field: binding, ID, validation state and the
      # IDs of the helper text and message that are rendered.
      def wire_control
        control = wired_control
        # The control's ID may depend on the binding, so it gets the context
        # first and the IDs of the texts, which may depend on its ID, after.
        control.apply_slot_context(slot: :control, **control_context) if control.respond_to?(:apply_slot_context)

        explicit = control.html_id.presence if control.respond_to?(:html_id)
        @control_id = explicit || (@form.field_id(@attribute) if bound?) || @control_id

        if control.respond_to?(:apply_slot_context)
          context = { described_by: }
          context[:labelled_by] = label_id unless labelable_control?
          control.apply_slot_context(slot: :control, **control_context, **context)
        end

        # Render the control before the label's +for+ is read: a control that
        # builds its own control while rendering, like an input group, knows
        # the ID the caller gave it only then.
        control_element if respond_to?(:control)
        @label_for = (label_target_id(control) if labelable_control?)
      end

      # The IDs of the helper text and the message that are rendered, for
      # +aria-describedby+.
      def described_by
        [ helper_text_id, validation_message_id ].compact.join(" ").presence
      end

      def helper_text_id
        return unless @helper_text_content

        @helper_text_content.options[:id] || text_id(:helper_text)
      end

      def validation_message_id
        return unless @validation_message_content

        @validation_message_content.options[:id] || text_id(:validation_message)
      end

      # The ID of the helper text or the message. A bound control whose ID
      # extends Rails' ID of the attribute, like a radio's, gives its texts
      # IDs of their own, so the fields of one attribute don't share them.
      def text_id(kind)
        return "#{@control_id}-#{kind.to_s.dasherize}" unless bound?
        return "#{@control_id}_#{kind}" if @control_id.to_s.start_with?("#{@form.field_id(@attribute)}_")

        @form.field_id(@attribute, kind)
      end

      def label_element
        return unless @label_content

        target = labelable_control? ? { for: @label_for.presence } : { id: label_id }
        options = attributes_for(:label, target.compact.merge(@label_content.options))
        tag.label(@label_content.text, **options)
      end

      def control_element
        @control_element ||= (control || content.presence)&.to_s
      end

      def helper_text_element
        return unless @helper_text_content

        options = attributes_for(:helper_text, { id: helper_text_id }.merge(@helper_text_content.options))
        tag.p(@helper_text_content.text, **options)
      end

      def validation_message_element
        return unless @validation_message_content

        options = { id: validation_message_id }.merge(@validation_message_content.options)
        render(Gustwave::Form::ValidationMessage.new(validation: option_value(:validation), **options)) do
          @validation_message_content.text
        end
      end
    end
  end
end
