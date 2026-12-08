class Player < ApplicationRecord
  BASE_POINTS_PER_CLICK = 1

  class NotEnoughPoints < StandardError; end

  has_many :player_items, dependent: :destroy
  has_many :items, through: :player_items

  validates :points, :points_per_click, :points_per_second,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  before_create { self.last_collected_at ||= Time.current }

  # 前回の回収から経過した時間分の自動生産クッキーを加算する（放置中の分も含む）
  def collect_idle_points!(now = Time.current)
    with_lock do
      self.last_collected_at ||= now
      if points_per_second.positive?
        elapsed = now - last_collected_at
        earned = (elapsed * points_per_second).floor
        if earned.positive?
          self.points += earned
          # 端数の時間は次回に持ち越す
          self.last_collected_at += earned.to_f / points_per_second
        end
      else
        self.last_collected_at = now
      end
      save!
    end
  end

  def click!
    with_lock do
      self.points += points_per_click
      self.total_clicks += 1
      save!
    end
    points_per_click
  end

  def quantity_of(item)
    player_items.find { |pi| pi.item_id == item.id }&.quantity.to_i
  end

  def price_of(item)
    item.price_for(quantity_of(item))
  end

  def can_afford?(item)
    points >= price_of(item)
  end

  def buy!(item)
    collect_idle_points!
    with_lock do
      player_item = player_items.find_or_initialize_by(item: item)
      price = item.price_for(player_item.quantity)
      raise NotEnoughPoints, "クッキーが足りません（あと #{price - points} 枚）" if points < price

      self.points -= price
      player_item.quantity += 1
      player_item.save!
      recalculate_rates
      save!
    end
  end

  def reset!
    transaction do
      player_items.destroy_all
      update!(points: 0, total_clicks: 0, points_per_click: BASE_POINTS_PER_CLICK,
              points_per_second: 0, last_collected_at: Time.current)
    end
  end

  def as_game_json
    {
      points: points,
      points_per_click: points_per_click,
      points_per_second: points_per_second,
      total_clicks: total_clicks,
      items: Item.all.map do |item|
        { id: item.id, quantity: quantity_of(item), price: price_of(item) }
      end
    }
  end

  private

  def recalculate_rates
    owned = player_items.reload.includes(:item)
    self.points_per_click = BASE_POINTS_PER_CLICK +
      owned.sum { |pi| pi.item.points_per_click * pi.quantity }
    self.points_per_second = owned.sum { |pi| pi.item.points_per_second * pi.quantity }
  end
end
