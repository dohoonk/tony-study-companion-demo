class DemoController < ApplicationController
  before_action :require_login
  
  def show
    @student = current_user&.student
    @goals = @student&.goals || []
    @sessions = @student&.sessions || []
    @should_show_nudge = @student&.should_show_retention_nudge? || false
  end

  def setup_goal_completion
    student = current_user.student
    return redirect_to demo_path, alert: "No student found" unless student

    # Find or create a goal
    goal = student.goals.first || Goal.create!(
      student: student,
      name: "Test Goal - Math",
      progress_pct: 0
    )

    # Add skill to goal
    skill = Skill.first || Skill.create!(
      name: "test_skill",
      description: "Test skill for demo"
    )
    GoalSkill.find_or_create_by!(goal: goal, skill: skill)

    # Create recommended goals
    rec_goal1 = Goal.find_or_create_by!(student: student, name: "Recommended Goal 1") do |g|
      g.progress_pct = 0
    end
    rec_goal2 = Goal.find_or_create_by!(student: student, name: "Recommended Goal 2") do |g|
      g.progress_pct = 0
    end

    NextGoalRule.find_or_create_by!(from_goal: goal, to_goal: rec_goal1) { |r| r.priority = 1 }
    NextGoalRule.find_or_create_by!(from_goal: goal, to_goal: rec_goal2) { |r| r.priority = 2 }

    # Create practice item
    practice_item = PracticeItem.find_or_create_by!(skill: skill, prompt: "Test question") do |pi|
      pi.difficulty = :stretch
      pi.answer = "Test answer"
      pi.hint = "Test hint"
      pi.explanation = "Test explanation"
    end

    # Master the skill (2 days, 60%+ accuracy each)
    2.times do |day_offset|
      10.times do |i|
        PracticeAttempt.create!(
          student: student,
          practice_item: practice_item,
          correct: i < 6,
          student_answer: "answer",
          created_at: day_offset.days.ago
        )
      end
    end

    goal.recalculate_progress!

    redirect_to demo_path, notice: "✅ Goal completion test setup! Goal '#{goal.name}' is now #{goal.progress_pct}% complete."
  end

  def setup_retention_nudge
    student = current_user.student
    return redirect_to demo_path, alert: "No student found" unless student

    student.setup_retention_nudge_test!(days_ago: 8, sessions_count: 2)

    redirect_to demo_path, notice: "✅ Retention nudge test setup! Should show nudge banner."
  end

  def setup_multi_goal
    student = current_user.student
    return redirect_to demo_path, alert: "No student found" unless student

    goals_data = [
      { name: "Goal 1 - In Progress", progress: 45 },
      { name: "Goal 2 - Almost Done", progress: 85 },
      { name: "Goal 3 - Complete", progress: 100 },
      { name: "Goal 4 - Just Started", progress: 10 }
    ]

    goals_data.each do |data|
      goal = Goal.find_or_create_by!(student: student, name: data[:name]) do |g|
        g.progress_pct = data[:progress]
      end

      skill = Skill.find_or_create_by!(name: "skill_#{data[:name].downcase.gsub(' ', '_')}") do |s|
        s.description = "Skill for #{data[:name]}"
      end

      GoalSkill.find_or_create_by!(goal: goal, skill: skill)

      practice_item = PracticeItem.find_or_create_by!(skill: skill, prompt: "Question for #{data[:name]}") do |pi|
        pi.difficulty = :stretch
        pi.answer = "Answer"
        pi.hint = "Hint"
        pi.explanation = "Explanation"
      end

      if data[:progress] >= 100
        2.times do |day_offset|
          10.times do |i|
            PracticeAttempt.create!(
              student: student,
              practice_item: practice_item,
              correct: i < 6,
              student_answer: "answer",
              created_at: day_offset.days.ago
            )
          end
        end
      end

      goal.recalculate_progress!
    end

    redirect_to demo_path, notice: "✅ Multi-goal test setup! Created #{goals_data.count} goals with different progress levels."
  end

  def setup_complete_demo
    student = current_user.student
    return redirect_to demo_path, alert: "No student found" unless student

    # Setup goal completion
    goal = Goal.find_or_create_by!(student: student, name: "Completed Goal") do |g|
      g.progress_pct = 0
    end

    skill = Skill.find_or_create_by!(name: "demo_skill") do |s|
      s.description = "Demo skill"
    end

    GoalSkill.find_or_create_by!(goal: goal, skill: skill)

    ["Next Goal A", "Next Goal B", "Next Goal C"].each_with_index do |name, idx|
      rec_goal = Goal.find_or_create_by!(student: student, name: name) do |g|
        g.progress_pct = 0
      end
      NextGoalRule.find_or_create_by!(from_goal: goal, to_goal: rec_goal) { |r| r.priority = idx + 1 }
    end

    practice_item = PracticeItem.find_or_create_by!(skill: skill, prompt: "Demo question") do |pi|
      pi.difficulty = :stretch
      pi.answer = "Answer"
      pi.hint = "Hint"
      pi.explanation = "Explanation"
    end

    2.times do |day_offset|
      10.times do |i|
        PracticeAttempt.create!(
          student: student,
          practice_item: practice_item,
          correct: i < 6,
          student_answer: "answer",
          created_at: day_offset.days.ago
        )
      end
    end

    goal.recalculate_progress!

    # Setup retention nudge
    student.setup_retention_nudge_test!(days_ago: 8, sessions_count: 2)

    redirect_to demo_path, notice: "✅ Complete demo setup! All features are ready to test."
  end

  def reset_all
    student = current_user.student
    return redirect_to demo_path, alert: "No student found" unless student

    student.practice_attempts.destroy_all
    student.goals.update_all(progress_pct: 0)
    student.sessions.destroy_all

    redirect_to demo_path, notice: "✅ All progress reset! Ready for fresh testing."
  end

  def complete_goal
    student = current_user.student
    return redirect_to demo_path, alert: "No student found" unless student

    goal_id = params[:goal_id]
    goal = student.goals.find(goal_id)
    
    # Master all skills in the goal
    goal.skills.each do |skill|
      practice_item = skill.practice_items.where(difficulty: :stretch).first
      
      unless practice_item
        practice_item = PracticeItem.create!(
          skill: skill,
          difficulty: :stretch,
          prompt: "Question for #{skill.name}",
          answer: "Answer",
          hint: "Hint",
          explanation: "Explanation"
        )
      end

      # Create mastery attempts
      2.times do |day_offset|
        10.times do |i|
          PracticeAttempt.create!(
            student: student,
            practice_item: practice_item,
            correct: i < 6,
            student_answer: "answer",
            created_at: day_offset.days.ago
          )
        end
      end
    end

    goal.recalculate_progress!

    redirect_to demo_path, notice: "✅ Goal '#{goal.name}' completed! Progress: #{goal.progress_pct}%"
  end
end


