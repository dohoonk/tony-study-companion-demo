require_relative "openai_chat_service"
require_relative "rag_service"
require_relative "circuit_breaker_service"

class ConversationalTutorService
  PROMPT_TEMPLATE = <<~PROMPT
    You are a warm, supportive learning coach for this specific student. You have access to their past tutoring sessions and learning history.

    IMPORTANT: Use the "Relevant Context" provided to answer questions about what the student worked on, their struggles, breakthroughs, and progress. Reference specific details from their sessions when relevant.

    Be personal and specific - mention what they actually worked on, their breakthroughs, and their struggles. If context is provided, use it to give personalized answers.

    Return JSON:
    {"answer": string, "confidence": "high" | "low"}

    If you have relevant context about the student's past work, use it! If unsure → confidence = "low" and suggest tutoring.
  PROMPT

  def initialize
    @chat_service = ::OpenAIChatService.new
    @rag_service = ::RAGService.new
  end

  def answer_question(question, student)
    # Check circuit breaker
    if ::CircuitBreakerService.safe_mode?
      return {
        answer: "I'm having trouble right now. This is a great moment to connect with your tutor.",
        confidence: "low",
        used_memories: []
      }
    end

    begin
      # Retrieve relevant context
      rag_result = @rag_service.retrieve_context(question, student)
      context = rag_result[:context]

      user_prompt = "Question:\n#{question}"

      response = @chat_service.chat(
        system_prompt: PROMPT_TEMPLATE,
        user_prompt: user_prompt,
        context: context.present? ? context : nil
      )

      {
        answer: response["answer"],
        confidence: response["confidence"] || "low",
        used_memories: rag_result[:memories]
      }
    rescue => e
      Rails.logger.error("ConversationalTutorService error: #{e.message}")
      Rails.logger.error(e.backtrace.first(5).join("\n")) if Rails.env.development?
      
      # Provide helpful error message if API key is missing
      if e.message.include?("API key not configured")
        {
          answer: "The AI features are not configured yet. Please set your OPENAI_API_KEY environment variable to use the chat feature.",
          confidence: "low",
          used_memories: []
        }
      else
        {
          answer: "I'm having trouble right now. This is a great moment to connect with your tutor.",
          confidence: "low",
          used_memories: []
        }
      end
    end
  end
end

