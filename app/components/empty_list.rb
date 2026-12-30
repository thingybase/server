class Components::EmptyList < Components::Base
  def view_template(&content)
    div(class: "flex flex-col items-start gap-2 rounded-box border border-dashed border-base-300 px-6 py-10", &content)
  end

  def title(&)
    h2(class: "text-lg font-semibold", &)
  end

  def message(&)
    p(class: "max-w-prose text-base-content/60", &)
  end

  def action(url, &)
    a(href: url, class: "btn btn-primary mt-2", &)
  end
end
