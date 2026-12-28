module Moves
  # Adds an item and its moving label at the same time.
  class MovementBuildersController < BaseController
    before_action :set_containers

    before_action do
      @movement_builder = MovementBuilder.new(move: @move, account: @account, user: current_user)
      authorize @movement_builder
    end

    before_action :require_room_for_items

    class Form < DataForm
      def initialize(movement_builder, containers:, **)
        super(movement_builder, **)
        @containers = containers
      end

      def view_template
        TextField :name, label: "Item", hint: "What is being moved?"
        SelectField :destination_id, @containers, label: "Destination", hint: "Where will it be moved?"
        Submit { "Create moving label" }
      end
    end

    class New < BaseController::New
      attr_accessor :movement_builder

      def view_template
        super do
          render Form.new(@movement_builder, containers: @containers)
        end
      end
    end

    # Keeps the tabs, because items that already exist can still have labels.
    class ItemLimit < BaseController::New
      def view_template
        super do
          render Components::Items::LimitReached.new(@account)
        end
      end
    end

    def create
      if save Form.new(@movement_builder, containers: @containers)
        redirect_to @movement_builder.movement, notice: "Moving label created"
      else
        unprocessable New
      end
    end

    protected
      def item_limit_view = ItemLimit
  end
end
