class SetDefaultPlacesOnMessages < ActiveRecord::Migration[8.1]
  def change
    change_column_default :messages, :places, from: nil, to: []
    change_column_null :messages, :places, false, []
  end
end
