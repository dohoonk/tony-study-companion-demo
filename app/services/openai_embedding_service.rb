require_relative "openai_service"

class OpenAIEmbeddingService < OpenAIService
  def initialize
    super
    @model = ENV.fetch("OPENAI_EMBED_MODEL", "text-embedding-3-small")
  end

  def generate_embedding(text)
    response = make_request("/embeddings", {
      model: @model,
      input: text
    })

    response.dig("data", 0, "embedding")
  end

  def generate_embeddings(texts)
    response = make_request("/embeddings", {
      model: @model,
      input: texts
    })

    response["data"].map { |item| item["embedding"] }
  end
end

