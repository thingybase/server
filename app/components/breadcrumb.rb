class Components::Breadcrumb < Components::Base
  def view_template
    # A long trail scrolls sideways on a phone and never shows a scrollbar.
    div(class: "breadcrumbs mb-1 p-0 text-sm text-base-content/60 [scrollbar-width:none]") do
      ul do
        yield
      end
    end
  end

  def crumb(&)
    li(&)
  end
end
