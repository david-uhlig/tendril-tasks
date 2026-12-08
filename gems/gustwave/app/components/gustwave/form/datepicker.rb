# frozen_string_literal: true

module Gustwave
  module Form
    # Use Datepicker to let the user pick a date from a calendar in a text
    # input. It is an Input with Flowbite's datepicker attached: the calendar
    # opens on the input, and picking a date writes it into the input. The
    # calendar needs Flowbite's JavaScript, which the turbo bundle starts on
    # +turbo:load+.
    #
    # <b>Rails date attributes need a format Rails reads back.</b> Flowbite's
    # own default, +mm/dd/yyyy+, is read by Rails' date type as
    # day/month/year: a date whose day is above 12 is lost, and one whose day
    # is 12 or below is saved with day and month swapped. Neither raises an
    # error. A bound datepicker raises for such a format, and renders the
    # attribute's date in its format.
    #
    # The default format follows the locale's +date.formats.default+, e.g.
    # +%d.%m.%Y+ becomes +dd.mm.yyyy+, when it has only numeric days, months
    # and four-digit years in an order Rails reads back. Otherwise, e.g. for
    # +%m/%d/%Y+, it is +yyyy-mm-dd+.
    #
    # The calendar speaks +I18n.locale+. Flowbite only ships English, so in
    # any other locale the +gustwave--datepicker+ Stimulus controller
    # registers a calendar locale built from the +date.day_names+,
    # +date.abbr_day_names+, +date.month_names+ and +date.abbr_month_names+
    # translations, e.g. from rails-i18n, and the component's own "Today",
    # "Clear" and first day of the week. A locale missing any of these four
    # keeps the English calendar. A datepicker without an ID gets one, which
    # the controller needs to find Flowbite's calendar.
    #
    # Examples:
    #
    # Binds the datepicker to a date attribute, with a format that Rails reads
    # as a day, month and year:
    #
    #   <%= render Gustwave::Form::Datepicker.new(:starts_on, form: f, format: "dd.mm.yyyy", min_date: Date.current) %>
    #
    # Renders a datepicker without a form builder, with a value in its format
    # and the "Today" and "Clear" buttons:
    #
    #   <%= render Gustwave::Form::Datepicker.new(name: "starts_on", id: "starts_on", value: "2026-12-24", buttons: true) %>
    #
    # Renders a datepicker without the calendar icon of its input:
    #
    #   <%= render Gustwave::Form::Datepicker.new(:starts_on, form: f, icon: nil) %>
    #
    # @status alpha
    class Datepicker < Input
      # The format Flowbite's own datepicker reads when none is given is
      # +mm/dd/yyyy+, which Rails misreads, so the component uses this one
      # when the locale's date format isn't one Rails reads back.
      DEFAULT_FORMAT = "yyyy-mm-dd"

      # The strftime directives of a locale's date format that have a
      # flowbite-datepicker token.
      STRFTIME_TOKENS = { "%d" => "dd", "%-d" => "d", "%e" => "d", "%m" => "mm", "%-m" => "m", "%Y" => "yyyy" }.freeze

      # The tokens of flowbite-datepicker's formats.
      FORMAT_TOKENS = /dd?|DD?|mm?|MM?|yy?(?:yy)?/
      FORMAT_NAME_TOKENS = %w[D DD M MM].freeze

      # The Stimulus controller that gives the calendar a locale other than English.
      CONTROLLER = "gustwave--datepicker"
      # The locale Flowbite's calendar ships with, which needs no controller.
      BUILT_IN_LANGUAGE = "en"
      # The date translations a calendar locale is built from.
      DATE_NAME_KEYS = %i[day_names abbr_day_names month_names abbr_month_names].freeze

      # The parts of the numeric tokens, in the order a Rails date reads them.
      TOKEN_PARTS = { "d" => :day, "dd" => :day, "m" => :month, "mm" => :month, "yyyy" => :year }.freeze
      RAILS_SAFE_ORDERS = [ %i[year month day], %i[day month year] ].freeze
      private_constant :FORMAT_TOKENS, :FORMAT_NAME_TOKENS, :TOKEN_PARTS, :RAILS_SAFE_ORDERS, :STRFTIME_TOKENS

      option :type, default: :text, values: %i[text], internal: true
      derive :helper, from: :type, values: { text: :text_field }

      option :orientation, default: :bottom, values: %i[
        auto top bottom left right top_left top_right bottom_left bottom_right
      ]

      # @param attribute [Symbol, String, nil] the attribute the input is bound to. Needs +form:+.
      # @param form [ActionView::Helpers::FormBuilder, nil] the form builder the input is bound to.
      # @param size [Symbol, nil] the input's size: +:sm+, +:md+ or +:lg+.
      # @param validation [Symbol, nil] the validation state: +:none+, +:success+ or +:error+. Bound inputs with errors default to +:error+.
      # @param autohide [Boolean] whether the calendar closes once a date is picked. Defaults to +false+.
      # @param buttons [Boolean] whether the calendar shows the "Today" and "Clear" buttons. Defaults to +false+.
      # @param autoselect_today [Boolean] whether the "Today" button picks today, instead of only showing it. Only valid with +buttons: true+. Defaults to +false+.
      # @param format [String] the date format, e.g. <tt>"yyyy-mm-dd"</tt>. Defaults to the locale's +date.formats.default+ when Rails reads it back, otherwise +yyyy-mm-dd+. A bound datepicker needs a format Rails reads as a date, see the class docs.
      # @param min_date [String, Date, Time, nil] the first date that can be picked. Dates are formatted with +format+.
      # @param max_date [String, Date, Time, nil] the last date that can be picked. Dates are formatted with +format+.
      # @param orientation [Symbol] where the calendar opens, relative to the input: +:auto+, +:top+, +:bottom+, +:left+, +:right+, +:top_left+, +:top_right+, +:bottom_left+ or +:bottom_right+. Defaults to +:bottom+.
      # @param title [String, nil] a title shown above the calendar.
      # @param icon [Symbol, nil] the name of the icon shown at the input's start. Defaults to +:calendar_month+; +nil+ shows none.
      # @param trailing_icon [Symbol, nil] the name of an icon shown at the input's end.
      # @param options [Hash] the HTML attributes of the +<input>+. Attributes named +datepicker+ or +datepicker-*+ are replaced by the datepicker's own.
      # @raise [ArgumentError] for an +attribute+ without +form+, for +autoselect_today+ without +buttons+ in strict mode, and for a bound datepicker whose +format+ Rails can't read as a date.
      def initialize(attribute = nil, form: nil, size: DEFAULT, validation: DEFAULT, autohide: false, buttons: false,
                     autoselect_today: false, format: nil, min_date: nil, max_date: nil, orientation: DEFAULT,
                     title: nil, icon: :calendar_month, trailing_icon: nil, **options)
        super(attribute, form:, type: :text, size:, validation:, icon:, trailing_icon:, **options)
        @autohide = ActiveModel::Type::Boolean.new.cast(autohide) == true
        @buttons = ActiveModel::Type::Boolean.new.cast(buttons) == true
        @autoselect_today = ActiveModel::Type::Boolean.new.cast(autoselect_today) == true
        if @autoselect_today && !@buttons
          raise ArgumentError, "Gustwave::Form::Datepicker's autoselect_today needs buttons: true" if Gustwave.strict?

          @autoselect_today = false
        end
        @given_format = format.presence
        @given_min_date = min_date
        @given_max_date = max_date
        @title = title.presence
        select_options(orientation:)
      end

      # @return [void]
      def before_render
        super
        # Resolved at render time, so the default follows the locale the page renders in.
        @format = @given_format || locale_format
        @min_date = format_date(@given_min_date)
        @max_date = format_date(@given_max_date)
        if bound? && !rails_safe_format?(@format)
          raise ArgumentError, "Gustwave::Form::Datepicker is bound to #{bound_attribute.inspect} with the format #{@format.inspect}, " \
                               "which Rails' date type would misread. Use numeric day, month and year tokens in year-month-day " \
                               "or day-month-year order, e.g. \"yyyy-mm-dd\" or \"dd.mm.yyyy\"."
        end

        @input_options = datepicker_input_options
      end

      private

      # The input's HTML attributes with the datepicker's own. A caller's
      # datepicker attributes are replaced, and a bound input without a
      # +value:+ shows the attribute's date in the datepicker's format.
      def datepicker_input_options
        options = @input_options.reject { |name, _| datepicker_attribute?(name) }
        date = bound_date_value if bound? && !@options.key?(:value)
        options[:value] = date if date
        options = options.merge(datepicker_attributes)
        locale = calendar_locale
        return options unless locale

        options[:id] = generate_random_id(prefix: "datepicker") if !bound? && options[:id].blank?
        options = merge_data_tokens(options, controller: CONTROLLER)
        options[:data][:"#{CONTROLLER}-locale-value"] = locale.to_json
        options.merge("datepicker-language" => calendar_language)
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

      def datepicker_attribute?(name)
        name = name.to_s
        name == "datepicker" || name.start_with?("datepicker-")
      end

      # The attributes Flowbite reads from the input. Flowbite only checks
      # whether a flag is present, so a flag that is off is left out: even
      # "false" would turn it on.
      def datepicker_attributes
        orientation = option_value(:orientation)
        {
          "datepicker" => "",
          "datepicker-autohide" => (@autohide ? "" : nil),
          "datepicker-buttons" => (@buttons ? "" : nil),
          "datepicker-autoselect-today" => (@autoselect_today ? "" : nil),
          "datepicker-format" => @format,
          "datepicker-min-date" => @min_date,
          "datepicker-max-date" => @max_date,
          "datepicker-orientation" => (orientation.to_s.tr("_", " ") unless orientation == :bottom),
          "datepicker-title" => @title
        }.compact
      end

      # Flowbite reads a date in the datepicker's format, and Rails' date
      # type reads the numeric tokens of day, month and year in year-month-day
      # or day-month-year order, so the format must have exactly those.
      def rails_safe_format?(format)
        parts = format.scan(FORMAT_TOKENS).map { |token| TOKEN_PARTS[token] }
        RAILS_SAFE_ORDERS.include?(parts)
      end

      # The locale's +date.formats.default+ in flowbite-datepicker's tokens,
      # or DEFAULT_FORMAT when it has a directive without a token, e.g. a
      # month name, or isn't in an order Rails reads back.
      def locale_format
        strftime = I18n.t("date.formats.default", default: nil)
        return DEFAULT_FORMAT unless strftime.is_a?(String)

        directives = strftime.scan(/%-?[[:alpha:]]/)
        return DEFAULT_FORMAT unless directives.all? { |directive| STRFTIME_TOKENS.key?(directive) }

        format = strftime.gsub(/%-?[[:alpha:]]/, STRFTIME_TOKENS)
        rails_safe_format?(format) ? format : DEFAULT_FORMAT
      end

      def bound_date_value
        object = bound_form.object
        return unless object.respond_to?(bound_attribute)

        value = object.public_send(bound_attribute)
        format_date(value) if value.respond_to?(:strftime)
      end

      # Formats a Date or Time with the datepicker's format. Strings pass
      # through, and blank values become +nil+.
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
            raise ArgumentError, "Gustwave::Form::Datepicker can't format a #{value.class} with the format #{@format.inspect}: " \
                                 "the day and month names of #{FORMAT_NAME_TOKENS.join(", ")} need a locale. Pass the date as a String."
          end
        end
      end
    end
  end
end
