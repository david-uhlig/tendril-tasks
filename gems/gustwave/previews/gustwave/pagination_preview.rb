module Gustwave
  class PaginationPreview < ViewComponent::Preview
    # Page links with previous and next text, in the small and the large size.
    # http://localhost:3030/rails/view_components/gustwave/pagination/default
    def default
      render_with_template
    end

    # Chevrons in place of the previous and next text, in the small and the large size.
    # http://localhost:3030/rails/view_components/gustwave/pagination/icons
    def icons
      render_with_template
    end

    # http://localhost:3030/rails/view_components/gustwave/pagination/first_page
    def first_page
      render Gustwave::Pagination.new do |pagination|
        pagination.with_page("1", href: "#", active: true)
        pagination.with_page("2", href: "#")
        pagination.with_page("3", href: "#")
        pagination.with_next_page(href: "#")
      end
    end

    # http://localhost:3030/rails/view_components/gustwave/pagination/previous_next
    def previous_next
      render_with_template
    end

    # http://localhost:3030/rails/view_components/gustwave/pagination/previous_next_icons
    def previous_next_icons
      render_with_template
    end

    # http://localhost:3030/rails/view_components/gustwave/pagination/custom_icon
    def custom_icon
      render_with_template
    end

    # http://localhost:3030/rails/view_components/gustwave/pagination/table_data
    def table_data
      render_with_template
    end

    # http://localhost:3030/rails/view_components/gustwave/pagination/table_data_icons
    def table_data_icons
      render_with_template
    end
  end
end
