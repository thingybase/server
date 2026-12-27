module Items
  class SearchesController < AccountController
    before_action do
      @item = Item.find_resource(params[:item_id])
      @account = @item.account
      authorize @item, :show?
      @search = Search.new(phrase: params[:search], items: policy_scope(Item.where(parent: @item)))
    end

    class Index < Views::Dashboard
      attr_accessor :item, :search

      def title = "Search #{@item.name}"
      def icon = @item.icon

      def breadcrumb_template
        render Components::Items::Breadcrumb.new(@item) { "Search" }
      end

      def view_template
        render Components::SearchField.new(url: item_search_path(@item), value: @search.phrase, autofocus: true)
        render Components::Items::SearchResults.new(@search, within: @item.name)

        div do
          a(href: account_search_path(@account, search: @search.phrase), class: "btn btn-outline") { "Search entire account" }
        end
      end
    end
  end
end
