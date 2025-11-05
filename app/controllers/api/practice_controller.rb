class Api::PracticeController < Api::BaseController
  def start
    skill_id = params[:skill_id]
    skill = Skill.find(skill_id)

    service = PracticeEngineService.new
    problem = service.get_next_problem(current_student, skill)

    unless problem
      render json: { error: "No practice items available" }, status: :not_found
      return
    end

    # Create a lightweight practice session (tracked via attempts)
    render json: {
      practice_session_id: SecureRandom.uuid, # Temporary session ID
      problem: {
        id: problem.id,
        prompt: problem.prompt,
        hint: problem.hint
      }
    }
  end

  def submit
    practice_item_id = params[:practice_item_id]
    student_answer = params[:student_answer]

    practice_item = PracticeItem.find(practice_item_id)

    service = PracticeEngineService.new
    result = service.submit_answer(current_student, practice_item, student_answer)

    # Recalculate goal progress
    skill = practice_item.skill
    skill.goals.each { |goal| goal.recalculate_progress! }

    render json: result
  rescue => e
    Rails.logger.error("Practice submission error: #{e.message}")
    render json: { error: "Unable to process answer" }, status: :internal_server_error
  end
end

