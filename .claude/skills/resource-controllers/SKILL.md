---
name: resource-controllers
description: Create a Thingybase resource controller with inline Phlex views (Superview), a Superform DataForm, Pundit authorization, and Restomatic routes
argument-hint: [resource-name]
allowed-tools: Read, Grep, Glob, Edit, Write, Bash, AskUserQuestion
---

# Resource controllers with Superview, Superform, and Phlex

Create a controller for `$ARGUMENTS`. One file holds the controller, its views, and its form. `app/controllers/items_controller.rb` is the canonical reference, and `app/controllers/moves_controller.rb` is a smaller one. Read them first.

## Example

```ruby
class WidgetsController < AccountController
  before_action do
    @widget = Widget.find_resource(params[:id])
    @account = @widget.account
    authorize @widget
  end

  class View < Views::Dashboard
    attr_accessor :widget # Assigned from the controller's @widget

    def title = @widget.name
    def navigation_key = "Widgets" # Highlights the sidebar item
  end

  class Show < View
    def action_template
      edit(@widget, class: "btn") { "Edit" }
      delete(@widget, confirm: "Are you sure?", class: "btn btn-outline") { "Delete" }
    end

    def view_template
      DataView @widget do |it|
        it.field(:created_at)
        it.field(:user) { @widget.user.name }
      end
    end
  end

  class Form < DataForm
    def view_template
      TextField :name
      Submit { "Save" }
    end
  end

  class Edit < View
    def view_template
      render Form.new(@widget)
    end
  end

  def update
    if save Form.new(@widget)
      redirect_to @widget, notice: "Widget updated"
    else
      unprocessable Edit
    end
  end

  def destroy
    @widget.destroy
    redirect_to account_widgets_url(@account), notice: "Widget deleted"
  end
end
```

`show` and `edit` aren't defined because Superview renders the class with the action's name.

## Creating

`new` and `create` live in a controller nested under the parent, like `Accounts::WidgetsController < Accounts::BaseController`, which loads `@account` and checks that people can see it. Build the record with its account and user in a `before_action`, and authorize it there.

## Things to know

- Superform only assigns fields that the form renders, so `account` and `user` can't be changed by params. It doesn't check that a select's value was one of the options: validate that associated records are in the same account, like `Movement#items_are_in_account`.
- `index` needs `policy_scope`, or `skip_policy_scope` if it doesn't load anything.
- Set `@account` before authorizing, so people without access are offered a way to join.
- Say what is and isn't deleted in a `confirm:`.
- Actions that aren't one of the seven RESTful ones are a new controller.

## Routes

```ruby
resources :widgets, only: %i[show edit update destroy] do
  nest do
    create :copy                                # Widgets::CopiesController#new, #create
    show :scan                                  # Widgets::ScansController#show
    resources :parts, only: %i[new create]      # Widgets::PartsController
  end
end

resources :accounts do
  nest :widgets                                 # Accounts::WidgetsController#index, #new, #create
end
```

## Steps

1. Ask what the resource is, whether it's in an account, and who may act on it.
2. Write the policy and its spec first. Inherit from `BaseAccountMemberPolicy` or `BaseAccountOwnerPolicy`.
3. Write the controller and its routes.
4. Write request specs: the happy path, signed out (401), and another account's user (403).
