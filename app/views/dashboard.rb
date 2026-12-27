# Layout for pages inside an account: sidebar, title, action buttons, then content.
# Views define `title`, and optionally `subtitle`, `icon`, `breadcrumb_template`, and
# `action_template`.
class Views::Dashboard < Views::Base
  include Components::Account::Layout::Aliases
  include Phlex::Rails::Helpers::Flash

  attr_accessor :account, :current_user

  def title = @account.name
  def subtitle = nil
  def icon = nil

  # Name of the sidebar item to highlight.
  def navigation_key = "Items"

  def breadcrumb_template
  end

  def action_template
  end

  def around_template
    render Views::Layouts::Base.new(title:) do
      div(class: "flex flex-row") do
        render Components::Sidebar.new(account: @account, user: @current_user, current: navigation_key)

        div(class: "m-4 flex flex-col w-full") do
          section(class: "flex flex-col gap-4 p-4 md:gap-8 md:p-8") do
            title_template
            div(class: "flex flex-row flex-wrap gap-2 empty:hidden") { action_template }
            div(class: "alert", role: "status") { flash[:notice] } if flash[:notice]

            super
          end

          footer(class: "my-6 mx-auto sm:hidden text-center") do
            a(href: account_path(@account), class: "btn btn-ghost") { "Manage #{@account.name}" }
          end
        end
      end
    end
  end

  def title_template
    div do
      breadcrumb_template
      render Components::PageTitle.new(title:, subtitle:, icon:)
    end
  end
end
