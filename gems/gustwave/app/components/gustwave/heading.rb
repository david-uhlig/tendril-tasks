# frozen_string_literal: true

module Gustwave
  # Use Heading to title a page or a section with an +<h1>+ to +<h6>+ element.
  #
  # The +tag+ sets the level in the document outline and the +size+ sets the
  # look, so an +h2+ can look like an +h4+. Without a size, each tag has its
  # own. A heading has no margin, so spacing is up to the caller.
  #
  #   <%= render Gustwave::Heading.new("Team management") %>
  #   <%= render Gustwave::Heading.new("Acme for teams", tag: :h1, size: :"2xl", responsive: true) %>
  #   <%= render Gustwave::Heading.new("Open tasks", tag: :h2, size: :md, class: "mb-4") %>
  #
  # Pass a block to style part of the heading:
  #
  #   <%= render Gustwave::Heading.new(tag: :h1) do %>
  #     Find tasks with <span class="text-blue-600 dark:text-blue-500">the people you know</span>
  #   <% end %>
  #
  # Each heading gets an id from its text, so it can be linked to with an
  # anchor. A repeated id is numbered: +details+, +details-1+.
  #
  # @status alpha
  class Heading < Gustwave::Component
    include ActionView::Helpers::SanitizeHelper

    # The id prefix of a heading whose text yields no id, e.g. one made of symbols
    FALLBACK_ID_PREFIX = "heading"

    # The HTML tag, i.e. the heading level in the document outline
    option :tag, default: :h2, values: %i[h1 h2 h3 h4 h5 h6]

    variant :color, default: :default, values: {
      default: "text-gray-900 dark:text-white"
    }

    variant :size, default: :"2xl", values: {
      "2xl": "text-6xl font-extrabold",
      xl: "text-5xl font-extrabold",
      lg: "text-4xl font-bold",
      md: "text-3xl font-bold",
      sm: "text-2xl font-bold",
      xs: "text-xl font-bold",
      "2xs": "text-lg font-bold"
    }

    # The size per tag, when no size is given
    derive :default_size, from: :tag, values: {
      h1: :xl,
      h2: :lg,
      h3: :md,
      h4: :sm,
      h5: :xs,
      h6: :"2xs"
    }

    # Font sizes that grow with the screen
    toggle :responsive, per: :size, values: {
      "2xl": "text-4xl md:text-5xl lg:text-6xl",
      xl: "text-3xl md:text-4xl lg:text-5xl",
      lg: "text-2xl md:text-3xl lg:text-4xl",
      md: "text-xl md:text-2xl lg:text-3xl",
      sm: "text-lg md:text-xl lg:text-2xl",
      xs: "text-base md:text-lg lg:text-xl",
      "2xs": "text-sm md:text-base lg:text-lg"
    }

    # @param text [String, nil] the text. Without it the block is the content.
    # @param tag [Symbol] the heading level. Defaults to +:h2+. Valid values are +:h1+ to +:h6+.
    # @param color [Symbol] Defaults to +:default+, near-black, white in dark mode. +:none+ adds no color classes.
    # @param size [Symbol] Defaults to the size of the +tag+: +:xl+ for +:h1+, +:lg+ for +:h2+, +:md+ for +:h3+, +:sm+ for +:h4+, +:xs+ for +:h5+ and +:"2xs"+ for +:h6+. Valid values are +:"2xl"+, +:xl+, +:lg+, +:md+, +:sm+, +:xs+, +:"2xs"+ and +:none+, which adds no size classes.
    # @param responsive [Boolean] whether the font size grows with the screen. Defaults to +false+.
    # @param options [Hash] the HTML attributes of the heading. Without an +id+, the id is the parameterized text, numbered when an earlier heading on the page has it: +details+, +details-1+.
    def initialize(
      text = nil,
      tag: DEFAULT,
      color: DEFAULT,
      size: DEFAULT,
      responsive: false,
      **options
    )
      @text = text

      select_options(tag:)
      @tag = option_value(:tag)

      size = derived_value(:default_size) if size.nil? || size.equal?(DEFAULT)
      select_options(color:, size:, responsive:)
      @config = attributes_for(options)
    end

    def before_render
      @config[:id] ||= unique_id(strip_tags(text_or_content(text)).parameterize.presence || "#{FALLBACK_ID_PREFIX}-#{SecureRandom.hex(4)}")
      rendered_ids << @config[:id].to_s
    end

    def call
      content_tag tag, config do
        text_or_content(text)
      end
    end

    private

    attr_reader :tag, :config, :text

    # Numbers a repeated id, as GitHub does: +details+, +details-1+, +details-2+.
    def unique_id(id)
      return id unless rendered_ids.include?(id)

      (1..).lazy.map { "#{id}-#{_1}" }.find { !rendered_ids.include?(_1) }
    end

    # The ids of the headings rendered so far on the page. The page's view context
    # holds them, since its partials, layout and nested components all share it.
    def rendered_ids
      view = helpers
      view.instance_variable_get(:@gustwave_heading_ids) ||
        view.instance_variable_set(:@gustwave_heading_ids, Set.new)
    end
  end
end
