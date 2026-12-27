# frozen_string_literal: true

class Views::Errors::Forbidden < Views::Focused
  include Phlex::Rails::Helpers::Request

  # A `member_request` lets people ask to join the account they can't see.
  def initialize(resource, permission:, user:, member_request: nil)
    @resource = resource
    @permission = permission
    @user = user
    @member_request = member_request
  end

  def title = "You do not have permission to #{@permission} this #{@resource.model_name.human.downcase}"
  def subtitle = "You're trying to access this as #{@user.name} (#{@user.email})"
  def icon = "no-entry-badge"

  def view_template
    if @member_request
      render Components::RequestToJoin.new(@member_request.account)
    else
      a(href: request.referer || root_path, class: "btn self-start") { "← Go back" }
    end
  end
end
