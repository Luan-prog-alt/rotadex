class CreateTripMemories < ActiveRecord::Migration[8.1]
  def change
    enable_extension "vector" unless extension_enabled?("vector")

    create_table :trip_memories do |t|
      t.references :trip, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content
      t.string :source
      t.vector :embedding, limit: 1536
      t.timestamps
    end
  end
end
