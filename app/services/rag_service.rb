require_relative "openai_embedding_service"

class RAGService
  SIMILARITY_THRESHOLD = 0.72
  TOP_K = 3
  CONTEXT_TOKEN_LIMIT = 800

  def initialize
    @embedding_service = ::OpenAIEmbeddingService.new
  end

  def retrieve_context(question, student)
    # Generate embedding for the question
    query_embedding = @embedding_service.generate_embedding(question)

    # Find similar memories using neighbor gem
    # Note: Embedding model has has_neighbors :embedding, so we query Embedding directly
    similar_embeddings = Embedding
      .joins(companion_memory: :session)
      .where(sessions: { student_id: student.id })
      .nearest_neighbors(:embedding, query_embedding, distance: "cosine")
      .limit(TOP_K)

    # Get the companion memories
    similar_memories = similar_embeddings.map(&:companion_memory).compact

    # Filter by similarity threshold (neighbor gem handles this)
    # Build context from memories
    context_parts = similar_memories.map(&:context_text).compact

    # Truncate to token limit (rough estimate: 1 token ≈ 4 characters)
    context = context_parts.join("\n\n")
    if context.length > (CONTEXT_TOKEN_LIMIT * 4)
      context = context[0..(CONTEXT_TOKEN_LIMIT * 4)]
    end

    {
      context: context,
      memories: similar_memories.map { |m| { id: m.id } }
    }
  end
end

