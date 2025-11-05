# Development testing helpers for AI Study Companion
# Usage: rails runner "load 'lib/testing_helpers.rb'; TestingHelpers.setup_test_scenario('goal_completion')"

module TestingHelpers
  def self.setup_test_scenario(scenario)
    case scenario.to_s
    when 'goal_completion'
      setup_goal_completion_test
    when 'retention_nudge'
      setup_retention_nudge_test
    when 'multi_goal'
      setup_multi_goal_test
    when 'complete_demo'
      setup_complete_demo
    else
      puts "Unknown scenario: #{scenario}"
      puts "Available scenarios: goal_completion, retention_nudge, multi_goal, complete_demo"
    end
  end

  private

  def self.setup_goal_completion_test
    student = Student.first || create_test_student
    goal = student.goals.first || Goal.create!(student: student, name: "Test Goal", progress_pct: 0)
    
    # Add skills to goal
    skill = Skill.first || Skill.create!(name: "test_skill", description: "Test skill")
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
    
    # Create practice items for the skill
    practice_item = PracticeItem.find_or_create_by!(skill: skill, prompt: "Test question") do |pi|
      pi.difficulty = :stretch
      pi.answer = "Test answer"
      pi.hint = "Test hint"
      pi.explanation = "Test explanation"
    end
    
    # Master the skill by creating successful stretch attempts
    puts "Creating practice attempts to master skill..."
    2.times do |day_offset|
      date = day_offset.days.ago
      # Create 10 attempts on each day with 60%+ accuracy (at least 6 correct)
      10.times do |i|
        PracticeAttempt.create!(
          student: student,
          practice_item: practice_item,
          correct: i < 6, # 6 correct out of 10 = 60%
          student_answer: "answer",
          created_at: date
        )
      end
      puts "Created 10 attempts for day #{day_offset} days ago"
    end
    
    goal.recalculate_progress!
    puts "\n✅ Goal completion test setup complete!"
    puts "   Goal: #{goal.name}"
    puts "   Progress: #{goal.progress_pct}%"
    puts "   Completed: #{goal.completed?}"
    puts "   Recommended goals: #{goal.recommended_goals.count}"
    puts "\n   Login as: #{student.user.email} / password123"
  end

  def self.setup_retention_nudge_test
    student = Student.first || create_test_student
    
    # Create first session 8 days ago (past Day 7)
    first_session = student.sessions.order(:occurred_at).first
    if first_session
      first_session.update!(occurred_at: 8.days.ago, status: :completed, completed_at: 8.days.ago)
    else
      Session.create!(
        student: student,
        subject: "Test Subject",
        duration_minutes: 60,
        transcript: "Test transcript",
        occurred_at: 8.days.ago,
        status: :completed,
        completed_at: 8.days.ago
      )
    end
    
    # Create only 2 completed sessions (less than 3)
    if student.sessions.where(status: :completed).count < 2
      Session.create!(
        student: student,
        subject: "Test Subject",
        duration_minutes: 60,
        transcript: "Test transcript",
        occurred_at: 6.days.ago,
        status: :completed,
        completed_at: 6.days.ago
      )
    end
    
    puts "\n✅ Retention nudge test setup complete!"
    puts "   First session: #{student.first_session_date}"
    puts "   Days since first: #{((Time.current - student.first_session_date) / 1.day).round}"
    puts "   Completed sessions: #{student.completed_sessions_count}"
    puts "   Should show nudge: #{student.should_show_retention_nudge?}"
    puts "\n   Login as: #{student.user.email} / password123"
  end

  def self.setup_multi_goal_test
    student = Student.first || create_test_student
    
    # Create multiple goals with different progress levels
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
      
      # Add skills and set mastery to match progress
      skill = Skill.find_or_create_by!(name: "skill_#{data[:name].downcase.gsub(' ', '_')}") do |s|
        s.description = "Skill for #{data[:name]}"
      end
      
      GoalSkill.find_or_create_by!(goal: goal, skill: skill)
      
      # Create practice items
      practice_item = PracticeItem.find_or_create_by!(skill: skill, prompt: "Question for #{data[:name]}") do |pi|
        pi.difficulty = :stretch
        pi.answer = "Answer"
        pi.hint = "Hint"
        pi.explanation = "Explanation"
      end
      
      # If goal is complete, master the skill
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
    
    puts "\n✅ Multi-goal test setup complete!"
    puts "   Created #{goals_data.count} goals with different progress levels"
    puts "\n   Login as: #{student.user.email} / password123"
  end

  def self.setup_complete_demo
    student = Student.first || create_test_student
    
    # Create a completed goal with recommendations
    completed_goal = Goal.find_or_create_by!(student: student, name: "Completed Goal") do |g|
      g.progress_pct = 0
    end
    
    skill = Skill.find_or_create_by!(name: "demo_skill") do |s|
      s.description = "Demo skill"
    end
    
    GoalSkill.find_or_create_by!(goal: completed_goal, skill: skill)
    
    # Create recommended goals
    ["Next Goal A", "Next Goal B", "Next Goal C"].each_with_index do |name, idx|
      rec_goal = Goal.find_or_create_by!(student: student, name: name) do |g|
        g.progress_pct = 0
      end
      NextGoalRule.find_or_create_by!(from_goal: completed_goal, to_goal: rec_goal) { |r| r.priority = idx + 1 }
    end
    
    # Master the skill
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
    
    completed_goal.recalculate_progress!
    
    # Setup retention nudge
    Session.create!(
      student: student,
      subject: "Demo Subject",
      duration_minutes: 60,
      transcript: "Demo transcript",
      occurred_at: 8.days.ago,
      status: :completed,
      completed_at: 8.days.ago
    ) unless student.sessions.any?
    
    puts "\n✅ Complete demo setup ready!"
    puts "   - Completed goal with 3 recommendations"
    puts "   - Retention nudge active (<3 sessions, Day 7+)"
    puts "   - Multi-goal progress tracking"
    puts "\n   Login as: #{student.user.email} / password123"
  end

  def self.create_test_student
    user = User.find_or_create_by!(email: "test@example.com") do |u|
      u.password = "password123"
    end
    
    user.student || Student.create!(
      user: user,
      name: "Test Student",
      grade: 10,
      school: "Test School",
      preferences: {}
    )
  end
end


