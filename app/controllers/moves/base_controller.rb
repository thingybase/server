module Moves
  # Base for creating moving labels, either for a new item or one that already exists.
  class BaseController < AccountController
    before_action do
      @move = Move.find_resource(params[:move_id])
      @account = @move.account
      authorize @move, :show?
    end

    class New < Views::Dashboard
      attr_accessor :move, :containers

      def title = "New moving label"
      def subtitle = "Make a label for where you're going to move stuff"
      def icon = "dolly-cart"
      def navigation_key = "Moving"

      def view_template
        Tab class: "tabs-box" do |it|
          it.tab(new_move_movement_builder_path(@move)) { "New item" }
          it.tab(new_move_movement_path(@move)) { "Existing item" }
        end

        yield
      end
    end

    private
      def set_containers
        @containers = account_containers.path_options
      end
  end
end
