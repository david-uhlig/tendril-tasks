module Gustwave
  class CollapsePreview < ViewComponent::Preview
    # A text button with a chevron that shows and hides a pair of time fields, for the start and the end of a time
    # range. The button is a component, so it renders right before the collapse with +trigger_options+. The grid of
    # the two fields is on a div inside the collapse: a display class on the collapse itself would replace its
    # +hidden+ class, so the fields would show on load.
    def time_range
      render_with_template
    end
  end
end
