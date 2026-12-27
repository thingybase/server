module Items
  # Creates a moving label for an item.
  class MovementsController < BaseController
    before_action do
      if @item.movement
        redirect_to @item.movement
      elsif @account.move.nil?
        redirect_to new_account_move_url(@account), alert: "Start a move first"
      end
    end

    before_action do
      @containers = account_containers.path_options
      @movement = Movement.new(move: @account.move, account: @account, user: current_user, origin: @item, destination: @item.parent)
      authorize @movement
    end

    class Form < DataForm
      def initialize(movement, containers:, **)
        super(movement, **)
        @containers = containers
      end

      def view_template
        SelectField :destination_id, @containers, label: "Destination", hint: "Where will it be moved?"
        Submit { "Create moving label" }
      end
    end

    class New < Views::Dashboard
      attr_accessor :item, :movement, :containers

      def title = "Move #{@item.name}"
      def subtitle = "Choose where you'd like to move #{@item.name}"
      def icon = "dolly-cart"

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@item) { "Move" }
      end

      def view_template
        render Form.new(@movement, containers: @containers)
      end
    end

    def create
      if save Form.new(@movement, containers: @containers)
        redirect_to @movement, notice: "Moving label created"
      else
        unprocessable New
      end
    end
  end
end
