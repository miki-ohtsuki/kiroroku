Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "static_pages#top"
  # プライバシーポリシー
  get "privacy_policy", to: "static_pages#privacy_policy"
  # 利用規約
  get "terms_of_service", to: "static_pages#terms_of_service"
  # 会員新規登録
  resources :users, only: [ :new, :create ]
  # 会員情報設定・編集
  get "profile/edit", to: "users#edit", as: :edit_profile
  patch "profile", to: "users#update", as: :profile
  # マイページ（岐路カード一覧）
  get "mypage", to: "mypages#show", as: :mypage
  # 岐路録共有画面
  get "mypage/share", to: "kiroroku_shares#show", as: :kiroroku_share
  # 岐路録全体の設定・編集
  resource :kiroroku, only: [ :edit, :update ]
  # 岐路カード新規作成・詳細表示・編集・削除
  resources :crossroads, only: [ :new, :create, :show, :edit, :update, :destroy ]
  # 岐路録公開ページ（一覧）
  get "share/:share_token", to: "public_kirorokus#show", as: :public_kiroroku
  # 岐路録公開ページ（詳細）
  get "share/:share_token/crossroads/:id", to: "public_kirorokus#detail", as: :public_crossroad
  # ログイン
  get "login", to: "user_sessions#new"
  post "login", to: "user_sessions#create"
  # ログアウト
  delete "logout", to: "user_sessions#destroy"
end
