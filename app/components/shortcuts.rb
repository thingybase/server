# Shorter ways to render components, for views.
module Components::Shortcuts
  def LinkButton(url, *modifiers, class: nil, **, &)
    a(href: url, class: [ "btn", *modifiers.map { "btn-#{it}" }, grab(class:) ], **, &)
  end

  def Menu(...) = render(Components::Menu.new(...))
  def DataView(...) = render(Components::DataView.new(...))
  def Breadcrumb(...) = render(Components::Breadcrumb.new(...))
  def Tab(...) = render(Components::Tab.new(...))
end
