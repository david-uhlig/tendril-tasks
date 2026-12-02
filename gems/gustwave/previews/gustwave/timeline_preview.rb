module Gustwave
  class TimelinePreview < ViewComponent::Preview
    def default
      render_with_template
    end

    def with_icons
      render_with_template
    end

    def horizontal
      render_with_template
    end

    # A composition: image markers, with a Gustwave::Card as block content.
    def activity_log
      render_with_template
    end

    # A composition without a timeline: events grouped under their date, each a
    # linked row with an avatar and its visibility.
    def grouped
      render_with_template
    end
  end
end
