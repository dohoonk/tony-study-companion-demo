class Skill < ApplicationRecord
  has_many :goal_skills
  has_many :goals, through: :goal_skills
  has_many :practice_items
  has_many :practice_attempts, through: :practice_items

  def mastered_by?(student)
    # Stretch tier ≥ 60% accuracy twice on different days
    # Check if student has achieved 60%+ accuracy on stretch items at least twice on different days
    stretch_attempts = PracticeAttempt
      .joins(:practice_item)
      .where(student: student, practice_items: { skill_id: id, difficulty: :stretch })
      .order(:created_at)

    return false if stretch_attempts.empty?

    # Group attempts by day
    attempts_by_day = stretch_attempts.group_by { |a| a.created_at.to_date }
    
    # Find days where accuracy was ≥ 60%
    days_with_mastery = attempts_by_day.select do |day, day_attempts|
      correct_count = day_attempts.count { |a| a.correct }
      accuracy = (correct_count.to_f / day_attempts.count) * 100
      accuracy >= 60
    end

    # Need at least 2 different days with ≥ 60% accuracy
    days_with_mastery.count >= 2
  end

  def current_difficulty_for(student)
    # Get last 5 attempts for this skill
    recent_attempts = PracticeAttempt
      .joins(:practice_item)
      .where(student: student, practice_items: { skill_id: id })
      .order(created_at: :desc)
      .limit(5)
      .reverse

    return :easy if recent_attempts.empty?

    # Find the most common difficulty in recent attempts
    difficulties = recent_attempts.map { |a| a.practice_item.difficulty }
    difficulty_counts = difficulties.group_by(&:itself).transform_values(&:count)
    most_common = difficulty_counts.max_by { |_, count| count }&.first

    most_common || :easy
  end

  def accuracy_for(student, difficulty: nil)
    attempts = student.practice_attempts
      .joins(:practice_item)
      .where(practice_items: { skill_id: id })

    attempts = attempts.where(practice_items: { difficulty: difficulty }) if difficulty

    return 0.0 if attempts.empty?

    correct_count = attempts.where(correct: true).count
    (correct_count.to_f / attempts.count * 100).round(2)
  end
end
