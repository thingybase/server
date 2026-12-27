module Movements
  # Where the QR code on a moving label goes.
  class ScansController < AccountController
    def show
      @movement = Movement.find_resource(params[:movement_id])
      @account = @movement.account
      authorize @movement
      redirect_to @movement
    end
  end
end
