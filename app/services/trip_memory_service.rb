class TripMemoryService
  def initialize(user:, trip: nil)
    @user = user
    @trip = trip
  end

  def relevant_memories(query, limit: 5)
    embedding = RubyLLM.embed(
      query,
      model: "text-embedding-3-small"
    )

    memories = TripMemory
      .where(user: @user)
      .where("trip_id IS NULL OR trip_id = ?", @trip&.id)
      .where.not(embedding: nil)

    memories
      .nearest_neighbors(
        :embedding,
        embedding.vectors,
        distance: "cosine"
      )
      .first(limit)
  end
end
