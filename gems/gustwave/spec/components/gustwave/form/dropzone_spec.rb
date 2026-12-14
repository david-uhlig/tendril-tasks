# frozen_string_literal: true

require "rails_helper"

RSpec.describe Gustwave::Form::Dropzone, type: :component do
  it_behaves_like "a bound control defaulting to the error state",
                  slot: :dropzone, error_look: "div.bg-red-50"

  # Flowbite's "Dropzone" example, the box around the input
  flowbite_box = "flex flex-col items-center justify-center w-full h-64 border-2 border-gray-300 border-dashed " \
                 "rounded-lg cursor-pointer bg-gray-50 hover:bg-gray-100 dark:bg-gray-700 dark:border-gray-600 " \
                 "dark:hover:border-gray-500 dark:hover:bg-gray-600"

  def wrapper
    page.find("div[data-controller='gustwave--dropzone']")
  end

  def wrapper_classes
    class_set(wrapper[:class])
  end

  def file_input
    page.find("input[type='file']")
  end

  def file_input_classes
    class_set(file_input[:class])
  end

  # The body is the first child of the box
  def body
    wrapper.find(:xpath, "./div[1]")
  end

  describe "classes" do
    it "carries Flowbite's box classes, with the relative positioning of the input" do
      render_inline(described_class.new)

      expect(wrapper_classes).to include(*class_set(flowbite_box))
      expect(wrapper_classes).to include("relative")
    end

    it "takes the caller's classes for the box in wrapper_options:, and the input's in its options" do
      render_inline(described_class.new(wrapper_options: { class: "h-48" }, class: "mx-4"))

      expect(wrapper_classes).to include("h-48")
      expect(wrapper_classes).not_to include("h-64")
      expect(file_input_classes).to include("mx-4", "opacity-0")
      expect(file_input_classes).not_to include("h-48")
    end

    it "takes the disabled look: a not-allowed cursor and the disabled fill, not the pointer" do
      render_inline(described_class.new(disabled: true))

      expect(file_input[:disabled]).to be_present
      expect(wrapper_classes).to include("cursor-not-allowed", "bg-gray-100", "hover:bg-gray-100")
      expect(wrapper_classes).not_to include("cursor-pointer", "bg-gray-50")
    end

    it "carries the green and red colors of the success and error states on the box" do
      render_inline(described_class.new(validation: :success))
      expect(wrapper_classes).to include("bg-green-50", "border-green-500", "hover:bg-green-100")
      expect(wrapper_classes).not_to include("bg-gray-50", "border-gray-300")

      render_inline(described_class.new(validation: :error))
      expect(wrapper_classes).to include("bg-red-50", "border-red-500", "hover:bg-red-100")
      expect(wrapper_classes).not_to include("bg-gray-50", "border-gray-300")
    end
  end

  describe "the Stimulus wiring" do
    it "connects the box to the drag controller with its three drag actions" do
      render_inline(described_class.new)

      expect(wrapper["data-controller"]).to eq("gustwave--dropzone")
      expect(class_set(wrapper["data-action"])).to include(
        "dragenter->gustwave--dropzone#dragEnter",
        "dragleave->gustwave--dropzone#dragLeave",
        "drop->gustwave--dropzone#drop"
      )
    end

    it "marks the input as the controller's input, with its change action" do
      render_inline(described_class.new)

      expect(file_input["data-gustwave--dropzone-target"]).to eq("input")
      expect(class_set(file_input["data-action"])).to include("change->gustwave--dropzone#showFiles")
    end

    it "keeps the caller's data-action on the box and on the input" do
      render_inline(described_class.new(wrapper_options: { data: { action: "click->app#open" } }, data: { action: "focus->app#focus" }))

      expect(class_set(wrapper["data-action"])).to include("click->app#open", "drop->gustwave--dropzone#drop")
      expect(class_set(file_input["data-action"])).to include("focus->app#focus", "change->gustwave--dropzone#showFiles")
    end

    it "renders an empty files paragraph the controller fills, announced politely" do
      render_inline(described_class.new)

      files = page.find("p[data-gustwave--dropzone-target='files']")
      expect(files[:"aria-live"]).to eq("polite")
      expect(files.text).to be_empty
      expect(files[:class]).to include("mt-2", "text-sm")
    end
  end

  describe "the input" do
    it "covers the box with a transparent file input" do
      render_inline(described_class.new)

      expect(file_input[:type]).to eq("file")
      expect(file_input_classes).to include("absolute", "inset-0", "opacity-0")
    end

    it "takes its ID from the caller and describes itself with the body" do
      render_inline(described_class.new(id: "uploads"))

      expect(file_input[:id]).to eq("uploads")
      expect(body[:id]).to eq("uploads_description")
      expect(file_input["aria-describedby"]).to eq("uploads_description")
    end

    it "describes itself with a generated body ID without an ID" do
      render_inline(described_class.new)

      expect(body[:id]).to start_with("dropzone-description-")
      expect(file_input["aria-describedby"]).to eq(body[:id])
    end

    it "keeps the caller's aria-describedby before the body's ID" do
      render_inline(described_class.new(aria: { describedby: "hint" }))

      expect(file_input["aria-describedby"]).to eq("hint #{body[:id]}")
    end

    it "lets the caller's aria-invalid win over the error state" do
      render_inline(described_class.new(validation: :error, aria: { invalid: false }))

      expect(file_input["aria-invalid"]).to eq("false")
    end

    it "sets aria-invalid in the error state only" do
      render_inline(described_class.new(validation: :error))
      expect(file_input["aria-invalid"]).to eq("true")

      render_inline(described_class.new(validation: :success))
      expect(file_input["aria-invalid"]).to be_nil
    end

    it "raises for an attribute without a form" do
      expect { described_class.new(:attachments) }.to raise_error(ArgumentError, /Gustwave::Form::Dropzone needs `form:`/)
    end
  end

  describe "the body" do
    it "renders the default icon as an svg, sized like the visuals of Gustwave::Form::Input" do
      render_inline(described_class.new)

      svg = body.find("svg")
      expect(class_set(svg[:class])).to include("w-8", "h-8", "mb-4")
    end

    it "renders no icon with icon: nil" do
      render_inline(described_class.new(icon: nil))

      expect(page).to have_no_css("svg")
    end

    it "replaces the default icon with one set in the block" do
      render_inline(described_class.new(icon: nil)) do |dropzone|
        dropzone.with_visual_icon(:upload)
      end

      expect(page).to have_css("svg")
      upload_paths = render_inline(Gustwave::Icon.new(:upload, theme: :outline)).css("path").map { |path| path["d"] }
      expect(page.all("svg path").map { |path| path[:d] }).to eq(upload_paths)
    end

    it "renders the prompt with its emphasized text" do
      render_inline(described_class.new)

      prompt = body.find("p", text: "or drag and drop")
      expect(prompt).to have_css("strong", text: "Click to upload")
    end

    it "renders the block below the prompt" do
      render_inline(described_class.new) do
        '<p class="hint">PDF or PNG, up to 10 MB</p>'.html_safe
      end

      expect(body).to have_css("p.hint", text: "PDF or PNG, up to 10 MB")
      html = body.native.to_html
      expect(html.index("or drag and drop")).to be < html.index("PDF or PNG")
    end

    it "takes the caller's classes for the prompt, in prompt_options:" do
      render_inline(described_class.new(prompt_options: { class: "text-base" }))

      expect(class_set(body.find("p", text: "or drag and drop")[:class])).to include("text-base", "mb-2")
    end
  end

  describe "without a form" do
    it "turns direct_upload: true into Active Storage's direct upload URL, and keeps the controller's target" do
      render_inline(described_class.new(name: "files", direct_upload: true))

      expect(file_input["data-direct-upload-url"]).to end_with("/rails/active_storage/direct_uploads")
      expect(file_input[:direct_upload]).to be_nil
      expect(file_input["data-gustwave--dropzone-target"]).to eq("input")
    end

    it "adds neither the URL nor a direct_upload attribute for direct_upload: false" do
      render_inline(described_class.new(name: "files", direct_upload: false))

      expect(file_input[:"data-direct-upload-url"]).to be_nil
      expect(file_input[:direct_upload]).to be_nil
    end
  end

  describe "bound" do
    it "names a multiple input as a list and marks the form as multipart" do
      form = form_builder
      expect(form.multipart?).to be_falsey

      render_inline(described_class.new(:attachments, form:, multiple: true))

      expect(file_input[:name]).to eq("task[attachments][]")
      expect(file_input[:multiple]).to be_present
      expect(form.multipart?).to be(true)
    end

    it "takes the body's ID from the input's ID" do
      render_inline(described_class.new(:title, form: form_builder))

      expect(file_input[:id]).to eq("task_title")
      expect(body[:id]).to eq("task_title_description")
    end

    it "keeps the caller's own ID and name" do
      render_inline(described_class.new(:title, form: form_builder, id: "my-file", name: "my[file]"))

      expect(file_input[:id]).to eq("my-file")
      expect(file_input[:name]).to eq("my[file]")
      expect(body[:id]).to eq("my-file_description")
    end

    it "passes direct_upload on as Rails' file_field does" do
      render_inline(described_class.new(:title, form: form_builder, direct_upload: true))

      expect(file_input["data-direct-upload-url"]).to be_present
    end
  end

  describe "in a field" do
    def render_in_field(**options, &block)
      render_inline(Gustwave::Form::Field.new(:title, form: form_builder, **options)) do |field|
        field.with_control_dropzone
        block&.call(field)
      end
    end

    it "lists the helper text before the body, and the label is for the input" do
      render_in_field(helper_text: "Help")

      expect(file_input["aria-describedby"]).to eq("task_title_helper_text #{body[:id]}")
      expect(page.find("label")[:for]).to eq("task_title")
    end
  end

  describe "#apply_slot_context" do
    it "takes the ID of an unbound dropzone from the context, and its body follows it" do
      component = described_class.new
      component.apply_slot_context(id: "from-field")
      render_inline(component)

      expect(file_input[:id]).to eq("from-field")
      expect(body[:id]).to eq("from-field_description")
    end
  end
end
