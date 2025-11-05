class Goal < ApplicationRecord
  belongs_to :student
  has_many :goal_skills
  has_many :skills, through: :goal_skills
  has_many :next_goal_rules_from, class_name: "NextGoalRule", foreign_key: "from_goal_id"
  has_many :next_goal_rules_to, class_name: "NextGoalRule", foreign_key: "to_goal_id"
  has_many :recommended_goals, through: :next_goal_rules_from, source: :to_goal

  def recalculate_progress!
    total_skills = skills.count
    return 0 if total_skills.zero?

    mastered_skills = skills.count { |skill| skill.mastered_by?(student) }
    update(progress_pct: (mastered_skills.to_f / total_skills * 100).round)
  end

  def completed?
    progress_pct >= 100
  end
end
