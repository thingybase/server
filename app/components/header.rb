# frozen_string_literal: true

# Navigation across the top of pages outside of an account.
class Components::Header < Components::Base
  include Phlex::Rails::Helpers::Request

  register_value_helper :current_user

  def view_template
    header(class: "px-container py-2") do
      nav(class: "navbar bg-base-100", aria_label: "main navigation") do
        div(class: "flex-1") { link("Thingybase", root_path, class: "font-bold") }

        render Components::NavigationMenu.new(title: "Menu") do |menu|
          if current_user
            menu.item { link "Accounts", accounts_path }
            menu.item { link "Profile", user_path(current_user) }
            menu.item { link "Help", page_path("help") }
            menu.item { link "Sign out", session_path, data_turbo_method: :delete }
          else
            menu.item { link "Signup", new_session_path }
            menu.item { link "Help", page_path("help") }
            menu.item { link "Log in", launch_path }
          end
        end
      end
    end
  end

  def link(text, path, class: nil, **)
    active = path == request.path
    a(href: path, class: [ "menu-item", ("active" if active), grab(class:) ], aria_current: ("page" if active), **) { text }
  end
end
