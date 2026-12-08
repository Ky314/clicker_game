class Item < ApplicationRecord
  # 購入するたびに価格が 15% ずつ上がる
  PRICE_GROWTH = 1.15

  has_many :player_items, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :cost, numericality: { only_integer: true, greater_than: 0 }
  validates :points_per_click, :points_per_second,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  default_scope { order(:cost) }

  # 既に quantity 個持っているときの次の購入価格
  def price_for(quantity)
    (cost * PRICE_GROWTH**quantity).ceil
  end
end
