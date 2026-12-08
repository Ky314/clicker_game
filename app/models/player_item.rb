class PlayerItem < ApplicationRecord
  belongs_to :player
  belongs_to :item

  validates :quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :item_id, uniqueness: { scope: :player_id }
end
