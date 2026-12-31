# Layout for pages inside an account: sidebar, title, action buttons, then content.
# Views define `title`, and optionally `subtitle`, `icon`, `breadcrumb_template`, and
# `toolbar_template`.
class Views::Dashboard < Views::Base
  include Components::Shortcuts

  register_output_helper :local_time_ago

  attr_accessor :account, :current_user

  def title = @account.name
  def subtitle = nil
  def icon = nil

  # Name of the sidebar item to highlight.
  def navigation_key = "Items"

  def breadcrumb_template
  end

  # The page's buttons: `bar.primary`, `bar.action` and `bar.more`. See `Components::Toolbar`.
  def toolbar_template(bar)
  end

  # The container to light in the sidebar: the one on the page, or the one that holds it.
  def current_container
    case [ @item, @container ]
    in [ Item => item, _ ] if item.persisted? then item.container? ? item : item.parent
    in [ _, Item => container ] if container.persisted? then container
    else nil
    end
  end

  def around_template
    render Views::Layouts::Base.new(title:) do
      div(class: "flex flex-row") do
        render Components::Sidebar.new(account: @account, user: @current_user, current: navigation_key, container: current_container)

        div(class: "min-w-0 flex-1 pb-tabbar md:pb-0") do
          section(class: "mx-auto flex w-full max-w-4xl flex-col gap-6 px-5 py-6 md:px-10 md:py-10") do
            div(class: "flex flex-col gap-4 md:flex-row md:items-center md:justify-between") do
              title_template
              render Components::Toolbar.new(title: (title if title.is_a?(String))) { |bar| toolbar_template(bar) }
            end
            render Components::Notices.new

            super
          end
        end
      end
    end
  end

  def title_template
    div(class: "min-w-0 md:flex-1") do
      breadcrumb_template
      render Components::PageTitle.new(title:, subtitle:, icon:)
    end
  end
end
