# frozen_string_literal: true

module TendrilTasks
  # Renders Gustwave::Paragraph with the app's default leading size and hyphenation.
  class Paragraph < TendrilTasks::Component
    toggle :hyphenated, "hyphens-auto"

    def initialize(text = nil, size: :lg, hyphenated: true, **options)
      @text = text
      @size = size

      select_options(hyphenated:)
      @options = attributes_for(options)
      @options[:lang] ||= I18n.locale if hyphenated
    end

    def call
      render(Gustwave::Paragraph.new(text, size:, **@options)) { content }
    end

    private

    attr_reader :text, :size
  end
end
