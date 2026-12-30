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
          render Components::List::Card.new(account.name, account) do |card|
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
      render Components::List::Card.new(name, url, icon:) do |card|
        card.detail { detail }
      end
    end
  end

  class Show < Views::Dashboard
    include SuperfeatureHelper

    def subtitle = "Settings, configuration, and more for your account"
    def icon = "dashboard-gauge"
    def navigation_key = "Dashboard"

    # Updates the page when something in the account changes.
    def around_template
      view_context.turbo_refreshes_with method: :morph, scroll: :preserve
      super
    end

    def view_template
      turbo_stream_from @account

      div(class: "grid gap-4 grid-cols-1 md:grid-cols-3") do
        upgrade_template if @account.plan.upgrade

        render Components::Account::Stats.new(@account)

        panel "Items", "Organize stuff into rooms, shelves, and containers so you can find it all later", class: "md:col-span-2" do
          p { "You have a total of #{pluralize @account.items.count, "item"} in your account." }
          a(href: account_items_path(@account), class: "link") { "View items" }
        end

        panel "Settings", "Configure your profile and accounts", class: "row-span-2" do
          show(@current_user, class: "link") { "Personal settings" }
          edit(@account, class: "link") { "Account settings" }
          a(href: accounts_path, class: "link") { "Switch accounts" }
          a(href: session_path, data_turbo_method: :delete, class: "link") { "Sign out" }

          hgroup(class: "mt-4") do
            h3(class: "font-semibold") { "Export" }
            p(class: "text-sm text-base-content/60") { "Save everything for safe keeping" }
          end
          a(href: account_items_path(@account, format: :csv), class: "link") { "Export items to spreadsheet" }
        end

        panel "People", "Organize better with a team" do
          p { "You have a total of #{pluralize @account.members.count, "person"} in your account." }
          a(href: account_people_path(@account), class: "link") { "Manage people" }
        end

        panel "Preview features", "Try features before they're fully baked" do
          a(href: account_move_path(@account), class: "link") { @account.move ? "View move" : "Start a move" }
          a(href: account_loanable_list_path(@account), class: "link") { @account.loanable_list ? "View borrowing list" : "Create a borrowing list" }
        end
      end
    end

    def upgrade_template
      current = @account.plan
      upgrade = current.upgrade

      panel "Upgrade to Thingybase Home Plus", class: "md:col-span-3" do
        p { "You'll be able to manage #{feature_maximum upgrade.items, "items"} (currently you have a maximum of #{feature_maximum current.items, "items"}) and get to support the development and sustainability of Thingybase." }
        div { LinkButton(new_account_payment_path(@account), :primary) { "Upgrade now →" } }
      end
    end

    def panel(title, subtitle = nil, class: nil)
      div(class: [ "card border border-base-300", grab(class:) ]) do
        div(class: "card-body") do
          hgroup do
            h3(class: "font-semibold") { title }
            p(class: "text-sm text-base-content/60") { subtitle } if subtitle
          end
          yield
        end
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
