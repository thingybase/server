# Messages from the last request.
class Components::Notices < Components::Base
  include Phlex::Rails::Helpers::Flash

  def view_template
    div(class: "alert alert-soft", role: "status") { flash[:notice] } if flash[:notice]
    div(class: "alert alert-error alert-soft", role: "alert") { flash[:alert] } if flash[:alert]
  end
end
