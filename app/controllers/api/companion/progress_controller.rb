class Api::Companion::ProgressController < Api::BaseController
  def show
    goals = current_student.goals.includes(
      :skills,
      next_goal_rules_from: :to_goal
    )

    goals_data = goals.map do |goal|
      goal.recalculate_progress! # Ensure progress is up to date
      
      goal_data = {
        id: goal.id,
        name: goal.name,
        progress_pct: goal.progress_pct,
        completed: goal.completed?,
        skills: goal.skills.map do |skill|
          {
            id: skill.id,
            name: skill.name,
            mastered: skill.mastered_by?(current_student)
          }
        end
      }

      # Add recommended goals if this goal is completed
      if goal.completed?
        # Use intelligent recommendation service
        recommendation_service = GoalRecommendationService.new(current_student)
        recommended_goals = recommendation_service.recommendations_for(goal)
        
        goal_data[:recommended_goals] = recommended_goals.map do |rec_goal|
          rule = goal.next_goal_rules_from.find_by(to_goal_id: rec_goal.id)
          {
            id: rec_goal.id,
            name: rec_goal.name,
            priority: rule&.priority || 999,
            progress_pct: rec_goal.progress_pct,
            already_started: rec_goal.progress_pct > 0
          }
        end if recommended_goals.any?
      end

      goal_data
    end

    render json: { goals: goals_data }
  end
end

