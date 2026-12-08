class CreatePlayerItems < ActiveRecord::Migration[8.0]
  def change
    create_table :player_items do |t|
      t.references :player, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 0

      t.timestamps
    end
    add_index :player_items, [ :player_id, :item_id ], unique: true
  end
end
