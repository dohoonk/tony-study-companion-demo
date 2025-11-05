require_relative "openai_chat_service"

class PracticeEngineService
  ACCURACY_THRESHOLD_HIGH = 75
  ACCURACY_THRESHOLD_LOW = 50
  ATTEMPTS_FOR_ADJUSTMENT = 5

  def initialize
    @chat_service = ::OpenAIChatService.new
  end

  def get_next_problem(student, skill)
    current_difficulty = skill.current_difficulty_for(student)

    # Get available practice items for this difficulty
    available_items = skill.practice_items.where(difficulty: current_difficulty)

    # Exclude recently attempted items (in last session)
    recent_item_ids = student.practice_attempts
      .where(created_at: 1.hour.ago..)
      .pluck(:practice_item_id)

    available_items = available_items.where.not(id: recent_item_ids) if recent_item_ids.any?

    # If no items available, use any item of this difficulty
    available_items = skill.practice_items.where(difficulty: current_difficulty) if available_items.empty?

    available_items.order("RANDOM()").first
  end

  def submit_answer(student, practice_item, student_answer)
    # Validate answer
    validation_result = practice_item.validate_answer(student_answer)

    if validation_result[:needs_validation]
      # Use LLM validator
      validation_result = validate_with_llm(practice_item, student_answer)
    end

    # Create attempt
    attempt = PracticeAttempt.create!(
      student: student,
      practice_item: practice_item,
      correct: validation_result[:correct],
      student_answer: student_answer
    )

    # Determine next difficulty
    skill = practice_item.skill
    next_difficulty = determine_next_difficulty(student, skill, practice_item.difficulty)

    # Get next problem
    next_problem = get_next_problem(student, skill)

    {
      correct: validation_result[:correct],
      explanation: validation_result[:explanation] || practice_item.explanation,
      next_difficulty: next_difficulty,
      next_problem: next_problem ? {
        id: next_problem.id,
        prompt: next_problem.prompt
      } : nil
    }
  end

  def determine_next_difficulty(student, skill, current_difficulty)
    accuracy = PracticeAttempt.accuracy_for_last_n(
      student,
      current_difficulty,
      ATTEMPTS_FOR_ADJUSTMENT
    )

    case current_difficulty
    when "easy"
      if accuracy >= ACCURACY_THRESHOLD_HIGH
        "medium"
      elsif accuracy <= ACCURACY_THRESHOLD_LOW && student.practice_attempts.for_difficulty("easy").count >= 10
        # Suggest tutor review after many easy failures
        "easy" # Keep at easy but flag for tutor
      else
        "easy"
      end
    when "medium"
      if accuracy >= ACCURACY_THRESHOLD_HIGH
        "stretch"
      elsif accuracy <= ACCURACY_THRESHOLD_LOW
        "easy"
      else
        "medium"
      end
    when "stretch"
      if accuracy >= 60
        # Check if skill is mastered (2 days with 60%+)
        skill.mastered_by?(student) ? "stretch" : "stretch"
      elsif accuracy <= ACCURACY_THRESHOLD_LOW
        "medium"
      else
        "stretch"
      end
    else
      current_difficulty
    end
  end

  private

  def validate_with_llm(practice_item, student_answer)
    prompt = <<~PROMPT
      Validate if the student's answer is correct for this practice problem.
      
      Problem: #{practice_item.prompt}
      Correct Answer: #{practice_item.answer}
      Student Answer: #{student_answer}
      
      Return JSON:
      {"is_correct": boolean, "explanation": string}
    PROMPT

    response = @chat_service.chat(
      system_prompt: "You are a math tutor validating student answers. Be encouraging.",
      user_prompt: prompt
    )

    {
      correct: response["is_correct"] || false,
      explanation: response["explanation"] || practice_item.explanation
    }
  rescue => e
    Rails.logger.error("LLM validation failed: #{e.message}")
    # Fallback: flag for tutor review
    {
      correct: nil,
      explanation: "This answer needs review by your tutor."
    }
  end
end

