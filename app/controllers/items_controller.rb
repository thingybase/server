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
        it.field(:kept_in) { kept_in_template }
        it.field(:expires) { expires_template } if @item.expires_at
        it.field(:added) do
          plain "By #{@item.user.name},"
          whitespace
          local_time_ago @item.created_at
        end
      end
    end

    def kept_in_template
      if @item.parent
        show(@item.parent, class: "link") { @item.parent.name }
      else
        a(href: account_items_path(@account), class: "link") { @account.name }
      end
    end

    def expires_template
      plain @item.expires_at.to_date.to_fs(:long)
      whitespace
      if @item.expires_at.past?
        span(class: "badge badge-sm badge-error") { "Expired" }
      elsif @item.expires_at < 30.days.from_now
        span(class: "badge badge-sm badge-accent") { "Soon" }
      end
    end

    def toolbar_template(bar)
      bar.action "Edit", [ :edit, @item ], icon: "pencil"
      bar.action "Change icon", edit_item_icon_path(@item), icon: "photo"
      bar.action "Label", label_path(@item.label), icon: "qrcode"
      more_template(bar)
    end

    def more_template(bar)
      bar.more "Copy", new_item_copy_path(@item), icon: "doc.on.doc"
      bar.more "Loan", new_item_loanable_path(@item), icon: "heart" if @account.loanable_list.present?
      bar.more "Move", (@item.movement ? movement_path(@item.movement) : new_item_movement_path(@item)), icon: "box.truck" if @account.move.present?
      bar.more "Delete", @item, icon: "trash", method: :delete, confirm: "Are you sure?"
    end
  end

  class Container < Show
    def subtitle = Components::List::ItemCard.contents(@item)

    def view_template
      render Components::List::Items.new(@item.children.container_then_item)
    end

    def toolbar_template(bar)
      bar.primary "Add items", new_item_child_path(@item)
      bar.action "Edit", [ :edit, @item ], icon: "pencil"
      bar.action "Select", new_item_batch_path(@item), icon: "checkmark.circle"
      bar.action "Label", label_path(@item.label), icon: "qrcode"
      bar.more "Change icon", edit_item_icon_path(@item), icon: "photo"
      bar.more "Search", item_search_path(@item), icon: "magnifyingglass"
      more_template(bar)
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
