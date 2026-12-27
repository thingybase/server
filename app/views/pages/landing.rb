# frozen_string_literal: true

# The homepage, which doesn't have a header.
class Views::Pages::Landing < Views::Pages::Page
  def around_template
    render Views::Layouts::Base.new(title: "#{title} · Thingybase") do
      view_template
      render Components::Footer.new
    end
  end
end
