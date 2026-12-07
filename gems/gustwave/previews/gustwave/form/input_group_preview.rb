module Gustwave
  module Form
    class InputGroupPreview < ViewComponent::Preview
      # A leading dropdown with country flags, and a select. The menu items are buttons. The divider between the
      # dropdown and the select is the dropdown's end border plus the select's 2px light start border, both caller classes.
      def select_dropdown
        render_with_template
      end

      # A leading dropdown, "All categories", an input and a search button attached at its end.
      def dropdown
        render_with_template
      end

      # A search input with a category dropdown in front of it. The dropdown's menu items are buttons, and the search
      # button is an icon at the input's end.
      def search_dropdown
        render_with_template
      end

      # A search input with a country dropdown in front of it. The trigger shows a flag and "USA", and each country in
      # the menu has a round flag. The divider is the dropdown's end border plus the input's 2px light start border.
      def search_location
        render_with_template
      end

      # A leading dropdown with a country flag and calling codes in its menu, and a telephone input with a pattern.
      def phone_code
        render_with_template
      end

      # A number input with a wallet icon and a currency dropdown at its end.
      def currency
        render_with_template
      end

      # A number input with a currency dropdown in front of it, above a range slider for a price range.
      def number_slider
        render_with_template
      end

      # Two number inputs with currency dropdowns, a button between them to swap them, and a reset link below.
      def convert_currency
        render_with_template
      end

      # A phone number input with a country dropdown in front of it, showing a flag and the dial code. The label is
      # only for screen readers.
      def phone_country_code
        render_with_template
      end

      # A phone number input with a country dropdown in front of it, helper text and a button that sends the
      # verification code.
      def phone_verification
        render_with_template
      end

      # A select of phone numbers with a copy button at its end. The copy button shows a tooltip, which says Copied!
      # after the copy.
      def phone_select
        render_with_template
      end

      # A phone number input with a country dropdown in front and a verification option dropdown behind it.
      def phone_verification_advanced
        render_with_template
      end

      # A sign-up form with a phone number input in a country dropdown, a password field, a checkbox that accepts the
      # terms and a submit button.
      def phone_auth
        render_with_template
      end

      # A time input with a clock icon at its end, as the timepicker with an icon.
      def time
        render_with_template
      end

      # A time input with a "Duration" dropdown at its end, whose menu lists three durations.
      # @display min_height 300px
      def time_duration
        render_with_template
      end

      # A time input with a time zone select at its end. The select's start corners are square and its divider is a class.
      def time_zone
        render_with_template
      end

      # The input group's options, for trying out how they combine. The addons take the group's size, and the row stays
      # as high as the taller of control and addons. The icon toggle puts an icon inside the input.
      # @param size select { choices: [sm, md, lg] }
      # @param leading select { choices: [none, text, button, dropdown] }
      # @param trailing select { choices: [none, text, button, dropdown] }
      # @param control select { choices: [input, select] }
      # @param icon toggle
      def playground(size: :md, leading: :text, trailing: :none, control: :input, icon: false)
        render_with_template(locals: {
          size: size.to_sym,
          leading: leading.to_sym,
          trailing: trailing.to_sym,
          control: control.to_sym,
          icon: ActiveModel::Type::Boolean.new.cast(icon)
        })
      end
    end
  end
end
