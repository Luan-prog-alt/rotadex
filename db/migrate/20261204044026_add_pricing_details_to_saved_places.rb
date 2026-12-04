class AddPricingDetailsToSavedPlaces < ActiveRecord::Migration[8.1]
  def change
    add_column :saved_places, :price_source, :string
    add_column :saved_places, :price_source_url, :string
    add_column :saved_places, :price_checked_at, :datetime
    add_column :saved_places, :price_details, :jsonb,
               default: {}, null: false

    add_column :saved_places, :included_in_budget, :boolean,
               default: false, null: false
  end
end
