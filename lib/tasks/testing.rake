namespace :test do
  desc "Setup test scenario for goal completion"
  task goal_completion: :environment do
    load 'lib/testing_helpers.rb'
    TestingHelpers.setup_test_scenario('goal_completion')
  end

  desc "Setup test scenario for retention nudge"
  task retention_nudge: :environment do
    load 'lib/testing_helpers.rb'
    TestingHelpers.setup_test_scenario('retention_nudge')
  end

  desc "Setup test scenario for multi-goal progress"
  task multi_goal: :environment do
    load 'lib/testing_helpers.rb'
    TestingHelpers.setup_test_scenario('multi_goal')
  end

  desc "Setup complete demo with all features"
  task demo: :environment do
    load 'lib/testing_helpers.rb'
    TestingHelpers.setup_test_scenario('complete_demo')
  end

  desc "Reset student progress to 0%"
  task reset_progress: :environment do
    student = Student.first
    if student
      student.practice_attempts.destroy_all
      student.goals.update_all(progress_pct: 0)
      puts "✅ Reset progress for #{student.name}"
    else
      puts "❌ No student found"
    end
  end

  desc "Master a specific skill for testing"
  task :master_skill, [:skill_id] => :environment do |_t, args|
    skill_id = args[:skill_id] || Skill.first&.id
    student = Student.first
    
    unless skill_id && student
      puts "❌ Usage: rake test:master_skill[skill_id]"
      puts "   Or ensure you have at least one student and skill"
      exit
    end
    
    skill = Skill.find(skill_id)
    practice_item = skill.practice_items.where(difficulty: :stretch).first
    
    unless practice_item
      practice_item = PracticeItem.create!(
        skill: skill,
        difficulty: :stretch,
        prompt: "Test question",
        answer: "Test answer",
        hint: "Test hint",
        explanation: "Test explanation"
      )
    end
    
    # Create mastery attempts (2 days, 60%+ accuracy each)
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
    
    # Recalculate goal progress
    Goal.joins(:goal_skills).where(goal_skills: { skill_id: skill.id }, student_id: student.id).find_each do |goal|
      goal.recalculate_progress!
    end
    
    puts "✅ Mastered skill: #{skill.name}"
    puts "   Student: #{student.name}"
    puts "   Mastered: #{skill.mastered_by?(student)}"
  end
end


