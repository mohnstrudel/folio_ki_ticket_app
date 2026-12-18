Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  devise_for :users, only: :sessions
  resource :appearance, only: :update
  resource :brand_selection, only: :update
  if Rails.env.development? || Rails.env.test?
    get "development/components", to: "components#show", as: :components
    get "development/inbox", to: "preview_inbox#show", as: :preview_inbox
    get "development/tickets/:id", to: "preview_tickets#show", as: :preview_ticket
    resources :preview_topics, path: "development/topics", only: %i[index show]
    get "development/team/activity", to: "preview_team#show", as: :preview_team
  end
  resources :brands, only: [] do
    resources :memberships, only: %i[index create update destroy], controller: "brand_memberships" do
      patch :status, on: :member
    end
  end
  root "dashboard#show"
end
