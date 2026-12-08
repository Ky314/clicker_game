class AddDefaultsToPlayers < ActiveRecord::Migration[8.0]
  def change
    change_column_default :players, :points, from: nil, to: 0
    change_column_default :players, :points_per_click, from: nil, to: 1
    change_column_default :players, :points_per_second, from: nil, to: 0
    add_column :players, :total_clicks, :integer, null: false, default: 0
    add_column :players, :last_collected_at, :datetime
  end
end
