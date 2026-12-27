# Helpers for the content in `app/content/pages`.
module PagesHelper
  def title(title, subtitle: nil, icon: nil)
    render Components::PageTitle.new(title:, subtitle:, icon:)
  end

  def background_image_style(url: current_page.data.fetch("image_url"))
    "background-image: url(#{url}); background-position: center center; background-size: cover; background-attachment: fixed;"
  end

  def page_card(page)
    render Components::Card::Page.new(page:)
  end
end
