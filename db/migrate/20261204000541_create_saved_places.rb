class CreateSavedPlaces < ActiveRecord::Migration[8.1]
  def change
    create_table :saved_places do |t|
      t.references :trip, null: false, foreign_key: true
      t.string :place_id, null: false
      t.string :name, null: false
      t.string :category, null: false
      t.string :address
      t.decimal :rating, precision: 2, scale: 1
      t.integer :reviews
      t.string :website
      t.string :thumbnail
      t.float :latitude
      t.float :longitude

      t.timestamps
    end

    add_index :saved_places, [:trip_id, :place_id], unique: true
  end
end
