module Accounts::Items
  # Kinds of items to pick from when adding to an account.
  class TemplatesController < Accounts::BaseController
    before_action :skip_policy_scope # Nothing is loaded except the account.

    class Index < Views::Dashboard
      def title = "Add to #{@account.name}"
      def icon = "chest-open"

      def view_template
        div do
          template "Container", new_account_items_templates_container_path(@account), icon: "folder",
            detail: "Shelves, boxes, folders, or anything else that stuff is put into"
          template "Item", new_account_items_templates_item_path(@account), icon: "object",
            detail: "All the important things to keep track of"
          template "Perishable", new_account_items_templates_perishable_path(@account), icon: "tag",
            detail: "Food or anything that expires"
          template "Room", new_account_items_templates_room_path(@account), icon: "room",
            detail: "Keep track of where things are located"
        end
      end

      def template(name, url, icon:, detail:)
        render Components::List::Card.new(name, url, icon:) do |card|
          card.detail { detail }
        end
      end
    end
  end
end
