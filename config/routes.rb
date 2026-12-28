Rails.application.routes.draw do
  # generate routes for managing a single session
  #
  # sessions#new
  # sessions#create
  # sessions#destroy
  #
  resource :session, only: [ :new, :create, :destroy ]

  # generate routes for the password reset/update flow
  #
  # passwords#new
  # passwords#create
  # passwords#edit
  # passwords#update
  #
  resources :passwords, only: [ :new, :create, :edit, :update ], param: :token

  # generate routes for the managing registrations
  #
  # registrations#new
  # registrations#create
  #
  # only "new" and "create" actions are bounded to routes
  resource :registration, only: [ :new, :create ]

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "welcome#index"

  get "welcome/about"
  get "welcome/contact"

  get "/home", to: "home#index"

  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
end
