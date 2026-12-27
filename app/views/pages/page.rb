# frozen_string_literal: true

# Content between the header and footer. Other layouts for content build on this.
class Views::Pages::Page < Views::Base
  def initialize(page, body:)
    @page = page
    @body = body
  end

  def title = @page.data.fetch("title")
  def subtitle = @page.data.fetch("subtitle", nil)
  def icon = @page.data.fetch("icon", nil)

  def around_template
    render Views::Layouts::App.new(title: "#{title} · Thingybase") do
      super
    end
  end

  def view_template
    body_template
  end

  def title_template
    render Components::PageTitle.new(title:, subtitle:, icon:)
  end

  def body_template
    raw safe(@body)
  end
end
