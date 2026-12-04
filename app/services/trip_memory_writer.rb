
class TripMemoryWriter
  def initialize(chat)
    @chat = chat
    @trip = chat.trip
    @user = @trip.user
  end

  def call
    conversation = @chat.messages
                       .where(role: "user")
                       .order(:created_at)
                       .pluck(:content)
                       .join("\n")

    return if conversation.blank?

    response = RubyLLM.chat
                      .with_instructions(<<~PROMPT)
                        You extract useful long-term traveler memories.

                        Identify only information explicitly stated by the user:
                        - General preferences and habits that may apply to future trips.
                        - Travel preferences specific to the current trip.

                        Ignore temporary requests, recommendations, prices,
                        schedules, and information already contained in trip details.

                        Return one memory per line using exactly one of these formats:
                        GENERAL: memory content
                        TRIP: memory content

                        If there are no useful memories, return NONE.
                        Never invent information.
                      PROMPT
                      .ask(conversation)

    save_memories(response.content)
  end

  private

  def save_memories(content)
    return if content.blank? || content.strip == "NONE"

    content.each_line do |line|
      type, memory_content = line.strip.split(":", 2)

      next unless %w[GENERAL TRIP].include?(type)
      next if memory_content.blank?

      memory_content = memory_content.strip
      trip_id = type == "GENERAL" ? nil : @trip.id

      existing_memories = TripMemory.where(
        user: @user,
        trip_id: trip_id
      )

      next if existing_memories.exists?(content: memory_content)

      unless existing_memories.empty?
        existing_context = existing_memories.pluck(:content).join("\n")

        check = RubyLLM.chat
                      .with_instructions(<<~PROMPT)
                        You compare traveler preferences.

                        Determine whether the NEW MEMORY is already
                        represented by the EXISTING MEMORIES.

                        Consider equivalent meanings, even when wording
                        differs or one memory is more detailed.

                        Answer only YES or NO.
                      PROMPT
                      .ask(<<~TEXT)
                        EXISTING MEMORIES:
                        #{existing_context}

                        NEW MEMORY:
                        #{memory_content}
                      TEXT

        next if check.content.strip.upcase == "YES"
      end

      embedding = RubyLLM.embed(
        memory_content,
        model: "text-embedding-3-small"
      )

      similar_memory = existing_memories
        .where.not(embedding: nil)
        .nearest_neighbors(
          :embedding,
          embedding.vectors,
          distance: "cosine"
        )
        .first

      next if similar_memory && similar_memory.neighbor_distance <= 0.20

      TripMemory.create!(
        user: @user,
        trip: type == "GENERAL" ? nil : @trip,
        content: memory_content,
        source: "chat",
        embedding: embedding.vectors
      )
    end
  end
end
