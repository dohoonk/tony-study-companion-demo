# Service for intelligent goal recommendations
# Combines database rules with student context and learning patterns
class GoalRecommendationService
  def initialize(student)
    @student = student
  end

  # Get recommended goals for a completed goal with intelligent filtering
  def recommendations_for(completed_goal)
    # Get base recommendations from database rules
    base_recommendations = completed_goal.next_goal_rules_from
      .includes(:to_goal)
      .order(:priority)
      .map(&:to_goal)

    # Filter and rank recommendations intelligently
    base_recommendations
      .map { |goal| score_goal(goal, completed_goal) }
      .reject { |scored| scored[:score] <= 0 } # Remove goals that shouldn't be recommended
      .sort_by { |scored| [-scored[:score], scored[:priority]] } # Sort by score (desc), then priority (asc)
      .map { |scored| scored[:goal] }
  end

  # Score a goal based on various factors
  def score_goal(goal, completed_goal)
    score = 0
    reasons = []

    # Base priority from database rule
    rule = completed_goal.next_goal_rules_from.find_by(to_goal_id: goal.id)
    priority = rule&.priority || 999
    score += (1000 - priority) * 10 # Higher priority = higher score

    # Penalty: Already completed goals
    if goal.completed?
      score -= 1000
      reasons << "already_completed"
    end

    # Bonus: Natural progression (same subject area)
    if same_subject_area?(completed_goal, goal)
      score += 50
      reasons << "same_subject"
    end

    # Bonus: Related skills already mastered
    overlapping_skills = overlapping_skills_count(completed_goal, goal)
    if overlapping_skills > 0
      score += overlapping_skills * 20
      reasons << "shared_skills:#{overlapping_skills}"
    end

    # Bonus: Prerequisites already met
    if prerequisites_met?(goal)
      score += 100
      reasons << "prerequisites_met"
    else
      score -= 50
      reasons << "prerequisites_not_met"
    end

    # Bonus: Goal has some progress (student started it)
    if goal.progress_pct > 0 && goal.progress_pct < 100
      score += 30
      reasons << "in_progress"
    end

    # Bonus: Popular progression path (many students take this next)
    # This could be enhanced with analytics data in the future
    # For now, we'll use a simple heuristic based on goal names

    # Penalty: Goal requires skills student struggled with
    if student_struggled_with_skills?(goal)
      score -= 30
      reasons << "student_struggled"
    end

    {
      goal: goal,
      score: score,
      priority: priority,
      reasons: reasons
    }
  end

  private

  # Check if two goals are in the same subject area
  def same_subject_area?(goal1, goal2)
    # Simple heuristic: check if goal names share common subject keywords
    subjects = {
      math: ['math', 'algebra', 'geometry', 'calculus', 'functions', 'trigonometry'],
      science: ['chemistry', 'physics', 'biology', 'science'],
      english: ['english', 'literature', 'writing', 'essay'],
      test_prep: ['sat', 'act', 'ap', 'test', 'exam']
    }

    goal1_subject = detect_subject(goal1.name)
    goal2_subject = detect_subject(goal2.name)

    goal1_subject == goal2_subject && goal1_subject != :unknown
  end

  def detect_subject(goal_name)
    name_lower = goal_name.downcase
    
    return :math if ['math', 'algebra', 'geometry', 'calculus', 'functions', 'trigonometry'].any? { |s| name_lower.include?(s) }
    return :science if ['chemistry', 'physics', 'biology', 'science'].any? { |s| name_lower.include?(s) }
    return :english if ['english', 'literature', 'writing', 'essay'].any? { |s| name_lower.include?(s) }
    return :test_prep if ['sat', 'act', 'ap', 'test', 'exam'].any? { |s| name_lower.include?(s) }
    
    :unknown
  end

  # Count skills that overlap between two goals
  def overlapping_skills_count(goal1, goal2)
    (goal1.skills.pluck(:id) & goal2.skills.pluck(:id)).count
  end

  # Check if prerequisites are met (skills required for this goal are already mastered)
  def prerequisites_met?(goal)
    return true if goal.skills.empty?
    
    # If goal has skills, check if they're already mastered
    # or if they're prerequisites from other completed goals
    goal.skills.all? { |skill| skill.mastered_by?(@student) }
  end

  # Check if student struggled with skills in this goal
  def student_struggled_with_skills?(goal)
    goal.skills.any? do |skill|
      # Check practice attempts for this skill
      attempts = @student.practice_attempts
        .joins(:practice_item)
        .where(practice_items: { skill_id: skill.id })
        .where('practice_attempts.created_at > ?', 30.days.ago)
      
      return false if attempts.empty?
      
      accuracy = (attempts.where(correct: true).count.to_f / attempts.count) * 100
      accuracy < 50 # Struggled if accuracy < 50%
    end
  end
end


