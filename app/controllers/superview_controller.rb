# Base for controllers that render Phlex views nested in the controller, like
# `ItemsController::Show`. Superview assigns the controller's instance variables to the
# view's `attr_accessor`s, and Superform handles the form params.
class SuperviewController < ApplicationController
  layout false

  include Superview::Actions
  include Superform::Rails::StrongParameters

  protected
    # Renders a form again after it fails to save.
    def unprocessable(view)
      render component(view), status: :unprocessable_content
    end
end
