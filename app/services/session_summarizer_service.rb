require_relative "openai_chat_service"

class SessionSummarizerService
  PROMPT_TEMPLATE = <<~PROMPT
    You are a warm, supportive learning coach. Convert the tutoring transcript into structured memory.
    Return ONLY valid JSON:

    {
      "topic": string,
      "skills_covered": string[],
      "misconceptions": string[],
      "context_text": string
    }
  PROMPT

  def initialize
    @chat_service = ::OpenAIChatService.new
    @model = ENV.fetch("OPENAI_SUMMARY_MODEL", "gpt-4")
  end

  def summarize(transcript)
    user_prompt = "Transcript:\n#{transcript}"

    response = @chat_service.chat(
      system_prompt: PROMPT_TEMPLATE,
      user_prompt: user_prompt
    )

    {
      topic: response["topic"],
      skills_covered: response["skills_covered"] || [],
      misconceptions: response["misconceptions"] || [],
      context_text: response["context_text"]
    }
  end
end

