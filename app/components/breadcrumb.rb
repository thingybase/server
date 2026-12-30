class Components::Breadcrumb < Components::Base
  def view_template
    div(class: "breadcrumbs mb-1 p-0 text-sm text-base-content/60") do
      ul do
        yield
      end
    end
  end

  def crumb(&)
    li(&)
  end
end
