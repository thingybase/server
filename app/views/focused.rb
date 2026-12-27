# Layout for pages outside of an account that have one job, like picking an account or
# answering an invitation. Views define `title`, and optionally `subtitle` and `icon`.
class Views::Focused < Views::Base
  include Components::Account::Layout::Aliases

  attr_accessor :current_user

  def subtitle = nil
  def icon = nil

  def around_template
    render Views::Layouts::Base.new(title:) do
      render partial("partials/header")

      section(class: "container-lg") do
        render Components::PageTitle.new(title:, subtitle:, icon:)
        render Components::Notices.new
        super
      end
    end
  end
end
