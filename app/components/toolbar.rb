# frozen_string_literal: true

# The buttons at the top of a page. In a browser they sit beside the title. The native apps
# draw them in their own bar instead, so each one says its name and its SF Symbol.
#
#   render Components::Toolbar.new(title: "Garage") do |bar|
#     bar.primary "Add items", new_item_child_path(@item)
#     bar.action "Edit", [ :edit, @item ], icon: "pencil"
#     bar.more "Delete", @item, icon: "trash", method: :delete, confirm: "Are you sure?"
#   end
class Components::Toolbar < Components::Base
  Button = Data.define(:text, :target, :icon, :present, :attributes)

  def initialize(title: nil)
    @title = title
    @primary = []
    @actions = []
    @more = []
    @scan = nil
  end

  # The main thing to do on the page. There's room for one.
  def primary(text, target, icon: "plus", **) = @primary << button(text, target, icon:, **)

  # Something else people do often.
  def action(...) = @actions << button(...)

  # Reads a label's QR code with the camera. Only the native apps on a phone or tablet can,
  # so the button waits in a template that `native.js` opens where there's a camera.
  def scan(target) = @scan = button("Scan", target, icon: "qrcode.viewfinder", present: nil, data: { scan: true })

  # Something people do rarely. These fold into a menu.
  def more(...) = @more << button(...)

  def view_template(&)
    vanish(&)

    div(class: [ "toolbar flex shrink-0 flex-row flex-wrap items-center gap-2", ("hidden" if @primary.empty? && @actions.empty? && @more.empty?) ]) do
      # What the native apps draw in their bar. The menu stays in the page.
      header(**Hyperkit::Attributes.header(title: @title, class: "contents")) do
        @primary.each { link(it, class: "btn btn-sm btn-primary md:btn-md md:order-last", item: true) }

        if @actions.any?
          div(class: "join") do
            @actions.each { link(it, class: "btn btn-sm join-item md:btn-md", item: true) }
          end
        end

        template(data: { scan: true }) { link(@scan, class: "hidden", item: true) } if @scan
      end

      menu_template if @more.any?
    end
  end

  private

  # `present` is how the native apps open the link. Links that change something say nothing.
  def button(text, target, icon: nil, present: "push", **attributes)
    present = nil if attributes[:method]
    Button.new(text:, target:, icon:, present:, attributes:)
  end

  def menu_template
    details(class: "dropdown md:dropdown-end") do
      summary(class: "btn btn-sm md:btn-md", aria_label: "More") { "More…" }
      ul(class: "menu dropdown-content z-10 mt-1 w-52 rounded-box border border-base-300 bg-base-100 p-1 shadow-lg shadow-black/5") do
        @more.each do |button|
          li { link(button, class: ("text-error" if button.attributes[:method] == :delete)) }
        end
      end
    end
  end

  # An `item` is a button in the native apps' bar, drawn as its symbol.
  def link(button, class: nil, item: false)
    attributes = { class: grab(class:), data_turbo_confirm: button.attributes[:confirm], **button.attributes.except(:confirm) }
    attributes = if item
      Hyperkit::Attributes.item(item: button.text.parameterize, icon: button.icon, label: button.text, present: button.present, **attributes)
    else
      Hyperkit::Attributes.link(present: button.present, **attributes)
    end

    link_to(button.target, **attributes) do
      plain "+ " if button.icon == "plus"
      plain button.text
    end
  end
end
