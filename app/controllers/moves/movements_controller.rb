module Moves
  # Creates moving labels for items that already exist.
  class MovementsController < BaseController
    before_action only: %i[new create] do
      set_containers
      @items = policy_scope(@account.items).where.not(id: @move.items).path_options
      @movement = Movement.new(move: @move, account: @account, user: current_user)
      authorize @movement
    end

    class New < BaseController::New
      attr_accessor :movement, :items

      def view_template
        super do
          render ::MovementsController::Form.new(@movement, items: @items, containers: @containers)
        end
      end
    end

    # The move lists its movements.
    def index
      skip_policy_scope
      redirect_to @move
    end

    def create
      if save ::MovementsController::Form.new(@movement, items: @items, containers: @containers)
        redirect_to @movement, notice: "Moving label created"
      else
        unprocessable New
      end
    end
  end
end
