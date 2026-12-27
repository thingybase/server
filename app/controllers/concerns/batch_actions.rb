# Lets people pick items, then print labels for them or delete them. Controllers load
# `@account`, and define `New`, `items` to pick from, and `deleted_url` to go to after
# deleting them.
module BatchActions
  extend ActiveSupport::Concern

  included do
    include ActionView::Helpers::TextHelper

    before_action do
      @batch = Batch.new(account: @account, user: current_user, scope: policy_scope(items))
      authorize @batch
    end
  end

  class Form < ApplicationForm
    def view_template
      div(class: "flex flex-col gap-8") do
        div(class: "flex flex-row gap-4") do
          # Turbo can't show the PDF this makes.
          button(type: "submit", name: "batch[action]", value: "label", class: "btn", data_turbo: "false") { "Print labels" }
          button(type: "submit", name: "batch[action]", value: "delete", class: "btn btn-outline",
            data_turbo_confirm: "Delete the selected items and everything inside of them?") { "Delete" }
        end

        p(class: "text-error", role: "alert") { model.errors.full_messages.to_sentence } if model.errors.any?

        div(class: "flex flex-col") { model.items.each { item_template(it) } }
      end
    end

    def item_template(item)
      label(class: "flex flex-row gap-4 items-center") do
        input(type: "checkbox", name: "batch[uids][]", value: item.uid, checked: model.selected?(item), class: "checkbox")
        render Components::List::ItemCard.new(item:, link: false)
      end
    end
  end

  class New < Views::Dashboard
    attr_accessor :batch

    def view_template
      render Form.new(@batch)
    end
  end

  def create
    @batch.assign_attributes params.fetch(:batch, {}).permit(:action, uids: [])

    if @batch.invalid?
      unprocessable self.class::New
    elsif @batch.delete?
      delete_items
    else
      redirect_to label_url(@batch.selected_items.map(&:uid).join(","), format: :pdf)
    end
  end

  private
    def delete_items
      items = @batch.selected_items
      items.each { authorize it, :destroy? }
      Item.transaction { items.each(&:destroy!) }
      redirect_to deleted_url, notice: "Deleted #{pluralize items.size, "thing"}"
    rescue ActiveRecord::InvalidForeignKey
      redirect_to deleted_url, alert: "Something is being moved into one of those, so it can't be deleted yet. Nothing was deleted."
    end
end
