class ItemsController < AccountController
  before_action :set_item
  before_action { authorize @item }
  before_action :set_containers, only: %i[edit update]
  before_action :set_open_graph, only: :show

  include ResourceAnalytics # After `set_item`, because it tracks the item before it's deleted.

  class View < Views::Dashboard
    attr_accessor :item

    def title = @item.name
    def icon = @item.icon

    def breadcrumb_template
      render Components::Items::Breadcrumb.new(@item)
    end
  end

  class Show < View
    def view_template
      DataView @item do |it|
        it.field(:created_at)
        it.field(:updated_at)
        it.field(:user) { @item.user.name }
        it.field(:expires_at) if @item.expires_at
      end
    end

    def action_template
      div(class: "join") do
        edit(@item, class: "btn join-item") { "Edit" }
        LinkButton(edit_item_icon_path(@item), class: "join-item") { "Change icon" }
        LinkButton(label_path(@item.label), class: "join-item") { "Label" }
      end

      Menu(title: "More...") { |menu| menu_template(menu) }
    end

    def menu_template(menu)
      menu.item do
        a(href: new_item_copy_path(@item)) { "Copy" }
      end

      menu.item enabled: @account.loanable_list.present? do
        a(href: new_item_loanable_path(@item)) { "Loan" }
      end

      menu.item enabled: @account.move.present? do
        a(href: @item.movement ? movement_path(@item.movement) : new_item_movement_path(@item)) { "Move" }
      end

      menu.item do
        delete(@item, confirm: "Are you sure?") { "Delete" }
      end
    end
  end

  class Container < Show
    def view_template
      render Components::List::Items.new(@item.children.container_then_item)
    end

    def action_template
      LinkButton(new_item_child_path(@item), :primary) { "+ Add items" }

      div(class: "join") do
        edit(@item, class: "btn join-item") { "Edit" }
        LinkButton(new_item_batch_path(@item), class: "join-item") { "Select" }
        LinkButton(label_path(@item.label), class: "join-item") { "Label" }
      end

      Menu(title: "More...") { |menu| menu_template(menu) }
    end

    def menu_template(menu)
      menu.item do
        a(href: edit_item_icon_path(@item)) { "Change icon" }
      end

      menu.item do
        a(href: item_search_path(@item)) { "Search" }
      end

      super
    end
  end

  # Rendered as an image for link previews. People who aren't signed in can load this,
  # so it only shows the name and icon.
  class Preview < Views::Base
    attr_accessor :item

    def view_template
      render Views::Layouts::Base.new(title: @item.name) do
        div(class: "min-h-screen flex flex-col items-center justify-center gap-8 p-16") do
          render Components::Icon.new(@item.icon, class: "w-48")
          h1(class: "text-6xl font-bold text-center") { @item.name }
        end
      end
    end
  end

  class Form < DataForm
    def initialize(item, containers:, **)
      super(item, **)
      @containers = containers
    end

    def view_template
      TextField :name

      SelectField :parent_id, [ nil, @containers.select(:id, :name) ],
        label: "Contained In"

      TextField :expires_at,
        hint: 'Dates like "6 months from now", "next week", "Feb 2021" all work'

      CheckboxField :container do |it|
        it.label
        it.field do |it|
          it.checkbox
          it.label { "Allow items to be contained within this item. For boxes, shelfs and other containers." }
        end
      end

      Submit { "Save" }
    end
  end

  class Edit < View
    attr_accessor :containers

    def title = "Edit #{@item.name_was}"

    def view_template
      render Form.new(@item, containers: @containers)
    end
  end

  def show
    respond_to do |format|
      format.html { render component(@item.container? ? Container : Show) }
      format.opengraph { render component(Preview) }
    end
  end

  def update
    if save Form.new(@item, containers: @containers)
      redirect_to @item, notice: "Item updated"
    else
      unprocessable Edit
    end
  end

  def destroy
    @item.destroy
    redirect_to @item.parent || account_items_url(@account), notice: "Item deleted"
  rescue ActiveRecord::InvalidForeignKey
    redirect_to @item, alert: "Something is being moved here, so it can't be deleted yet. Nothing was deleted."
  end

  private
    def set_item
      @item = Item.find_resource(params[:id])
      @account = @item.account
    end

    def set_containers
      @containers = account_containers.where.not(id: @item).order(:name)
    end

    def set_open_graph
      open_graph do |og|
        og.title = @item.name
        og.image.url = open_graph_plus_image_url item_url(@item, format: :opengraph)
      end
    end

    # Link previews of an item work for people who aren't signed in.
    def access_denied
      set_item
      set_open_graph
      super
    end

    def deny_opengraph_format
      render component(Preview)
    end

    # Tracked by `ResourceAnalytics`.
    def resource = @item
end
