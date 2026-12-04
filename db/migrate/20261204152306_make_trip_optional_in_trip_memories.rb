class MakeTripOptionalInTripMemories < ActiveRecord::Migration[8.1]
  def change
    change_column_null :trip_memories, :trip_id, true
  end
end
