class AccountsController < AccountController
  before_action only: %i[show edit update destroy] do
    @account = Account.find_resource(params[:id])
    authorize @account
  end

  class Index < Views::Focused
    register_output_helper :local_time_ago

    attr_accessor :accounts

    def title = "Pick an account"
    def subtitle = "Switch into a different account or create a new account"

    def view_template
      div do
        @accounts.each do |account|
          render Components::Row.new(account.name, account) do |card|
            card.detail do
              plain "Created "
              local_time_ago account.created_at
            end
            card.detail { pluralize account.items.size, "item" }
          end
        end
      end

      LinkButton(new_account_path) { "+ Create new account" }
    end
  end

  class New < Views::Focused
    def title = "What kind of account are you creating?"
    def subtitle = "Pick one and customize it on the next screen"

    def view_template
      div do
        card "Home", new_accounts_templates_home_path, icon: "home",
          detail: "Setup all the rooms in your house to start organizing your stuff"
        card "Office snacks & supplies", new_accounts_templates_office_path, icon: "home-office",
          detail: "Inventory all of your snack and supply rooms so employees can find it themselves"
        card "Blank", new_accounts_templates_blank_path, icon: "sheets",
          detail: "Got something else in mind? Start with an empty account and set it all up yourself"
      end
    end

    def card(name, url, icon:, detail:)
      render Components::Row.new(name, url, icon:) do |card|
        card.detail { detail }
      end
    end
  end

  class Show < Views::Dashboard
    include SuperfeatureHelper

    # The owner counts as one of the people, member or not.
    def subtitle = "#{pluralize @account.items.count, "thing"}, #{pluralize (@account.user_ids | [ @account.user_id ]).size, "person"}"
    def icon = "dashboard-gauge"
    def navigation_key = "Dashboard"

    # Updates the page when something in the account changes.
    def around_template
      view_context.turbo_refreshes_with method: :morph, scroll: :preserve
      super
    end

    def view_template
      turbo_stream_from @account

      upgrade_template if @account.plan.upgrade

      Section("Account") do
        Panel do
          Row("Items", account_items_path(@account), icon: "chest-open") { |row| row.detail { "Rooms, shelves and boxes, and what's in them" } }
          Row("People", account_people_path(@account), icon: "basketball-jersey") { |row| row.detail { "Who else can find and add things" } }
          Row("Account settings", [ :edit, @account ], icon: "gears")
          Row("Export to a spreadsheet", account_items_path(@account, format: :csv), icon: "sheets", data: { turbo: false }) { |row| row.detail { "Everything, for safe keeping" } }
        end
      end

      Section("Try these") do
        Panel do
          Row(@account.move ? "Your move" : "Start a move", account_move_path(@account), icon: "dolly-cart") { |row| row.detail { "Pack boxes and track where they end up" } }
          Row(@account.loanable_list ? "Your borrowing list" : "Make a borrowing list", account_loanable_list_path(@account), icon: "heart") { |row| row.detail { "Lend things out and get them back" } }
        end
      end

      Section("You") do
        Panel do
          Row("Personal settings", @current_user, icon: "business-contact")
          Row("Switch accounts", accounts_path, icon: "home")
          Row("Sign out", session_path, icon: "door-opened", data: { turbo_method: :delete })
        end
      end
    end

    def upgrade_template
      current = @account.plan
      upgrade = current.upgrade

      Panel(class: "flex flex-col items-start gap-3 py-4 md:flex-row md:items-center md:gap-6") do
        div(class: "flex-1") do
          h2(class: "font-medium") { "Upgrade to Thingybase Home Plus" }
          p(class: "text-sm text-base-content/60") { "Keep #{feature_maximum upgrade.items, "items"} instead of #{feature_maximum current.items, "items"}, and keep Thingybase going." }
        end
        LinkButton(new_account_payment_path(@account), :primary) { "Upgrade" }
      end
    end
  end

  class Form < DataForm
    def view_template
      TextField :name
      Submit { "Save changes" }
    end
  end

  class Edit < Views::Dashboard
    def title = "Edit account"
    def subtitle = "Change your account settings"
    def navigation_key = "Dashboard"

    def view_template
      render Form.new(@account)

      div(class: "card bg-error text-error-content") do
        div(class: "card-body") do
          h3(class: "card-title") { "Danger Zone™" }
          h4(class: "font-semibold") { "Be careful, this will destroy all of your account data" }
          p { "Deleting this account will permanently delete all the labels, items, and memberships for this account. Your profile and other accounts won't be affected." }
          delete(@account, confirm: "Are you sure you want to permanently obliterate your data?", class: "btn btn-outline") do
            "Permanently delete account, items, labels, and memberships"
          end
        end
      end
    end
  end

  def index
    @accounts = policy_scope(Account)
    render component
  end

  def new
    authorize Account
    render component
  end

  def update
    if save Form.new(@account)
      redirect_to @account, notice: "Account updated"
    else
      unprocessable Edit
    end
  end

  def destroy
    @account.destroy
    redirect_to accounts_url, notice: "Account deleted"
  rescue ActiveRecord::InvalidForeignKey
    redirect_to edit_account_url(@account),
      alert: "This account has a move, borrowing list, or subscription, so it can't be deleted yet. Nothing was deleted."
  end
end
