class PracticeAttempt < ApplicationRecord
  belongs_to :student
  belongs_to :practice_item

  # Recalculate goal progress when a practice attempt is created
  after_create :recalculate_related_goals

  scope :recent, -> { order(created_at: :desc) }
  scope :for_difficulty, ->(difficulty) { joins(:practice_item).where(practice_items: { difficulty: difficulty }) }
  scope :for_skill, ->(skill_id) { joins(:practice_item).where(practice_items: { skill_id: skill_id }) }

  def self.accuracy_for_last_n(student, difficulty, n = 5)
    attempts = for_difficulty(difficulty)
      .where(student: student)
      .recent
      .limit(n)

    return 0.0 if attempts.empty?

    correct_count = attempts.where(correct: true).count
    (correct_count.to_f / attempts.count * 100).round(2)
  end

  private

  def recalculate_related_goals
    # Find all goals that include this skill
    skill = practice_item.skill
    goals = Goal.joins(:goal_skills).where(goal_skills: { skill_id: skill.id }, student_id: student.id)
    
    # Recalculate progress for each goal
    goals.find_each do |goal|
      goal.recalculate_progress!
    end
  end
end
