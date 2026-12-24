Rails.application.routes.draw do
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  devise_for :users
  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
  #
  root to: "users#index"
  resources :companies do
    resources :customers, only: [:show, :edit, :update, :destroy], constraints: { id: /\d+/ }
    resources :suppliers, only: [:show, :edit, :update, :destroy], constraints: { id: /\d+/ }
    resources :products do
      get :low_stock, on: :collection
    end
  end
  resources :orders do
    get :invoice, on: :member
  end
  resources :line_items

  get 'users/new', to: 'users#new'
  post 'users/new', to: 'users#create'
  delete 'users/delete', to: 'users#destroy'
  get 'edit_users/edit', to: 'users#edit'
  patch 'edit_users/edit', to: 'users#update'
end
