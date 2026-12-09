# frozen_string_literal: true

module Gustwave
  # A form builder that renders Rails' input, text area, rich text area, file
  # field and select helpers as Gustwave::Form::Field with a
  # Gustwave::Form::Input, Gustwave::Form::Textarea,
  # Gustwave::Form::RichTextarea, Gustwave::Form::FileInput,
  # Gustwave::Form::Dropzone, Gustwave::Form::Range or Gustwave::Form::Select. A form opts in with
  # +builder:+. Gustwave never sets +default_form_builder+.
  #
  #   <%= form_with model: @task, builder: Gustwave::FormBuilder do |f| %>
  #     <%= f.text_field :title, helper_text: "Shown in the task list." %>
  #     <%= f.email_field :contact, icon: :envelope, size: :lg, placeholder: "name@example.com" %>
  #     <%= f.text_area :notes, rows: 4 %>
  #     <%= f.select :country, @countries, prompt: "Choose a country", size: :lg %>
  #     <%= f.hidden_field :project_id %>
  #   <% end %>
  #
  # The helpers keep Rails' names and signatures, so switching a form to the
  # builder changes no call: HTML options still go to the +<input>+ or
  # +<textarea>+. They also take the field's +label+, +helper_text+,
  # +validation+ and +validation_message+ and the input's +size+, +icon+ and +trailing_icon+.
  # +size+ is Gustwave's size, so the HTML attribute goes in +html:+, e.g.
  # <tt>f.text_field :title, html: { size: 20 }</tt>. A block receives the
  # field, to set its slots:
  #
  #   <%= f.text_field :title do |field| %>
  #     <% field.with_helper_text { "Read our #{link_to("rules", rules_path)}.".html_safe } %>
  #   <% end %>
  #
  # +select+ and +collection_select+ take two hashes, as in Rails. The first
  # holds Rails' select options (+prompt+, +include_blank+, +selected+,
  # +disabled+, +include_hidden+) and Gustwave's: the field's +label+,
  # +helper_text+, +validation+ and +validation_message+ and the select's
  # +size+ and +style+. The second is the +<select>+'s HTML attributes and
  # goes to the select as +html:+, so a +size+ or +style+ in it is the HTML
  # attribute: <tt>f.select :tags, @tags, { size: :lg }, { size: 5 }</tt>.
  # The block of +select+ stays Rails': it supplies the option tags, and
  # doesn't receive the field. Set a select's slots with
  # Gustwave::Form::Field directly:
  #
  #   <%= f.select :country, @countries, prompt: "Choose a country", size: :lg, helper_text: "Where you live." %>
  #   <%= f.select :tags, @tags, {}, multiple: true, size: 5 %>
  #   <%= f.collection_select :country_id, Country.all, :id, :name, include_blank: true %>
  #
  # Overridden: +text_field+, +email_field+, +password_field+, +number_field+,
  # +url_field+, +telephone_field+ (+phone_field+), +search_field+,
  # +date_field+, +time_field+, +datetime_field+, +datetime_local_field+,
  # +month_field+ and +week_field+, which render an input, +textarea+
  # (+text_area+), +rich_textarea+ (+rich_text_area+) and +file_field+, which
  # render a textarea, a rich textarea and a file input, +range_field+, which
  # renders a range, and +select+ and +collection_select+, which render a
  # select, and +check_box+ (+checkbox+), which renders a checkbox, and
  # +radio_button+, which renders a radio.
  # Every other helper stays Rails', including the other select helpers such
  # as +grouped_collection_select+ and +time_zone_select+,
  # +collection_check_boxes+ and +collection_radio_buttons+.
  #
  # +check_box+ renders a Gustwave::Form::InlineField with a
  # Gustwave::Form::Checkbox, so the label goes beside the box and the helper
  # text under the label. The signature is Rails', with the checked and the
  # unchecked value after the options, and it takes the checkbox's +color+:
  #
  #   <%= f.check_box :terms, label: "I accept the terms", helper_text: "You can withdraw at any time." %>
  #   <%= f.check_box :newsletter, { color: :green }, "yes", "no" %>
  #
  # +radio_button+ renders a Gustwave::Form::InlineField with a
  # Gustwave::Form::Radio the same way. The signature is Rails': the
  # attribute, the value and the options. Without a +label+, the label is the
  # translation for the value, otherwise the humanized value. One radio is one
  # field, so the radios of a group leave the attribute's error message to
  # their +fieldset+, which renders it once:
  #
  #   <%= f.fieldset :plan, label: "Plan" do %>
  #     <%= f.radio_button :plan, "free", helper_text: "No card needed." %>
  #     <%= f.radio_button :plan, "pro", color: :green %>
  #   <% end %>
  #
  # +toggle+ has no Rails helper. It renders a Gustwave::Form::InlineField
  # with a Gustwave::Form::Toggle through Rails' +check_box+, so the label
  # goes beside the switch and the helper text under the label. It takes
  # Rails' +checked_value+ and +unchecked_value+ after the options, and the
  # toggle's +size+ and +color+:
  #
  #   <%= f.toggle :published, color: :green, helper_text: "Visible to everyone." %>
  #   <%= f.toggle :published, { size: :lg }, "yes", "no" %>
  #
  # The rich textarea's +editor+, +sticky_toolbar+ and +toolbar_id+ are its
  # options, and the rest of the options are the editor element's attributes.
  #
  # The builder holds no markup or classes. Whatever it renders can be
  # rendered with Gustwave::Form::Field and its control directly.
  #
  # === Extending
  #
  # An app's subclass renders its own field classes with +field_class+, for
  # the helpers with the label above the control, and +inline_field_class+,
  # for those with the label beside it. +fieldset_class+ is the class of
  # +fieldset+. It adds helpers for its own controls with +render_field+ and
  # +render_inline_field+:
  #
  #   class AppFormBuilder < Gustwave::FormBuilder
  #     self.field_class = "App::Field"
  #     self.inline_field_class = "App::InlineField"
  #     self.fieldset_class = "App::Fieldset"
  #
  #     def rating(attribute, options = {}, &block)
  #       render_field(attribute, :rating, options, &block)
  #     end
  #   end
  #
  # @status alpha
  class FormBuilder < ActionView::Helpers::FormBuilder
    # The field class the helpers render, as a class or class name. Set it on
    # a subclass, with a class name so it survives code reloading. Part of
    # the extension API, see docs/design.md, "Public API and stability".
    class_attribute :field_class,
                    instance_writer: false,
                    instance_predicate: false,
                    default: "Gustwave::Form::Field"

    # The field class of the helpers whose label goes beside the control, as
    # +toggle+'s, +check_box+'s and +radio_button+'s do. Set it like +field_class+.
    class_attribute :inline_field_class,
                    instance_writer: false,
                    instance_predicate: false,
                    default: "Gustwave::Form::InlineField"

    # The class +fieldset+ renders, as a class or class name. Set it like
    # +field_class+.
    class_attribute :fieldset_class,
                    instance_writer: false,
                    instance_predicate: false,
                    default: "Gustwave::Form::Fieldset"

    # The options that go to the field. The rest goes to the control: an
    # input's +size+, +icon+ and +trailing_icon+ are its options, everything else the HTML
    # attributes of the form element. +html:+ goes to the control, too.
    FIELD_OPTIONS = %i[label helper_text validation validation_message].freeze

    # The input type each overridden helper renders
    INPUT_TYPES = {
      text_field: :text,
      email_field: :email,
      password_field: :password,
      number_field: :number,
      url_field: :url,
      telephone_field: :tel,
      search_field: :search,
      date_field: :date,
      time_field: :time,
      datetime_field: :datetime_local,
      datetime_local_field: :datetime_local,
      month_field: :month,
      week_field: :week
    }.freeze

    INPUT_TYPES.each do |helper, type|
      define_method(helper) do |attribute, options = {}, &block|
        render_field(attribute, :input, options.to_h.symbolize_keys.merge(type:), &block)
      end
    end

    # Renders an input of type +tel+, as +telephone_field+ does, under Rails'
    # name +phone_field+. The options are as for +render_field+: an input's
    # +size+, +icon+ and +trailing_icon+ go to the input, and the rest are HTML attributes.
    #
    # @return [ActiveSupport::SafeBuffer]
    alias_method :phone_field, :telephone_field

    # Renders a field with a Gustwave::Form::Textarea. Rails' +size: "20x40"+
    # still sets +cols+ and +rows+.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field,
    #   +frame_options+, +header_options+, +body_options+ and +footer_options+ to the textarea's frame, and the
    #   rest are the HTML attributes of the +<textarea>+.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def textarea(attribute, options = {}, &block)
      render_field(attribute, :textarea, options, &block)
    end
    alias_method :text_area, :textarea

    # Renders a field with a Gustwave::Form::RichTextarea. The block receives
    # the field, as for the input helpers.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field,
    #   +editor+, +sticky_toolbar+, +toolbar_id+, +frame_options+, +header_options+, +body_options+ and
    #   +footer_options+ to the editor, and the rest are the HTML attributes of the editor element.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def rich_textarea(attribute, options = {}, &block)
      render_field(attribute, :rich_textarea, options, &block)
    end
    alias_method :rich_text_area, :rich_textarea

    # Renders a field with a Gustwave::Form::FileInput. +size+ is Gustwave's,
    # so the HTML attribute goes in +html:+.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field,
    #   +size+ to the file input, and the rest are the HTML attributes of the +<input>+.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def file_field(attribute, options = {}, &block)
      render_field(attribute, :file_input, options, &block)
    end

    # Renders a field with a Gustwave::Form::Dropzone. There is no Rails helper
    # of this name; it takes the options of +file_field+.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field,
    #   +icon+, +wrapper_options+, +prompt_options+ and +files_options+ to the dropzone, and the rest are the
    #   HTML attributes of the +<input>+, e.g. +multiple+, +accept+ and +direct_upload+.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def dropzone(attribute, options = {}, &block)
      render_field(attribute, :dropzone, options, &block)
    end

    # Renders a field with a Gustwave::Form::Datepicker. There is no Rails helper
    # of this name; +date_field+ still renders the browser's own date input.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field,
    #   the datepicker's +autohide+, +buttons+, +autoselect_today+, +format+, +min_date+, +max_date+,
    #   +orientation+ and +title+, +size+, +icon+ and +trailing_icon+ to the datepicker, and the rest are
    #   the HTML attributes of the +<input>+.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def datepicker(attribute, options = {}, &block)
      render_field(attribute, :datepicker, options, &block)
    end

    # Renders a field with a Gustwave::Form::InlineDatepicker: an always-visible
    # calendar that writes the picked date as +yyyy-mm-dd+ into a hidden field.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field,
    #   +buttons+, +autoselect_today+, +min_date+, +max_date+, +title+ and +calendar_options+ to the calendar,
    #   and the rest are the HTML attributes of the hidden +<input>+.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def inline_datepicker(attribute, options = {}, &block)
      render_field(attribute, :inline_datepicker, options, &block)
    end

    # Renders a field with a Gustwave::Form::Range. +size+ is Gustwave's, so
    # the HTML attribute goes in +html:+.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field,
    #   +size+ to the range, and the rest are the HTML attributes of the +<input>+, e.g. +min+, +max+, +step+
    #   and +value+.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def range_field(attribute, options = {}, &block)
      render_field(attribute, :range, options, &block)
    end

    # Renders an inline field with a Gustwave::Form::Toggle. There is no
    # Rails helper of this name, so it follows +check_box+: the options, then
    # the checked and the unchecked value. The block receives the field, as
    # for the input helpers.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] as for +render_field+; +size+ and +color+ go to the toggle.
    # @param checked_value [Object] Rails' value of a checked box.
    # @param unchecked_value [Object] Rails' value of an unchecked box.
    # @return [ActiveSupport::SafeBuffer]
    def toggle(attribute, options = {}, checked_value = "1", unchecked_value = "0", &block)
      options = options.to_h.symbolize_keys.merge(checked_value:, unchecked_value:)
      render_inline_field(attribute, :toggle, options, &block)
    end

    # Renders an inline field with a Gustwave::Form::Checkbox. The signature
    # is Rails': the options, then the checked and the unchecked value. The
    # block receives the field, as for the input helpers.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] as for +render_field+; +color+ and +include_hidden+ go to the checkbox.
    # @param checked_value [Object] Rails' value of a checked box.
    # @param unchecked_value [Object] Rails' value of an unchecked box.
    # @return [ActiveSupport::SafeBuffer]
    def check_box(attribute, options = {}, checked_value = "1", unchecked_value = "0", &block)
      options = options.to_h.symbolize_keys.merge(checked_value:, unchecked_value:)
      render_inline_field(attribute, :checkbox, options, &block)
    end
    # Rails 8 names the helper +checkbox+ and keeps +check_box+ as its alias.
    alias_method :checkbox, :check_box if ActionView::Helpers::FormBuilder.method_defined?(:checkbox)

    # Renders an inline field with a Gustwave::Form::Radio. The signature is
    # Rails': the attribute, the value the radio stands for, then the options.
    # The block receives the field, as for the input helpers.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param tag_value [Object] the value of the radio.
    # @param options [Hash] as for +render_field+; +color+ goes to the radio.
    # @return [ActiveSupport::SafeBuffer]
    def radio_button(attribute, tag_value, options = {}, &block)
      options = options.to_h.symbolize_keys.merge(value: tag_value)
      render_inline_field(attribute, :radio, options, &block)
    end

    # Renders a Gustwave::Form::Fieldset for the fields of one attribute, like
    # the radios of a choice or the checkboxes of a +multiple+ attribute, with the legend, the validation
    # message and the helper text of the group. There is no Rails helper
    # of this name.
    #
    #   <%= f.fieldset :tag_ids, helper_text: "Pick any." do %>
    #     <%= f.check_box :tag_ids, { multiple: true, label: "Urgent" }, "urgent", nil %>
    #     <%= f.check_box :tag_ids, { multiple: true, label: "Home" }, "home", nil %>
    #   <% end %>
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+, and the HTML attributes of the +<fieldset>+.
    # @yield [fieldset] the fields of the group. Receives the fieldset, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def fieldset(attribute, options = {}, &block)
      @template.render(fieldset_class.to_s.constantize.new(attribute, form: self, **options.to_h.symbolize_keys), &block)
    end

    # Renders a Gustwave::Form::ValidationMessage: the attribute's error
    # messages on their own, for a group that isn't a Gustwave::Form::Fieldset.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param options [Hash] +validation+ and the HTML attributes of the +<p>+.
    # @yield the message, instead of the attribute's errors.
    # @return [ActiveSupport::SafeBuffer]
    def validation_message(attribute, options = {}, &block)
      @template.render(Gustwave::Form::ValidationMessage.new(attribute, form: self, **options.to_h.symbolize_keys), &block)
    end

    # The options of a select helper that go to the control as they are.
    # +disabled+ goes as +disabled_choices+.
    SELECT_CONTROL_OPTIONS = %i[size style prompt include_blank selected include_hidden].freeze

    # Rails reads these from the options of a select, too, when the HTML
    # attributes don't have them.
    SELECT_HTML_OPTIONS = %i[required multiple].freeze

    # Renders a field with a Gustwave::Form::Select. +options+ holds Rails'
    # select options and Gustwave's, +html_options+ the +<select>+'s HTML
    # attributes. The block is Rails': it supplies the option tags and doesn't
    # receive the field.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param choices [Array, Hash, String, nil] the choices, as Rails' +select+ takes them.
    # @param options [Hash] Rails' +prompt+, +include_blank+, +selected+, +disabled+ and +include_hidden+, the field's +label+, +helper_text+, +validation+ and +validation_message+, and the select's +size+ and +style+.
    # @param html_options [Hash] the HTML attributes of the +<select>+, passed to it as +html:+.
    # @yield the option tags, instead of +choices+.
    # @return [ActiveSupport::SafeBuffer]
    def select(attribute, choices = nil, options = {}, html_options = {}, &block)
      choices = @template.capture { block.call || "" } if block
      render_select(attribute, choices, options, html_options)
    end

    # Renders a field with a Gustwave::Form::Select, for a collection of
    # objects. +value_method+ and +text_method+ are method names or anything
    # that responds to +call+, and +selected+ and +disabled+ may be a Proc that
    # tells which objects, as in Rails. Takes the options of +select+.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param collection [Enumerable] the objects to choose from.
    # @param value_method [Symbol, String, Proc] the method that returns each option's value, or a Proc that
    #   takes an object.
    # @param text_method [Symbol, String, Proc] the method that returns each option's text, or a Proc that
    #   takes an object.
    # @param options [Hash] as for +select+'s +options+: Rails' +prompt+, +include_blank+, +selected+,
    #   +disabled+ and +include_hidden+, the field's +label+, +helper_text+, +validation+ and
    #   +validation_message+, and the select's +size+ and +style+. +selected+ and +disabled+ may be a Proc
    #   that tells which objects.
    # @param html_options [Hash] the HTML attributes of the +<select>+, as for +select+'s +html_options+.
    # @return [ActiveSupport::SafeBuffer]
    def collection_select(attribute, collection, value_method, text_method, options = {}, html_options = {})
      options = options.to_h.symbolize_keys
      choices = collection.map do |item|
        [ collection_value(item, text_method), collection_value(item, value_method) ]
      end
      %i[selected disabled].each do |key|
        next unless options[key].is_a?(Proc)

        options[key] = collection.filter_map { |item| collection_value(item, value_method) if options[key].call(item) }
      end
      render_select(attribute, choices, options, html_options)
    end

    # Renders a field for +attribute+ with a control of the slot type
    # +control+, e.g. +:input+ or one an app adds to Gustwave::Form::Field
    # with +extend_slot+. This is what every helper calls, and the one to call
    # for a helper of an app's own.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param control [Symbol] the type of the field's +control+ slot.
    # @param options [Hash] +label+, +helper_text+, +validation+ and +validation_message+ go to the field, an input's +size+, +icon+ and +trailing_icon+ to the control, and the rest are the HTML attributes of the form element. String keys are accepted. +html:+ holds HTML attributes of the form element, also those named like an option of the control.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def render_field(attribute, control, options = {}, &block)
      options = options.to_h.symbolize_keys
      render_field_with(attribute, control, options.slice(*FIELD_OPTIONS), options.except(*FIELD_OPTIONS), &block)
    end

    # Renders an inline field for +attribute+, with the label beside the
    # control, as +render_field+ renders a stacked one. +control+ is a type
    # of the +control+ slot of +inline_field_class+.
    #
    # @param attribute [Symbol, String] the attribute.
    # @param control [Symbol] the type of the inline field's +control+ slot.
    # @param options [Hash] as for +render_field+.
    # @yield [field] the field, to set its slots.
    # @return [ActiveSupport::SafeBuffer]
    def render_inline_field(attribute, control, options = {}, &block)
      options = options.to_h.symbolize_keys
      render_field_with(attribute, control, options.slice(*FIELD_OPTIONS), options.except(*FIELD_OPTIONS),
                        field_class: inline_field_class, &block)
    end

    private

    # Renders the field with its own options and the control's.
    def render_field_with(attribute, control, field_options, control_options, field_class: self.field_class, &block)
      field = field_class.to_s.constantize.new(attribute, form: self, **field_options)

      @template.render(field) do |rendered|
        rendered.with_control(control, **control_options)
        block&.call(rendered)
      end
    end

    # Sends each option of a select helper to the field or to the control,
    # and the HTML attributes to the control as +html:+, so one named like
    # an option of the select stays an attribute. An +html+ in the options
    # counts as HTML attributes, which +html_options+ win over. Options
    # Rails doesn't know are dropped, as Rails ignores them.
    def render_select(attribute, choices, options, html_options)
      options = options.to_h.symbolize_keys
      html_options = Gustwave::HtmlAttributesHelper.merge_html(html: options[:html]).merge(html_options.to_h.symbolize_keys)
      SELECT_HTML_OPTIONS.each do |key|
        html_options[key] = options[key] if options.key?(key) && !html_options.key?(key)
      end

      control_options = options.slice(*SELECT_CONTROL_OPTIONS).merge(choices:)
      control_options[:disabled_choices] = options[:disabled] if options.key?(:disabled)
      control_options[:html] = html_options if html_options.any?
      render_field_with(attribute, :select, options.slice(*FIELD_OPTIONS), control_options)
    end

    def collection_value(item, method)
      method.respond_to?(:call) ? method.call(item) : item.public_send(method)
    end
  end
end
