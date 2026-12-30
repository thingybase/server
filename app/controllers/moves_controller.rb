class MovesController < AccountController
  before_action do
    @move = Move.find_resource(params[:id])
    @account = @move.account
    authorize @move
  end

  class View < Views::Dashboard
    attr_accessor :move

    def title = "Moving"
    def subtitle = "Track stuff as it's packed, moved, and unpacked into a new place"
    def icon = "dolly-cart"
    def navigation_key = "Moving"
  end

  class Show < View
    register_value_helper :policy

    attr_accessor :movements

    def toolbar_template(bar)
      bar.primary "Create moving label", new_move_movement_builder_path(@move)
      bar.action "Edit", [ :edit, @move ], icon: "pencil" if policy(@move).edit?
      bar.more "Delete move", @move, icon: "trash", method: :delete, confirm: "Delete this move and its moving labels? Your items won't be deleted." if policy(@move).destroy?
    end

    def view_template
      if @movements.empty?
        empty_template
      else
        div { @movements.each { movement_template(it) } }
      end
    end

    def empty_template
      render Components::EmptyList.new do |list|
        list.title { "Create a moving label" }
        list.message { "Get started with your move by creating labels that you can put on your boxes." }
        list.action(new_move_movement_builder_path(@move)) { "+ Create moving label" }
      end
    end

    def movement_template(movement)
      render Components::List::Card.new(movement.origin.name, movement, icon: movement.origin.icon) do |card|
        card.detail do
          plain "Move to "
          show(movement.destination, :name, class: "link")
        end
        card.detail do
          plain "Created "
          local_time_ago movement.created_at
        end
      end
    end
  end

  class Form < DataForm
    def initialize(move, containers:, **)
      super(move, **)
      @containers = containers
    end

    def view_template
      SelectField :new_item_container_id, [ nil, *@containers ],
        label: "New item container",
        hint: "New items will be put in here when creating a new moving label"
      Submit { "Save" }
    end
  end

  class Edit < View
    attr_accessor :containers

    def title = "Edit move"

    def view_template
      render Form.new(@move, containers: @containers)
    end
  end

  before_action only: %i[edit update] do
    @containers = account_containers.path_options
  end

  def show
    @movements = @move.movements.includes(:origin, :destination).order(created_at: :desc)
    render component
  end

  def update
    if save Form.new(@move, containers: @containers)
      redirect_to @move, notice: "Move updated"
    else
      unprocessable Edit
    end
  end

  def destroy
    @move.destroy
    redirect_to @account, notice: "Move deleted"
  end
end
