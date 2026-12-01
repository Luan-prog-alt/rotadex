class AddCurrencyToTrips < ActiveRecord::Migration[8.1]
  def change
    add_column :trips, :currency, :string
  end
end
