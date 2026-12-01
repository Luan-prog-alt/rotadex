class AddTravelersAndBudgetToTrips < ActiveRecord::Migration[8.1]
  def change
    add_column :trips, :travelers, :integer
    add_column :trips, :budget, :decimal, precision: 10, scale: 2
  end
end
