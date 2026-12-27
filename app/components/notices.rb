# Messages from the last request.
class Components::Notices < Components::Base
  include Phlex::Rails::Helpers::Flash

  def view_template
    div(class: "alert", role: "status") { flash[:notice] } if flash[:notice]
    div(class: "alert alert-error", role: "alert") { flash[:alert] } if flash[:alert]
  end
end
