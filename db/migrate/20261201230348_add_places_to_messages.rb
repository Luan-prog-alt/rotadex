class AddPlacesToMessages < ActiveRecord::Migration[8.1]
  def change
    add_column :messages, :places, :jsonb, default: [], null: false
  end
end
