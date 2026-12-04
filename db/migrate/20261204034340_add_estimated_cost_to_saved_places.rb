class AddEstimatedCostToSavedPlaces < ActiveRecord::Migration[8.1]
  def change
    add_column :saved_places, :estimated_cost, :decimal,
               precision: 12, scale: 2
  end
end
