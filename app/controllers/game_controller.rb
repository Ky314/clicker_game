class GameController < ApplicationController
  before_action :set_player

  rescue_from ActiveRecord::RecordNotFound do
    respond_with_error("アイテムが見つかりません", :not_found)
  end

  # GET / ゲーム画面
  def index
    @items = Item.all
    respond_to do |format|
      format.html
      format.json { render json: @player.as_game_json }
    end
  end

  # POST /game/click クッキーをクリック
  def click
    earned = @player.click!
    respond_to do |format|
      format.html { redirect_to root_path }
      format.json { render json: @player.as_game_json.merge(earned: earned) }
    end
  end

  # POST /game/buy_item/:id アイテムを購入
  def buy_item
    item = Item.find(params[:id])
    @player.buy!(item)
    respond_to do |format|
      format.html { redirect_to root_path, notice: "#{item.name}を購入しました！" }
      format.json { render json: @player.as_game_json.merge(message: "#{item.name}を購入しました！") }
    end
  rescue Player::NotEnoughPoints => e
    respond_with_error(e.message, :unprocessable_content)
  end

  # POST /game/reset 最初からやり直す
  def reset
    @player.reset!
    respond_to do |format|
      format.html { redirect_to root_path, notice: "ゲームをリセットしました" }
      format.json { render json: @player.as_game_json }
    end
  end

  private

  # プレイヤーはセッションごとに1人
  def set_player
    @player = Player.find_by(id: session[:player_id]) || Player.create!
    session[:player_id] = @player.id
    @player.collect_idle_points!
  end

  def respond_with_error(message, status)
    respond_to do |format|
      format.html { redirect_to root_path, alert: message }
      format.json { render json: @player.as_game_json.merge(error: message), status: status }
    end
  end
end
