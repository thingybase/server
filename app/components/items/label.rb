# frozen_string_literal: true

# A picture of an item's label, with its QR code, and a button that prints it. In the
# native apps the button sends it straight to the label printer.
class Components::Items::Label < Components::Base
  include Components::Shortcuts

  def initialize(item)
    @item = item
    @label = item.label
  end

  def view_template
    div(class: "flex flex-col gap-3") do
      a(href: label_path(@label), data: { shell: "push" }, aria_label: "Label sizes", class: "block rounded-box bg-base-200 p-5 transition-colors hover:bg-base-300/60") do
        # Paper, whatever the theme: the tape is white and the print is black.
        div(class: "mx-auto flex aspect-[62/22] w-full max-w-64 flex-row items-center gap-3 rounded-[3px] bg-white px-3 py-2 text-black ring-1 ring-black/10") do
          div(class: "min-w-0 flex-1") do
            div(class: "line-clamp-2 text-sm leading-tight font-semibold") { @item.name }
            div(class: "mt-0.5 font-mono text-[0.625rem] opacity-60") { @label.code }
          end
          raw safe(code_svg)
        end
      end

      div(class: "flex flex-row gap-2") do
        LinkButton(label_standard_path(@label, format: :pdf), :sm, data: { label_tape: LabelGenerator::TAPE, turbo: false }) { "Print label" }
        LinkButton(label_path(@label), :sm, :ghost, data: { shell: "push" }) { "Other sizes" }
      end
    end
  end

  private

  # The same address the printed label carries, so the picture scans too.
  def code_svg
    RQRCode::QRCode.new(label_scan_url(@label)).as_svg(
      module_size: 1, use_path: true, viewbox: true, standalone: true,
      svg_attributes: { class: "h-full w-auto shrink-0", role: "img", "aria-label": "QR code" }
    )
  end
end
