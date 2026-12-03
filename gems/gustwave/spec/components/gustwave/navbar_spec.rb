require "rails_helper"

RSpec.describe Gustwave::Navbar, type: :component do
  it_behaves_like "a component with configurable html attributes", selector: "nav"

  it "renders a nav element" do
    render_inline(described_class.new)
    expect(rendered_content).to have_selector("nav.bg-white")
  end

  context "with menu_id" do
    it "uses the given menu id" do
      render_inline(described_class.new(menu_id: "main-menu")) { |navbar| navbar.with_item_link("Home", href: "/") }
      expect(rendered_content).to have_selector("div[id='main-menu']")
    end

    it "generates a menu id starting with navbar-" do
      navbar = described_class.new
      render_inline(navbar) { |nav| nav.with_item_link("Home", href: "/") }
      expect(navbar.menu_id).to start_with("navbar-")
      expect(rendered_content).to have_selector("div[id='#{navbar.menu_id}']")
    end
  end

  context "without items" do
    before(:each) do
      render_inline(described_class.new) { |navbar| navbar.with_brand { "Brand" } }
    end

    it "renders no toggle" do
      expect(rendered_content).not_to have_selector("button[data-collapse-toggle]")
    end

    it "renders no menu" do
      expect(rendered_content).not_to have_selector("div.hidden.md\\:flex")
      expect(rendered_content).not_to have_selector("ul")
    end
  end

  context "with items" do
    before(:each) do
      render_inline(described_class.new(menu_id: "main-menu")) do |navbar|
        navbar.with_item_link("Home", href: "/")
      end
    end

    it "renders the toggle with data-collapse-toggle pointing to the menu" do
      expect(rendered_content).to have_selector("button[data-collapse-toggle='main-menu']")
    end

    it "renders the toggle with aria-controls pointing to the menu" do
      expect(rendered_content).to have_selector("button[aria-controls='main-menu'][aria-expanded='false']")
    end

    it "renders the toggle as a button" do
      expect(rendered_content).to have_selector("button[type='button']")
    end

    it "labels the toggle in English" do
      I18n.with_locale(:en) do
        render_inline(described_class.new(menu_id: "main-menu")) { |navbar| navbar.with_item_link("Home", href: "/") }
      end
      expect(rendered_content).to have_selector("button span.sr-only", text: "Open main menu", visible: :all)
    end

    it "labels the toggle in German" do
      I18n.with_locale(:de) do
        render_inline(described_class.new(menu_id: "main-menu")) { |navbar| navbar.with_item_link("Home", href: "/") }
      end
      expect(rendered_content).to have_selector("button span.sr-only", text: "Hauptmenü öffnen", visible: :all)
    end

    it "hides the icon from screen readers" do
      expect(rendered_content).to have_selector("button svg[aria-hidden='true']")
    end

    it "draws the bars icon" do
      expect(rendered_content).to have_selector("button svg.h-7.w-7[aria-hidden='true']")
    end

    it "composes the toggle's look, without the inline button's defaults" do
      expect(rendered_content).to have_selector("button.size-10.rounded-lg.text-gray-500")
      expect(rendered_content).not_to have_selector("button.text-gray-400")
      expect(rendered_content).not_to have_selector("button.rounded-xs")
    end
  end

  describe "#with_item_link" do
    it "renders a list item wrapping a link" do
      render_inline(described_class.new) { |navbar| navbar.with_item_link("Home", href: "/home") }
      expect(rendered_content).to have_selector("ul > li > a[href='/home']", text: "Home")
    end

    it "marks an active link as the current page" do
      render_inline(described_class.new) { |navbar| navbar.with_item_link("Home", href: "/", active: true) }
      expect(rendered_content).to have_selector("li > a[href='/'][aria-current='page']")
    end

    it "renders no aria-current on an inactive link" do
      render_inline(described_class.new) { |navbar| navbar.with_item_link("Home", href: "/") }
      expect(rendered_content).not_to have_selector("a[aria-current]")
    end
  end

  describe "#with_item_generic" do
    it "passes its attributes to the list item" do
      render_inline(described_class.new) do |navbar|
        navbar.with_item_generic(class: "md:hidden", id: "mobile-only") { "<span>Search</span>".html_safe }
      end
      expect(rendered_content).to have_selector("li.md\\:hidden#mobile-only > span", text: "Search")
    end
  end

  describe "#with_brand" do
    it "renders a div without href" do
      render_inline(described_class.new) { |navbar| navbar.with_brand { "Brand" } }
      expect(rendered_content).to have_selector("div.flex.items-center", text: "Brand")
      expect(rendered_content).not_to have_selector("a")
    end

    it "renders a link with href" do
      render_inline(described_class.new) { |navbar| navbar.with_brand(href: "/") { "Brand" } }
      expect(rendered_content).to have_selector("a[href='/'].flex.items-center", text: "Brand")
    end

    it "renders its block inside the link" do
      render_inline(described_class.new) { |navbar| navbar.with_brand(href: "/") { "Block brand" } }
      expect(rendered_content).to have_selector("a[href='/']", text: "Block brand")
    end

    it "composes the link from Gustwave::Link without its own styles" do
      render_inline(described_class.new) { |navbar| navbar.with_brand(href: "/") { "Brand" } }
      expect(rendered_content).to have_selector("a[href='/'].flex.items-center")
      expect(rendered_content).not_to have_selector("a.font-medium")
      expect(rendered_content).not_to have_selector("a[class*='underline']")
    end
  end

  describe "#with_actions" do
    it "hides the actions container on wide screens when it only holds the toggle" do
      render_inline(described_class.new) { |navbar| navbar.with_item_link("Home", href: "/") }
      expect(rendered_content).to have_selector("div.md\\:order-2.md\\:hidden button")
    end

    it "keeps the actions container on wide screens when it has actions" do
      render_inline(described_class.new) do |navbar|
        navbar.with_actions { "Action" }
        navbar.with_item_link("Home", href: "/")
      end
      expect(rendered_content).not_to have_selector("div.md\\:order-2.md\\:hidden")
    end

    it "renders the actions before the toggle inside the actions container" do
      render_inline(described_class.new(menu_id: "menu")) do |navbar|
        navbar.with_actions { "<button>Sign in</button>".html_safe }
        navbar.with_item_link("Home", href: "/")
      end

      expect(rendered_content).to have_selector("div.md\\:order-2 > button + button[data-collapse-toggle='menu']")
    end
  end

  describe "#with_menu_header" do
    it "renders the header in the menu before the list of items" do
      render_inline(described_class.new(menu_id: "menu")) do |navbar|
        navbar.with_menu_header { '<div class="mt-3" id="header">Search</div>'.html_safe }
        navbar.with_item_link("Home", href: "/")
      end

      expect(rendered_content).to have_selector("div#menu > div#header:first-child + ul li", text: "Home")
    end

    it "renders the menu and its toggle without a list when the navbar has only the header" do
      render_inline(described_class.new(menu_id: "menu")) do |navbar|
        navbar.with_menu_header { '<div id="header">Search</div>'.html_safe }
      end

      expect(rendered_content).to have_selector("div#menu > div#header")
      expect(rendered_content).to have_selector("button[data-collapse-toggle='menu']")
      expect(rendered_content).not_to have_selector("div#menu ul")
    end
  end

  context "with sticky" do
    it "adds the sticky classes to the root" do
      render_inline(described_class.new(sticky: true))
      expect(rendered_content).to have_selector("nav.fixed.w-full.z-20.top-0.start-0")
    end

    it "does not add the sticky classes by default" do
      render_inline(described_class.new)
      expect(rendered_content).not_to have_selector("nav.fixed")
    end
  end

  context "with solid" do
    it "adds the solid classes to the root" do
      render_inline(described_class.new(solid: true))
      expect(rendered_content).to have_selector("nav.bg-gray-50.dark\\:bg-gray-800")
    end

    it "adds the solid classes to the list" do
      render_inline(described_class.new(solid: true)) { |navbar| navbar.with_item_link("Home", href: "/") }
      expect(rendered_content).to have_selector("ul.p-0.border-0.md\\:bg-transparent")
    end
  end

  context "with sticky and solid" do
    it "adds the classes of both" do
      render_inline(described_class.new(sticky: true, solid: true))
      expect(rendered_content).to have_selector("nav.fixed.bg-gray-50")
    end
  end

  describe "container_options" do
    it "lets its classes win conflicts with the defaults" do
      render_inline(described_class.new(container_options: { class: "max-w-(--breakpoint-lg)" })) do |navbar|
        navbar.with_brand { "Brand" }
      end
      expect(rendered_content).to have_selector("div.max-w-\\(--breakpoint-lg\\)")
      expect(rendered_content).not_to have_selector("div.max-w-screen-xl")
    end
  end

  context "with collapse: :always" do
    before(:each) do
      render_inline(described_class.new(collapse: :always, menu_id: "menu")) do |navbar|
        navbar.with_item_link("Home", href: "/", active: true)
        navbar.with_item_link("About", href: "/about")
        navbar.with_item_mega_menu_toggle("Company")
      end
    end

    it "keeps the menu collapsed on wide screens" do
      classes = page.find("div#menu", visible: :all)[:class].split
      expect(classes).to include("hidden")
      expect(classes).not_to include(a_string_starting_with("md:"))
    end

    it "renders the list without the classes of a row" do
      expect(page.find("ul", visible: :all)[:class].split).not_to include(a_string_starting_with("md:"))
    end

    it "shows the toggle on wide screens, also without actions" do
      expect(rendered_content).to have_selector("button[data-collapse-toggle='menu']")
      expect(rendered_content).not_to have_selector("button[data-collapse-toggle='menu'].md\\:hidden")
      expect(rendered_content).not_to have_selector("div.md\\:hidden > button[data-collapse-toggle='menu']")
    end

    it "passes the collapse to its links" do
      expect(page.all("a", visible: :all).flat_map { _1[:class].split }).not_to include(a_string_starting_with("md:"))
      expect(rendered_content).to have_selector("a[href='/about'].dark\\:text-gray-400", visible: :all)
    end

    it "renders the mega menu toggle without the classes of a row" do
      toggle = page.find("button[aria-controls]:not([data-collapse-toggle='menu'])", visible: :all)
      expect(toggle[:class].split).not_to include(a_string_starting_with("md:"))
    end
  end

  context "with collapse: :always and solid" do
    it "keeps the list's background on wide screens" do
      render_inline(described_class.new(collapse: :always, solid: true)) { |navbar| navbar.with_item_link("Home", href: "/") }
      expect(rendered_content).to have_selector("ul.p-0.border-0.bg-gray-50", visible: :all)
      expect(rendered_content).not_to have_selector("ul.md\\:bg-transparent", visible: :all)
    end
  end

  context "with a mega menu" do
    before(:each) do
      render_inline(described_class.new(mega_menu_id: "mega")) do |navbar|
        navbar.with_item_link("Home", href: "/")
        navbar.with_item_mega_menu_toggle("Company")
        navbar.with_mega_menu { '<ul id="columns"><li>Online Stores</li></ul>'.html_safe }
      end
    end

    it "renders the panel after the container, inside the nav" do
      expect(rendered_content).to have_selector("nav > div.max-w-screen-xl + div#mega.hidden ul#columns", visible: :all)
    end

    it "wraps the block in a container that lines it up with the navbar" do
      expect(rendered_content).to have_selector("div#mega > div.max-w-screen-xl.mx-auto > ul#columns", visible: :all)
    end

    it "wires the toggle item to the panel" do
      expect(rendered_content).to have_selector("li > button[type='button'][data-collapse-toggle='mega'][aria-controls='mega'][aria-expanded='false']", text: "Company")
    end

    it "draws a chevron after the toggle's text, hidden from screen readers" do
      expect(rendered_content).to have_selector("button[data-collapse-toggle='mega'] svg.h-2\\.5.w-2\\.5[aria-hidden='true']")
    end
  end

  describe "mega_menu_id" do
    it "generates an id starting with navbar-mega-menu-" do
      navbar = described_class.new
      render_inline(navbar) do |nav|
        nav.with_item_mega_menu_toggle("Company")
        nav.with_mega_menu { "Panel" }
      end
      expect(navbar.mega_menu_id).to start_with("navbar-mega-menu-")
      expect(rendered_content).to have_selector("div[id='#{navbar.mega_menu_id}']", visible: :all)
      expect(rendered_content).to have_selector("button[data-collapse-toggle='#{navbar.mega_menu_id}']")
    end

    it "renders no panel without the mega menu slot" do
      navbar = described_class.new(mega_menu_id: "mega")
      render_inline(navbar) { |nav| nav.with_item_link("Home", href: "/") }
      expect(rendered_content).not_to have_selector("#mega", visible: :all)
    end
  end

  describe "mega_menu_container_options" do
    it "lets its classes win conflicts with the defaults" do
      render_inline(described_class.new(mega_menu_container_options: { class: "grid sm:grid-cols-2 px-2" })) do |navbar|
        navbar.with_mega_menu { "Panel" }
      end
      expect(rendered_content).to have_selector("div.grid.sm\\:grid-cols-2.px-2", visible: :all)
      expect(rendered_content).not_to have_selector("div.px-4", visible: :all)
    end
  end

  describe "menu_options" do
    it "lets its classes win conflicts with the defaults" do
      render_inline(described_class.new(menu_id: "menu", menu_options: { class: "md:ms-auto md:me-8" })) do |navbar|
        navbar.with_item_link("Home", href: "/")
      end
      expect(rendered_content).to have_selector("div[id='menu'].md\\:ms-auto.md\\:me-8")
    end

    it "keeps the menu id, which the toggle controls" do
      render_inline(described_class.new(menu_id: "menu", menu_options: { id: "other" })) do |navbar|
        navbar.with_item_link("Home", href: "/")
      end
      expect(rendered_content).to have_selector("div[id='menu']")
      expect(rendered_content).not_to have_selector("div[id='other']")
    end
  end

  describe "list_options" do
    it "lets its classes win conflicts with the defaults" do
      render_inline(described_class.new(list_options: { class: "p-0 border-0 bg-transparent" })) do |navbar|
        navbar.with_item_link("Home", href: "/")
      end
      expect(rendered_content).to have_selector("ul.p-0.border-0.bg-transparent")
      expect(rendered_content).not_to have_selector("ul.p-4")
      expect(rendered_content).not_to have_selector("ul.border")
      expect(rendered_content).not_to have_selector("ul.bg-gray-50")
    end
  end

  describe "#with_item_dropdown" do
    it "renders a list item wrapping the dropdown's trigger, with the item button's classes" do
      render_inline(described_class.new) { |navbar| navbar.with_item_dropdown("Account") { |dropdown| dropdown.with_menu_list { |menu| menu.with_item_link("Settings", href: "/s") } } }
      expect(rendered_content).to have_selector("ul > li > button.py-2.px-3.rounded-sm.text-gray-900", text: "Account", visible: :all)
    end

    it "gives the trigger the responsive classes of the default collapse" do
      render_inline(described_class.new) { |navbar| navbar.with_item_dropdown("Account") { |dropdown| dropdown.with_menu_list { |menu| menu.with_item_link("Settings", href: "/s") } } }
      expect(rendered_content).to have_selector("button.md\\:p-0.md\\:w-auto", visible: :all)
    end

    it "lets the caller's classes win conflicts with the item button's classes" do
      render_inline(described_class.new) do |navbar|
        navbar.with_item_dropdown("Account", class: "text-gray-700 md:p-2") { |dropdown| dropdown.with_menu_list { |menu| menu.with_item_link("Settings", href: "/s") } }
      end
      expect(rendered_content).to have_selector("button.text-gray-700.md\\:p-2", visible: :all)
      expect(rendered_content).not_to have_selector("button.text-gray-900", visible: :all)
      expect(rendered_content).not_to have_selector("button.md\\:p-0", visible: :all)
    end

    it "passes the Dropdown's keywords to the trigger" do
      render_inline(described_class.new) do |navbar|
        navbar.with_item_dropdown("Account", placement: :right) { |dropdown| dropdown.with_menu_list { |menu| menu.with_item_link("Settings", href: "/s") } }
      end
      expect(rendered_content).to have_selector("button[data-dropdown-placement='right']", visible: :all)
    end

    it "renders the block's dropdown menu, wired to the trigger" do
      render_inline(described_class.new) do |navbar|
        navbar.with_item_dropdown("Account", menu_id: "account-menu") { |dropdown| dropdown.with_menu_list { |menu| menu.with_item_link("Settings", href: "/s") } }
      end
      expect(rendered_content).to have_selector("button[aria-controls='account-menu']", visible: :all)
      expect(rendered_content).to have_selector("#account-menu a[href='/s']", text: "Settings", visible: :all)
    end

    it "drops the md: classes of the trigger with collapse: :always" do
      render_inline(described_class.new(collapse: :always)) do |navbar|
        navbar.with_item_dropdown("Account") { |dropdown| dropdown.with_menu_list { |menu| menu.with_item_link("Settings", href: "/s") } }
      end
      classes = page.find("ul > li > button", visible: :all)[:class].split
      expect(classes).to include("px-3", "rounded-sm", "text-gray-900")
      expect(classes).not_to include(a_string_starting_with("md:"))
    end
  end

  describe "mega menu toggle ids" do
    it "gives the first toggle the navbar's toggle id, which labels the panel" do
      navbar = described_class.new(mega_menu_id: "mega")
      render_inline(navbar) do |nav|
        nav.with_item_mega_menu_toggle("Company")
        nav.with_mega_menu { "Panel" }
      end
      expect(navbar.mega_menu_toggle_id).to eq("mega-toggle")
      expect(rendered_content).to have_selector("button#mega-toggle[data-collapse-toggle='mega']", text: "Company", visible: :all)
    end

    it "numbers each later toggle" do
      render_inline(described_class.new(mega_menu_id: "mega")) do |nav|
        nav.with_item_mega_menu_toggle("Company")
        nav.with_item_mega_menu_toggle("Products")
        nav.with_item_mega_menu_toggle("Support")
        nav.with_mega_menu { "Panel" }
      end
      expect(rendered_content).to have_selector("button#mega-toggle-2", text: "Products", visible: :all)
      expect(rendered_content).to have_selector("button#mega-toggle-3", text: "Support", visible: :all)
    end

    it "keeps the navbar's id over the caller's id" do
      render_inline(described_class.new(mega_menu_id: "mega")) do |nav|
        nav.with_item_mega_menu_toggle("Company", id: "custom-toggle")
        nav.with_mega_menu { "Panel" }
      end
      expect(rendered_content).to have_selector("button#mega-toggle", text: "Company", visible: :all)
      expect(rendered_content).not_to have_selector("#custom-toggle", visible: :all)
    end

    it "labels the mega menu panel with the first toggle" do
      render_inline(described_class.new(mega_menu_id: "mega")) do |nav|
        nav.with_item_mega_menu_toggle("Company")
        nav.with_item_mega_menu_toggle("Products")
        nav.with_mega_menu { "Panel" }
      end
      expect(rendered_content).to have_selector("div#mega[aria-labelledby='mega-toggle']", visible: :all)
    end

    it "keeps the gap for the chevron and the item button's classes on the toggle" do
      render_inline(described_class.new(mega_menu_id: "mega")) do |nav|
        nav.with_item_mega_menu_toggle("Company")
        nav.with_mega_menu { "Panel" }
      end
      expect(rendered_content).to have_selector("button#mega-toggle.gap-2\\.5.py-2.px-3.rounded-sm.text-gray-900", visible: :all)
    end
  end
end
