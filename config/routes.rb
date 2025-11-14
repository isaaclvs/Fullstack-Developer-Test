Rails.application.routes.draw do
  get 'users/show'
  get 'users/edit'
  devise_for :users

  namespace :admin do
    get 'dashboard', to: 'dashboard#index', as: :dashboard

    resources :users do
      collection do
        post :import
      end
      member do
        patch :toggle_role
      end
    end

    resources :imports, only: [:new, :create, :show]
  end

  resource :profile, controller: "users", only: [:show, :edit, :update, :destroy]

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.

  # Defines the root path route ("/")
  root 'home#index'
end
