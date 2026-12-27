module Accounts
  class SearchesController < AccountController
    before_action do
      @account = Account.find_resource(params[:account_id])
      authorize @account, :show?
      @search = Search.new(phrase: params[:search], items: policy_scope(@account.items))
    end

    class Index < Views::Dashboard
      attr_accessor :search

      def title = "Search #{@account.name}"
      def subtitle = "Find items, containers, and other things"
      def icon = "telescope"

      def view_template
        render Components::SearchField.new(url: account_search_path(@account), value: @search.phrase, autofocus: true)
        render Components::Items::SearchResults.new(@search, within: @account.name)
      end
    end
  end
end
