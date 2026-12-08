class AddDetailsToItems < ActiveRecord::Migration[8.0]
  def change
    add_column :items, :icon, :string
    add_column :items, :description, :string
    change_column_default :items, :points_per_click, from: nil, to: 0
    change_column_default :items, :points_per_second, from: nil, to: 0
  end
end
