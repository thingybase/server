# Picture of a label before it's printed.
class Components::LabelPreview < Components::Base
  def initialize(src, alt:)
    @src = src
    @alt = alt
  end

  def view_template
    div(class: "bg-neutral-500 p-8 rounded w-full min-h-96") do
      img(src: @src, alt: @alt, class: "mx-auto")
    end
  end
end
