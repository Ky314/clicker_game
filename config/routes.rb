Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # ゲーム画面（トップページ）
  root "game#index"

  # クッキーをクリック
  post "game/click", to: "game#click", as: :click_game

  # アイテム購入
  post "game/buy_item/:id", to: "game#buy_item", as: :buy_item

  # リセット
  post "game/reset", to: "game#reset", as: :reset_game
end
