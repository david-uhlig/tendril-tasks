# frozen_string_literal: true

module TendrilTasks
  module Home
    # Renders one of the home page's counts as a card. Links to the list of the
    # counted items only for signed in users, who can open it.
    #
    #   <%= render TendrilTasks::Home::StatsCard.new(:open_tasks, count: 12, href: tasks_path) %>
    class StatsCard < TendrilTasks::Component
      part :root, "h-full max-w-none rounded-xl shadow-md"

      # Number beside the text on phones, above it from sm up
      part :body, "flex items-center gap-4 px-5 py-4 sm:flex-col sm:items-start sm:gap-1 sm:p-6"

      part :count, "min-w-14 text-4xl sm:text-5xl font-extrabold tracking-tight"

      variant :stat, default: :open_tasks, allow_none: false, values: {
        open_tasks: { count: "text-blue-700 dark:text-blue-400" },
        initiatives: { count: "text-purple-700 dark:text-purple-400" },
        new_tasks: { count: "text-emerald-700 dark:text-emerald-400" }
      }

      # A blue border on hover instead of Gustwave::Card's gray background, on
      # which the description has too little contrast
      toggle :link,
             "hover:bg-white hover:border-blue-300 dark:hover:bg-gray-800 dark:hover:border-blue-500",
             internal: true

      # @param stat [Symbol] what is counted: +:open_tasks+, +:initiatives+ or +:new_tasks+.
      # @param count [Integer] the number to show.
      # @param href [String] the URL of the list with the counted items.
      def initialize(stat, count:, href:)
        select_options(stat:)
        @stat = option_value(:stat)
        @count = count
        @href = href
      end

      private

      attr_reader :stat, :count, :href

      def card_options
        if user_signed_in?
          { tag: :a, href:, class: classes(link: true) }
        else
          { class: classes }
        end
      end

      def card_id
        "home-stats-#{stat.to_s.dasherize}"
      end
    end
  end
end
