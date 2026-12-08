module Gustwave
  module Form
    class DropzonePreview < ViewComponent::Preview
      # A dropzone with the default icon and prompt, and the allowed files below the prompt in the block. On its own,
      # without a field, it takes its accessible name from +aria-label+.
      def default
        render_with_template
      end

      # A dropzone in a field, with its label above and its helper text below.
      def field
        render_with_template
      end

      # +multiple: true+ takes several files. Once files are picked or dropped, their names show below the prompt.
      def multiple
        render_with_template
      end

      # The success and error look of the dropzone, each with a validation message. The looks follow the input
      # field's.
      def validation
        render_with_template
      end

      # A disabled dropzone in a field.
      def disabled
        render_with_template
      end

      # The dropzone's options, for trying out how they combine.
      # @param validation select { choices: [none, success, error] }
      # @param disabled toggle
      # @param multiple toggle
      def playground(validation: :none, disabled: false, multiple: false)
        render_with_template(locals: {
          validation: validation.to_sym,
          disabled: ActiveModel::Type::Boolean.new.cast(disabled),
          multiple: ActiveModel::Type::Boolean.new.cast(multiple)
        })
      end
    end
  end
end
