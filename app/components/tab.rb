class Components::Tab < Components::Base
  include Phlex::Rails::Helpers::Request

  def initialize(path: nil, **attributes)
    @path = path
    @attributes = attributes
  end

  def view_template
    ul(class: ["tabs", @attributes[:class]]) do
      yield
    end
  end

  def tab(path, **attributes, &content)
    active_class = "tab-active" if path == active_path

    li(class: ["tab", active_class, attributes.delete(:class)], **attributes) do
      link_to(path, data_turbo_action: "replace", &content)
    end
  end

  def active_path
    @path || request.path
  end
end
