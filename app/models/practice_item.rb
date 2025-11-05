class PracticeItem < ApplicationRecord
  belongs_to :skill
  has_many :practice_attempts

  enum :difficulty, {
    easy: 0,
    medium: 1,
    stretch: 2
  }

  def validate_answer(student_answer)
    # Pattern/rule check first
    if pattern_match?(student_answer)
      return { correct: true, explanation: explanation }
    end

    # LLM validator fallback (will be implemented in service)
    { needs_validation: true, student_answer: student_answer }
  end

  private

  def pattern_match?(student_answer)
    # For discriminant questions, check if answer indicates no real solutions
    # This is a simplified example - would need more sophisticated pattern matching
    case answer.downcase
    when /no real/i, /no solution/i, /negative/i
      student_answer.downcase.match?(/no real|no solution|negative/i)
    else
      # Simple equality check for numeric answers
      normalize_answer(student_answer) == normalize_answer(answer)
    end
  end

  def normalize_answer(text)
    text.to_s.downcase.strip.gsub(/\s+/, " ")
  end
end
