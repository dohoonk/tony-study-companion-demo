class Api::Companion::ChatController < Api::BaseController
  def create
    question = params[:question]
    
    unless question.present?
      render json: { error: "Question is required" }, status: :bad_request
      return
    end

    begin
      service = ConversationalTutorService.new
      result = service.answer_question(question, current_student)
      render json: result
    rescue => e
      Rails.logger.error("Chat error: #{e.message}")
      render json: { 
        answer: "I'm having trouble right now. This is a great moment to connect with your tutor.",
        confidence: "low",
        used_memories: []
      }, status: :ok # Return 200 with low confidence rather than error
    end
  end
end

