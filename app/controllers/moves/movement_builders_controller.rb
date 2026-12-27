module Moves
  # Adds an item and its moving label at the same time.
  class MovementBuildersController < BaseController
    before_action :set_containers

    before_action do
      @movement_builder = MovementBuilder.new(move: @move, account: @account, user: current_user)
      authorize @movement_builder
    end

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

    def create
      if save Form.new(@movement_builder, containers: @containers)
        redirect_to @movement_builder.movement, notice: "Moving label created"
      else
        unprocessable New
      end
    end
  end
end
