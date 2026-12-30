# Moving labels, which say what's being moved and where it goes.
class MovementsController < AccountController
  include PreviewablePdf

  before_action do
    @movement = Movement.find_resource(params[:id])
    @account = @movement.account
    @item = @movement.origin
    authorize @movement
  end

  before_action only: %i[edit update] do
    @containers = account_containers.path_options
    @items = policy_scope(@account.items)
      .where.not(id: @movement.move.movements.where.not(id: @movement).select(:origin_id))
      .path_options
  end

  class View < Views::Dashboard
    attr_accessor :movement, :item

    def title = @item.name
    def icon = @item.icon
    def navigation_key = "Moving"

    def breadcrumb_template
      render Components::Items::Breadcrumb.new(@item) { show(@movement) { "Move" } }
    end
  end

  class Show < View
    register_output_helper :local_time

    def toolbar_template(bar)
      bar.primary "Print", movement_path(@movement, format: :pdf), icon: "printer", present: nil
      bar.action "Edit", [ :edit, @movement ], icon: "pencil"
      bar.more "Delete", @movement, icon: "trash", method: :delete, confirm: "Delete this moving label? The item won't be deleted."
    end

    def view_template
      render Components::LabelPreview.new(movement_path(@movement, format: :png), alt: "Moving label for #{@item.name}")

      DataView @movement do |it|
        it.field(:created_at) { local_time @movement.created_at }
        it.field(:updated_at) { local_time @movement.updated_at }
        it.field(:created_by) { @movement.user.name }
        it.field(:origin) { show(@item, :name, class: "link") }
        it.field(:destination) { show(@movement.destination, :name, class: "link") }
      end
    end
  end

  class Form < DataForm
    def initialize(movement, items:, containers:, **)
      super(movement, **)
      @items = items
      @containers = containers
    end

    def view_template
      SelectField :origin_id, @items, label: "Item", hint: "What is being moved?"
      SelectField :destination_id, @containers, label: "Destination", hint: "Where will it be moved?"
      Submit { model.persisted? ? "Save" : "Create moving label" }
    end
  end

  class Edit < View
    attr_accessor :items, :containers

    def title = "Edit moving label"

    def view_template
      render Form.new(@movement, items: @items, containers: @containers)
    end
  end

  def update
    if save Form.new(@movement, items: @items, containers: @containers)
      redirect_to @movement, notice: "Moving label updated"
    else
      unprocessable Edit
    end
  end

  def destroy
    @movement.destroy
    redirect_to @movement.move, notice: "Moving label deleted"
  end

  private
    def prawn_document
      sheets = PdfSheets.new(columns: 12, rows: 12, height: mm2pt(62), width: mm2pt(100))
      pdf = sheets.pdf

      sheets.add do
        # Destination of the item.
        sheets.grid_box(top: 0, left: 0, height: 6, width: 12) do
          sheets.add_large_text @movement.destination.name, size: 100, valign: :center, align: :center
        end

        # Spacer and line to separate title up top from everything else.
        sheets.grid_box(top: 6, left: 0, height: 1, width: 12) do
          pdf.line_width 0.5
          pdf.pad 5 do
            pdf.stroke_horizontal_rule
          end
        end

        # QR code so people can scan the item.
        sheets.grid_box(top: 7, left: 9, height: 5, width: 3) do
          sheets.qr_code movement_scan_url(@movement)
        end

        # Name of the item, which describes the contents.
        sheets.grid_box(top: 7, left: 0, height: 4, width: 9) do
          sheets.add_text @movement.origin.name, valign: :top, size: 16
        end

        # Metadata in case the QR code gets damaged.
        sheets.grid_box(top: 11, left: 0, height: 1, width: 9) do
          sheets.add_text "Movement #{@movement.uuid} created #{@movement.created_at.to_date}"
        end
      end

      pdf
    end
end
