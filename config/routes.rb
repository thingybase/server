def batch_resources(resources_name, **kwargs)
  resources resources_name,
    param: :ids,
    ids: /(\w+,)+\w+/,
    controller: "#{resources_name}/batches",
    as: "#{resources_name}_batch",
    **kwargs
end

Rails.application.routes.draw do
  constraints host: "thingybase.com" do
    get "(*path)", to: redirect(host: "www.thingybase.com")
  end

  # Analytics
  constraints subdomain: "blazer" do
    mount Blazer::Engine, at: "/"
  end

  nopassword EmailAuthenticationsController
  # Apple reads this to learn which links open in the native apps.
  get ".well-known/apple-app-site-association", to: "apple_app_site_associations#show"
  # QR codes on labels go here, so these have to work forever. Labels printed before June 20, 2020
  # have the first URL, and ones printed after have the second.
  with_options to: "labels/scans#show", label_id: UuidField::GUID_REGEXP do
    get "labels/:label_id"
    get "labels/:label_id/scan"
  end

  resources :items, only: %i[show edit update destroy] do
    nest do
      show :search
      resources :children, only: %i[new create]
      index :templates, path: "children/templates"
      index :ancestors
      resources :copies, only: %i[new create]
      resources :batches, only: %i[new create]
      create :movement
      create :loanable, controller: "loanable_items"
      edit :icon
      namespace :templates do
        create :container, :item, :perishable
      end
    end
  end

  resources :loanable_items, only: %i[show destroy]

  resources :members, only: %i[show destroy]

  resources :moves, only: %i[show edit destroy update] do
    nest :movements
    nest do
      create :movement_builder
    end
  end

  resources :movements, only: %i[edit show update destroy] do
    nest do
      show :scan
    end
  end

  batch_resources :labels, only: :show
  resources :labels, only: :show do
    nest do
      show :scan, :standard, :jumbo, :code
    end
  end

  resources :accounts, except: :create do
    nest :payment
    nest :move
    nest :loanable_list
    nest :items
    nest do
      show :search, :sidebar
      resources :labels, only: %i[new create]
      resources :people, only: %i[index new]
      resources :invitations, only: %i[new create]
      resources :member_requests, only: %i[new create]
      namespace :items do
        resources :batches, only: %i[new create]
        index :templates
        namespace :templates do
          resources :containers, :items, :perishables, :rooms, only: %i[new create]
        end
      end
    end
  end

  namespace :accounts do
    namespace :templates do
      create :home, :office, :blank
    end
  end

  resources :member_requests, only: :show do
    nest do
      create :review
    end
  end

  get "/launch", to: "launches#show"
  get "/launch/:destination", to: "launches#show", constraints: { destination: /profile|account|items|people|move|search|label/ }

  resources :invitations, only: %i[show edit update destroy] do
    nest do
      create :response
      resource :email, only: :update
    end
  end

  index :icons

  resources :loanable_lists, only: %i[show edit destroy update] do
    nest do
      resources :items, only: :new, controller: "loanable_items"
      resources :members, only: %i[index new], controller: "loanable_list_members"
      # Has a different name because `resources :loanable_list_member_requests` has the obvious one.
      create :member_request, controller: "loanable_list_member_requests", as: :access_request
    end
  end

  resources :loanable_list_members, only: :destroy

  resources :loanable_list_member_requests, only: :show do
    nest do
      create :review
    end
  end

  namespace :webhooks do
    resource :stripe_webhook, only: :create
  end

  get "/vectors/hsl-:h,:s,:l/*id", to: "vectors#hsl",
    as: :vector,
    defaults: { h: 0, s: 0, l: 0, format: :svg }

  resources :users, only: %i[show edit update]
  create :signup

  resource :session, only: %i[new destroy] do
    nest do
      # How the native apps sign in with Google: see `Sessions::HandoffsController`.
      resource :handoff, only: %i[new show]
    end
  end

  nopassword GoogleAuthorizationsController
  # Google only redirects back to addresses registered in its console, and this one is.
  get "/auth/google_oauth2/callback", to: "google_authorizations#show", as: :google_authorization_callback

  sitepress_pages controller: :pages, root: true

  # Rick-roll security scanners and script kiddies.
  get "/wp-login.php", to: redirect("https://www.youtube.com/watch?v=dQw4w9WgXcQ")
end
