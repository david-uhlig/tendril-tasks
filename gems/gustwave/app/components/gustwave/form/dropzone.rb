# frozen_string_literal: true

module Gustwave
  module Form
    # Use Dropzone to render a box that picks files to upload by click or by
    # dropping them on it. Like every control, it renders on its own or bound
    # to a form builder, and Gustwave::Form::Field renders it with its label,
    # e.g. with +field.with_control_dropzone+ or +f.dropzone+: see
    # {file:README.md#Building_forms Building forms}.
    #
    #   <%= render Gustwave::Form::Dropzone.new(name: "files", aria: { label: "Upload files" }) %>
    #   <%= render Gustwave::Form::Dropzone.new(:attachments, form: f, multiple: true) do %>
    #     <p class="text-xs text-gray-500 dark:text-gray-400">PDF or PNG, up to 10 MB</p>
    #   <% end %>
    #
    # The block goes below the prompt. The box's text describes the input
    # (+aria-describedby+), so on its own the dropzone needs an accessible name
    # from the caller, e.g. +aria-label+.
    #
    # Flowbite hides the input inside a +<label>+. Here the input covers the box
    # transparently instead, so it keeps keyboard focus, takes dropped files
    # without JavaScript, and in a field the field's label stays the only label.
    #
    # The +gustwave--dropzone+ Stimulus controller highlights the box while
    # files are dragged over it and lists the chosen file names.
    # +direct_upload: true+ works as on Rails' +file_field+, bound or not.
    #
    # +options+ are the attributes of the +<input>+, so the box's size goes in
    # +wrapper_options:+, e.g. <tt>wrapper_options: { class: "h-48" }</tt>.
    #
    # Bound, +multiple: true+ names the input as a list and marks the form as
    # multipart, as Gustwave::Form::FileInput does.
    #
    # @status alpha
    class Dropzone < Gustwave::Component
      include Gustwave::Form::BoundControl
      include Gustwave::Visuals

      # The Stimulus controller that highlights the box and lists the chosen files, which the component wires up itself.
      CONTROLLER = "gustwave--dropzone"
      # The drag events of the box, which the controller answers to.
      DRAG_ACTIONS = "dragenter->gustwave--dropzone#dragEnter dragleave->gustwave--dropzone#dragLeave drop->gustwave--dropzone#drop"
      # The change event of the input, which lists the chosen files.
      CHANGE_ACTION = "change->gustwave--dropzone#showFiles"

      # The box around the input, the root element, with the classes shared by every validation state
      part :wrapper, "relative flex flex-col items-center justify-center w-full h-64 border-2 border-dashed rounded-lg cursor-pointer"

      # The content of the box: the visuals, the prompt, the block and the chosen files
      part :body, "flex flex-col items-center justify-center pt-5 pb-6"

      # The visuals above the prompt, sized as the visual of Gustwave::Form::Input
      part :visual, "w-8 h-8 mb-4 text-gray-500 dark:text-gray-400"

      # The prompt, with its emphasized text in bold
      part :prompt, "mb-2 text-sm text-gray-500 dark:text-gray-400 [&_strong]:font-semibold"

      # The paragraph that lists the names of the chosen files
      part :files, "mt-2 empty:mt-0 text-sm font-medium text-gray-900 dark:text-white"

      # The file input, which covers the box transparently
      part :input, "absolute inset-0 w-full h-full opacity-0 cursor-pointer disabled:cursor-not-allowed"

      # Flowbite shows no validation look for the dropzone, so the states color
      # the box's border and fill like the input field's; the input is invisible,
      # so the focus ring is on the box.
      variant :validation, default: :none, values: {
        none: { wrapper: "bg-gray-50 border-gray-300 hover:bg-gray-100 data-dragover:bg-gray-100 has-focus-visible:border-blue-500 has-focus-visible:ring-2 has-focus-visible:ring-blue-500 dark:bg-gray-700 dark:border-gray-600 dark:hover:border-gray-500 dark:hover:bg-gray-600 dark:data-dragover:border-gray-500 dark:data-dragover:bg-gray-600 dark:has-focus-visible:border-blue-500" },
        success: { wrapper: "bg-green-50 border-green-500 hover:bg-green-100 data-dragover:bg-green-100 has-focus-visible:ring-2 has-focus-visible:ring-green-500 dark:bg-gray-700 dark:border-green-500 dark:hover:bg-gray-600 dark:data-dragover:bg-gray-600" },
        error: { wrapper: "bg-red-50 border-red-500 hover:bg-red-100 data-dragover:bg-red-100 has-focus-visible:ring-2 has-focus-visible:ring-red-500 dark:bg-gray-700 dark:border-red-500 dark:hover:bg-gray-600 dark:data-dragover:bg-gray-600" }
      }

      # Set when the input is disabled. Its classes override the hover classes of the validation states.
      toggle :disabled_look, per: :validation, internal: true, values: {
        none: { wrapper: "cursor-not-allowed bg-gray-100 hover:bg-gray-100 data-dragover:bg-gray-100 dark:hover:bg-gray-700 dark:hover:border-gray-600 dark:data-dragover:bg-gray-700 dark:data-dragover:border-gray-600" },
        success: { wrapper: "cursor-not-allowed hover:bg-green-50 data-dragover:bg-green-50 dark:hover:bg-gray-700 dark:data-dragover:bg-gray-700" },
        error: { wrapper: "cursor-not-allowed hover:bg-red-50 data-dragover:bg-red-50 dark:hover:bg-gray-700 dark:data-dragover:bg-gray-700" }
      }

      # The icon above the prompt, +:cloud_arrow_up+ by default. +icon:+ is
      # shorthand for +with_visual_icon+, and +icon: nil+ renders none. Any
      # visual goes there, e.g. <tt>dropzone.with_visual_image("upload.png", alt: "")</tt>.
      renders_visuals :visuals

      # @param attribute [Symbol, String, nil] the attribute of the form's object the dropzone is for. Requires +form+.
      # @param form [ActionView::Helpers::FormBuilder, nil] a Rails form builder, or any subclass. Without it the dropzone is a plain +<input type="file">+ in a box.
      # @param validation [Symbol] the look of the box. Defaults to +:error+ while a bound attribute has errors, otherwise +:none+. Valid values are +:none+, +:success+ and +:error+. +:error+ also sets +aria-invalid+, unless the caller's +aria+ options say otherwise.
      # @param icon [Symbol, nil] Shorthand for +with_visual_icon+. Defaults to +:cloud_arrow_up+; +nil+ for none.
      # @param wrapper_options [Hash] the HTML attributes of the box around the input, e.g. +class+.
      # @param prompt_options [Hash] the HTML attributes of the prompt.
      # @param files_options [Hash] the HTML attributes of the paragraph that lists the chosen files.
      # @param options [Hash] the HTML attributes of the +<input>+, e.g. +name+, +id+, +multiple+, +accept+, +required+, +disabled+, +direct_upload+. +html:+ takes them as a hash, see Gustwave::Component.new.
      # @raise [ArgumentError] for an +attribute+ without +form+.
      def initialize(attribute = nil, form: nil, validation: DEFAULT, icon: :cloud_arrow_up,
                     wrapper_options: {}, prompt_options: {}, files_options: {}, **options)
        require_form_for_attribute(attribute, form)

        @attribute = attribute
        @form = form
        @icon = icon
        @wrapper_options = wrapper_options
        @prompt_options = prompt_options
        @files_options = files_options
        @options = options
        @validation_given = !validation.nil? && !validation.equal?(DEFAULT)
        select_options(validation:)
      end

      # @return [void]
      def before_render
        with_visual_icon(@icon) if @icon && !visuals?
        select_options(disabled_look: disabled?)
        @body_id = html_id.present? ? "#{html_id}_description" : generate_random_id(prefix: "dropzone-description")
        @wrapper_attributes = wrapper_attributes
        @input_options = input_options
      end

      # @return [ActiveSupport::SafeBuffer] the box with the input laid over it.
      def call
        tag.div(**@wrapper_attributes) do
          safe_join([
            tag.div(id: @body_id, class: classes(:body)) { safe_join([ *visuals, prompt_element, content, files_element ].compact) },
            element
          ])
        end
      end

      private

      # The box's attributes, with the drag controller next to the caller's own.
      def wrapper_attributes
        attributes = merge_data_tokens(@wrapper_options.deep_symbolize_keys, controller: CONTROLLER, action: DRAG_ACTIONS)
        attributes_for(:wrapper, attributes)
      end

      # The input's attributes: the caller's, its ID, the validation's
      # +aria-invalid+, the IDs describing it, then the target and change
      # action the controller uses.
      def input_options
        options = attributes_for(:input, @options)
        options[:id] = explicit_id if explicit_id
        options = merge_aria(options)
        options[:data] = { "gustwave--dropzone-target": "input" }.merge(options[:data].to_h.symbolize_keys)
        options = merge_data_tokens(options, action: CHANGE_ACTION)
        aria = options[:aria].to_h
        options.merge(aria: aria.merge(describedby: [ aria[:describedby], @body_id ].compact_blank.join(" ")))
      end

      # @return [ActiveSupport::SafeBuffer] the prompt, from the translations.
      def prompt_element
        tag.p(t(".prompt_html"), **attributes_for(:prompt, @prompt_options))
      end

      # The paragraph the controller fills with the names of the chosen files.
      # Empty until then, and announced politely to screen readers.
      #
      # @return [ActiveSupport::SafeBuffer]
      def files_element
        tag.p(**attributes_for(:files, configure_html_attributes(@files_options, aria: { live: "polite" },
                                                                 data: { "gustwave--dropzone-target": "files" })))
      end

      # The input: bound to the form's attribute, which marks the form as multipart, or a plain one.
      #
      # @return [ActiveSupport::SafeBuffer]
      def element
        if bound?
          bound_form.multipart = true
          render_bound_element(:file_field, bound_form, bound_attribute, @input_options)
        else
          tag.input(**direct_upload_options(@input_options), type: :file)
        end
      end
    end
  end
end
