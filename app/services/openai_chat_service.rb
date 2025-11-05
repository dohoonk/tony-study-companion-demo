require_relative "openai_service"

class OpenAIChatService < OpenAIService
  def initialize
    super
    @model = ENV.fetch("OPENAI_CHAT_MODEL", "gpt-4o-mini")
  end

  def chat(system_prompt:, user_prompt:, context: nil)
    messages = [
      { role: "system", content: system_prompt }
    ]

    if context
      messages << { role: "user", content: "Relevant Context:\n#{context}" }
    end

    messages << { role: "user", content: user_prompt }

    response = make_request("/chat/completions", {
      model: @model,
      messages: messages,
      response_format: { type: "json_object" },
      temperature: 0.7
    })

    JSON.parse(response.dig("choices", 0, "message", "content"))
  end
end

