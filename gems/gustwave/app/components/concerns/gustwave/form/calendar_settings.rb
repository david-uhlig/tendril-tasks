# frozen_string_literal: true

module Gustwave
  module Form
    # The calendar settings both datepickers share: the "Today" and "Clear"
    # buttons, the first and last date that can be picked, the title, the
    # calendar's locale for +I18n.locale+, and formatting a date with the
    # calendar's format. The including class expects +@format+ to be set
    # before it calls +resolve_calendar_dates+ or +calendar_attributes+.
    module CalendarSettings
      extend ActiveSupport::Concern

      # The format that's used when the locale's date format isn't one Rails
      # reads back. Flowbite's own datepicker reads +mm/dd/yyyy+ when none is
      # given, which Rails misreads, so the components use this one instead.
      ISO_FORMAT = "yyyy-mm-dd"

      # The tokens of flowbite-datepicker's formats.
      FORMAT_TOKENS = /dd?|DD?|mm?|MM?|yy?(?:yy)?/
      FORMAT_NAME_TOKENS = %w[D DD M MM].freeze
      private_constant :FORMAT_TOKENS, :FORMAT_NAME_TOKENS

      # The Stimulus controller that gives the calendar a locale other than English.
      CONTROLLER = "gustwave--datepicker"
      # The locale Flowbite's calendar ships with, which needs no controller.
      BUILT_IN_LANGUAGE = "en"
      # The date translations a calendar locale is built from.
      DATE_NAME_KEYS = %i[day_names abbr_day_names month_names abbr_month_names].freeze

      private

      # Sets the calendar settings a constructor was given. Flags are cast to
      # booleans, and +autoselect_today+ needs +buttons+: in strict mode
      # without them it raises, otherwise it is turned off.
      def calendar_settings(buttons:, autoselect_today:, min_date:, max_date:, title:)
        @buttons = ActiveModel::Type::Boolean.new.cast(buttons) == true
        @autoselect_today = ActiveModel::Type::Boolean.new.cast(autoselect_today) == true
        if @autoselect_today && !@buttons
          raise ArgumentError, "#{self.class.name}'s autoselect_today needs buttons: true" if Gustwave.strict?

          @autoselect_today = false
        end
        @given_min_date = min_date
        @given_max_date = max_date
        @title = title.presence
      end

      # Sets +@min_date+ and +@max_date+ from the given dates, formatted with +@format+.
      def resolve_calendar_dates
        @min_date = format_date(@given_min_date)
        @max_date = format_date(@given_max_date)
      end

      # The attributes Flowbite reads from the input. Flowbite only checks
      # whether a flag is present, so a flag that is off is left out: even
      # "false" would turn it on.
      def calendar_attributes
        {
          "datepicker-buttons" => (@buttons ? "" : nil),
          "datepicker-autoselect-today" => (@autoselect_today ? "" : nil),
          "datepicker-format" => @format,
          "datepicker-min-date" => @min_date,
          "datepicker-max-date" => @max_date,
          "datepicker-title" => @title
        }.compact
      end

      def calendar_language = I18n.locale.to_s

      # The calendar locale of +I18n.locale+, in flowbite-datepicker's shape,
      # or +nil+ for English and for locales without all four lists of day
      # and month names.
      def calendar_locale
        return if calendar_language == BUILT_IN_LANGUAGE

        names = DATE_NAME_KEYS.index_with { |key| I18n.t("date.#{key}", default: nil) }
        return unless names.values.all?(Array)

        {
          days: names[:day_names],
          daysShort: names[:abbr_day_names],
          daysMin: names[:abbr_day_names].map { |name| name.first(2) },
          months: names[:month_names].compact,
          monthsShort: names[:abbr_month_names].compact,
          today: t(".today"),
          clear: t(".clear"),
          weekStart: t(".week_start")
        }
      end

      # Merges the calendar locale into the input's options: the controller,
      # the locale as JSON and the language. The caller gives the input its ID
      # first, since the controller needs one to find Flowbite's calendar.
      def with_calendar_locale(options, locale)
        options = merge_data_tokens(options, controller: CONTROLLER)
        options[:data][:"#{CONTROLLER}-locale-value"] = locale.to_json
        options.merge("datepicker-language" => calendar_language)
      end

      # Formats a Date or Time with +@format+. Strings pass through, and blank
      # values become +nil+.
      def format_date(value)
        return value.presence unless value.respond_to?(:strftime)

        @format.gsub(FORMAT_TOKENS) do |token|
          case token
          when "d" then value.day.to_s
          when "dd" then value.day.to_s.rjust(2, "0")
          when "m" then value.month.to_s
          when "mm" then value.month.to_s.rjust(2, "0")
          when "y" then value.year.to_s
          when "yy" then value.year.to_s.rjust(2, "0").last(2)
          when "yyyy" then value.year.to_s.rjust(4, "0")
          else
            raise ArgumentError, "#{self.class.name} can't format a #{value.class} with the format #{@format.inspect}: " \
                                 "the day and month names of #{FORMAT_NAME_TOKENS.join(", ")} need a locale. Pass the date as a String."
          end
        end
      end
    end
  end
end
