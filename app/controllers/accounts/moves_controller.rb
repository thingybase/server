module Accounts
  # Starts an account's move. There's only one at a time.
  class MovesController < BaseController
    before_action only: %i[new create] do
      if @account.move
        redirect_to @account.move
      else
        @move = Move.new(account: @account, user: current_user)
        authorize @move, :create?
      end
    end

    class Form < DataForm
      def view_template
        Submit { "Start the move →" }
      end
    end

    class New < Views::Dashboard
      attr_accessor :move

      def title = "Start a new move"
      def subtitle = "Track stuff as it's packed, moved, and unpacked into a new place"
      def icon = "dolly-cart"
      def navigation_key = "Moving"

      def view_template
        div(class: "prose") do
          p { "Congrats on the move! There's a lot of work ahead of you, but Thingybase will make it less stressful to keep track of what you pack so you can keep tabs on it during the move and know what's in your box when you're unpacking on the other side." }
        end

        render Form.new(@move)
      end
    end

    def show
      redirect_to @account.move || new_account_move_url(@account)
    end

    def create
      if @move.save
        redirect_to @move, notice: "Move started"
      else
        unprocessable New
      end
    end
  end
end
