# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create users and students
maya_user = User.find_or_create_by!(email: "maya@example.com") do |user|
  user.password = "password123"
end

maya = maya_user.student || Student.create!(
  user: maya_user,
  name: "Maya",
  grade: 10,
  school: "High School",
  preferences: {}
)

alex_user = User.find_or_create_by!(email: "alex@example.com") do |user|
  user.password = "password123"
end

alex = alex_user.student || Student.create!(
  user: alex_user,
  name: "Alex",
  grade: 10,
  school: "High School",
  preferences: {}
)

# Create skills
discriminant_skill = Skill.find_or_create_by!(name: "discriminant_interpretation") do |skill|
  skill.description = "Understanding what the discriminant b²-4ac tells us about quadratic equations"
end

factoring_skill = Skill.find_or_create_by!(name: "factoring_trinomials") do |skill|
  skill.description = "Factoring quadratic trinomials"
end

completing_square_skill = Skill.find_or_create_by!(name: "completing_square") do |skill|
  skill.description = "Solving quadratics by completing the square"
end

# Create practice items for discriminant_skill
discriminant_easy_items = [
  { prompt: "What does a negative discriminant mean?", answer: "No real solutions", hint: "Think about the square root of a negative number", explanation: "A negative discriminant means b²-4ac < 0, which means we'd need to take the square root of a negative number to solve. This has no real solutions." },
  { prompt: "What does a positive discriminant mean?", answer: "Two real solutions", hint: "Positive means we can take a square root", explanation: "A positive discriminant means b²-4ac > 0, so we get two real solutions when we use the quadratic formula." },
  { prompt: "What does a discriminant of zero mean?", answer: "One real solution", hint: "Zero means the square root is zero", explanation: "When b²-4ac = 0, the quadratic formula gives us -b/2a, which is a single real solution." },
  { prompt: "For the equation x² + 5x + 6 = 0, is the discriminant positive, negative, or zero?", answer: "Positive", hint: "Calculate b²-4ac where a=1, b=5, c=6", explanation: "b²-4ac = 25-24 = 1, which is positive." },
  { prompt: "If b²-4ac = -12, how many real solutions are there?", answer: "No real solutions", hint: "Negative discriminant", explanation: "A negative discriminant means no real solutions exist." },
  { prompt: "What does b²-4ac tell us about a quadratic equation?", answer: "Number and type of solutions", hint: "It's called the discriminant", explanation: "The discriminant tells us how many real solutions exist: positive = 2, zero = 1, negative = 0." }
]

discriminant_medium_items = [
  { prompt: "Compute the discriminant of x²+4x+7", answer: "-12 (no real solutions)", hint: "a=1, b=4, c=7. Calculate b²-4ac", explanation: "b²-4ac = 16-28 = -12. Negative means no real solutions." },
  { prompt: "Compute the discriminant of 2x²-5x+3", answer: "1 (two real solutions)", hint: "a=2, b=-5, c=3", explanation: "b²-4ac = 25-24 = 1. Positive means two real solutions." },
  { prompt: "For x²-6x+9=0, find the discriminant", answer: "0 (one real solution)", hint: "a=1, b=-6, c=9", explanation: "b²-4ac = 36-36 = 0. Zero means one real solution (x=3)." },
  { prompt: "What is the discriminant of 3x²+2x+1?", answer: "-8 (no real solutions)", hint: "Calculate b²-4ac", explanation: "b²-4ac = 4-12 = -8. Negative means no real solutions." },
  { prompt: "Find the discriminant of x²-8x+16", answer: "0 (one real solution)", hint: "Notice this might be a perfect square", explanation: "b²-4ac = 64-64 = 0. This is (x-4)²=0, so one solution at x=4." },
  { prompt: "Calculate b²-4ac for x²+10x+25", answer: "0 (one real solution)", hint: "This is a perfect square trinomial", explanation: "b²-4ac = 100-100 = 0. This is (x+5)²=0, so one solution at x=-5." }
]

discriminant_stretch_items = [
  { prompt: "Create a quadratic with no real solutions", answer: "Any where b²-4ac < 0", hint: "Make sure the discriminant is negative", explanation: "Examples: x²+2x+5 (discriminant = 4-20 = -16) or x²+4x+10 (discriminant = 16-40 = -24)" },
  { prompt: "Find a value of k so that x²+6x+k has exactly one real solution", answer: "k = 9", hint: "For one solution, discriminant must be zero", explanation: "b²-4ac = 36-4k = 0, so k = 9." },
  { prompt: "Given x²+px+16=0 has one solution, find p", answer: "p = ±8", hint: "One solution means discriminant is zero", explanation: "For one solution, p²-64 = 0, so p² = 64, meaning p = ±8." },
  { prompt: "Create a quadratic equation with discriminant -16", answer: "Any where b²-4ac = -16", hint: "Pick values that satisfy this", explanation: "Example: x²+2x+5 (4-20 = -16) or 2x²+4x+6 (16-48 = -32, not -16). Try x²+4x+8 (16-32 = -16)." },
  { prompt: "For what values of m does x²+mx+4 have real solutions?", answer: "m ≤ -4 or m ≥ 4", hint: "Discriminant must be non-negative", explanation: "For real solutions, m²-16 ≥ 0, so m² ≥ 16, meaning |m| ≥ 4." },
  { prompt: "Design a quadratic with discriminant 25", answer: "Any where b²-4ac = 25", hint: "Pick convenient values", explanation: "Example: x²+5x+0 (25-0 = 25) or x²-5x+0 (25-0 = 25)." }
]

[discriminant_easy_items, discriminant_medium_items, discriminant_stretch_items].each_with_index do |items, difficulty_index|
  items.each do |item_data|
    PracticeItem.find_or_create_by!(
      skill: discriminant_skill,
      prompt: item_data[:prompt]
    ) do |pi|
      pi.difficulty = difficulty_index
      pi.answer = item_data[:answer]
      pi.hint = item_data[:hint]
      pi.explanation = item_data[:explanation]
    end
  end
end

# Create goals
grade10_goal = Goal.find_or_create_by!(student: maya, name: "Grade 10 Math") do |goal|
  goal.progress_pct = 0
end

grade11_goal = Goal.find_or_create_by!(student: maya, name: "Grade 11 Functions") do |goal|
  goal.progress_pct = 0
end

study_skills_goal = Goal.find_or_create_by!(student: maya, name: "Study Skills") do |goal|
  goal.progress_pct = 0
end

# Link skills to goals
GoalSkill.find_or_create_by!(goal: grade10_goal, skill: discriminant_skill)
GoalSkill.find_or_create_by!(goal: grade10_goal, skill: factoring_skill)
GoalSkill.find_or_create_by!(goal: grade10_goal, skill: completing_square_skill)

# Create next goal rules
NextGoalRule.find_or_create_by!(from_goal: grade10_goal, to_goal: grade11_goal) do |rule|
  rule.priority = 1
end

NextGoalRule.find_or_create_by!(from_goal: grade10_goal, to_goal: study_skills_goal) do |rule|
  rule.priority = 2
end

# Helper method to create and embed a session with memory
def create_and_embed_session(student, occurred_at, subject, duration_minutes, transcript)
  session = Session.find_or_create_by!(
    student: student,
    occurred_at: occurred_at
  ) do |s|
    s.subject = subject
    s.duration_minutes = duration_minutes
    s.transcript = transcript
    s.status = :completed
    s.completed_at = occurred_at
  end

  # Only summarize if not already summarized and we have an API key
  if session.completed? && !session.summarized? && ENV["OPENAI_API_KEY"].present?
    begin
      summarizer = SessionSummarizerService.new
      embedding_service = OpenAIEmbeddingService.new

      # Summarize transcript
      summary = summarizer.summarize(session.transcript)

      # Create companion memory
      memory = CompanionMemory.find_or_create_by!(session: session) do |m|
        m.topic = summary[:topic]
        m.skills_covered = summary[:skills_covered] || []
        m.misconceptions = summary[:misconceptions] || []
        m.context_text = summary[:context_text]
      end

      # Generate and store embedding if not exists
      unless memory.embedding
        embedding_vector = embedding_service.generate_embedding(summary[:context_text])
        Embedding.find_or_create_by!(companion_memory: memory) do |e|
          e.embedding = embedding_vector
        end
      end

      # Update session status
      session.update(status: :summarized) unless session.summarized?
    rescue => e
      puts "Warning: Could not summarize session #{session.id}: #{e.message}"
      puts "   Make sure OPENAI_API_KEY is set in your .env file"
    end
  end

  session
end

# Create sample sessions for Maya with detailed transcripts
session1 = create_and_embed_session(
  maya,
  3.days.ago,
  "Grade 10 Math",
  55,
  <<~TRANSCRIPT
    Tutor: Hey Maya, how are you feeling about quadratic equations today?
    Student: I don't get this. I hate this. It's so confusing.
    Tutor: Your frustration makes sense. Let's slow down together. What specifically is confusing?
    Student: Why does b² - 4ac matter? Like, what's the point?
    Tutor: Great question! The discriminant, b²-4ac, tells us how many real solutions a quadratic equation has.
    Student: ... I still don't see it. Why would I care?
    Tutor: Well, think about it this way - if you're solving x²+4x+7=0, you'd calculate b²-4ac = 16-28 = -12. That negative number means something important.
    Student: OH — so negative means NO real roots. Like, you can't take the square root of a negative number in real numbers!
    Tutor: YES! That's exactly it. You worked for that insight. A negative discriminant means no real solutions exist.
    Student: Okay, so if it's positive, there are two solutions?
    Tutor: Exactly! And if it's zero?
    Student: One solution?
    Tutor: Perfect! You've got it now.
  TRANSCRIPT
)

session2 = create_and_embed_session(
  maya,
  1.day.ago,
  "Grade 10 Math",
  60,
  <<~TRANSCRIPT
    Tutor: Let's practice computing the discriminant on some real problems.
    Student: Okay, let's do it.
    Tutor: Start with x²+4x+7=0. What's the discriminant?
    Student: Let me see... a=1, b=4, c=7. So b²-4ac = 16-28 = -12
    Tutor: Perfect calculation! What does that negative number tell us?
    Student: No real solutions!
    Tutor: Exactly! You're getting it. Now try 2x²-5x+3=0
    Student: a=2, b=-5, c=3. So b²-4ac = 25-24 = 1. That's positive, so two solutions.
    Tutor: Great! And what about x²-6x+9=0?
    Student: b²-4ac = 36-36 = 0. So one solution!
    Tutor: Excellent work today! You've really mastered the discriminant concept.
  TRANSCRIPT
)

session3 = create_and_embed_session(
  maya,
  5.days.ago,
  "Grade 10 Math",
  50,
  <<~TRANSCRIPT
    Tutor: Today we're going to work on factoring quadratic trinomials. Remember how we did this last week?
    Student: Kind of... I remember something about finding two numbers that multiply to c and add to b.
    Tutor: Yes! That's the pattern for x²+bx+c. Let's try x²+7x+12.
    Student: So I need two numbers that multiply to 12 and add to 7... that's 3 and 4!
    Tutor: Perfect! So what's the factored form?
    Student: (x+3)(x+4)?
    Tutor: Yes! Let's check: (x+3)(x+4) = x²+7x+12. Perfect!
    Student: Okay, that makes sense. Can we try a harder one?
    Tutor: Sure! Try x²-5x+6.
    Student: Need two numbers that multiply to 6 and add to -5... that's -2 and -3!
    Tutor: Excellent! You're really getting the hang of this.
  TRANSCRIPT
)

# Create demo account with SAT, Math 12, English 12 goals
demo_user = User.find_or_create_by!(email: "demo@example.com") do |user|
  user.password = "password123"
end

demo_student = demo_user.student || Student.create!(
  user: demo_user,
  name: "Demo Student",
  grade: 12,
  school: "High School",
  preferences: {}
)

# Create main goals: SAT, Math 12, English 12
sat_goal = Goal.find_or_create_by!(student: demo_student, name: "SAT") do |goal|
  goal.progress_pct = 0
end

math12_goal = Goal.find_or_create_by!(student: demo_student, name: "Math 12") do |goal|
  goal.progress_pct = 0
end

english12_goal = Goal.find_or_create_by!(student: demo_student, name: "English 12") do |goal|
  goal.progress_pct = 0
end

# Create target goals: College Essays, Study Skills, AP Prep
college_essays_goal = Goal.find_or_create_by!(student: demo_student, name: "College Essays") do |goal|
  goal.progress_pct = 0
end

study_skills_goal = Goal.find_or_create_by!(student: demo_student, name: "Study Skills") do |goal|
  goal.progress_pct = 0
end

ap_prep_goal = Goal.find_or_create_by!(student: demo_student, name: "AP Prep") do |goal|
  goal.progress_pct = 0
end

# Create next goal rules: when SAT, Math 12, or English 12 are completed,
# suggest College Essays, Study Skills, and AP Prep
[sat_goal, math12_goal, english12_goal].each do |from_goal|
  # College Essays (priority 1 - highest priority)
  NextGoalRule.find_or_create_by!(from_goal: from_goal, to_goal: college_essays_goal) do |rule|
    rule.priority = 1
  end

  # Study Skills (priority 2)
  NextGoalRule.find_or_create_by!(from_goal: from_goal, to_goal: study_skills_goal) do |rule|
    rule.priority = 2
  end

  # AP Prep (priority 3)
  NextGoalRule.find_or_create_by!(from_goal: from_goal, to_goal: ap_prep_goal) do |rule|
    rule.priority = 3
  end
end

# Create separate demo account for Chemistry goal
chemistry_demo_user = User.find_or_create_by!(email: "chemistry-demo@example.com") do |user|
  user.password = "password123"
end

chemistry_demo_student = chemistry_demo_user.student || Student.create!(
  user: chemistry_demo_user,
  name: "Chemistry Demo Student",
  grade: 11,
  school: "High School",
  preferences: {}
)

# Create Chemistry goal
chemistry_goal = Goal.find_or_create_by!(student: chemistry_demo_student, name: "Chemistry") do |goal|
  goal.progress_pct = 0
end

# Create target goals for Chemistry: Physics and STEM Subjects
physics_goal = Goal.find_or_create_by!(student: chemistry_demo_student, name: "Physics") do |goal|
  goal.progress_pct = 0
end

stem_subjects_goal = Goal.find_or_create_by!(student: chemistry_demo_student, name: "STEM Subjects") do |goal|
  goal.progress_pct = 0
end

# Create next goal rules: when Chemistry is completed, suggest Physics and STEM Subjects
NextGoalRule.find_or_create_by!(from_goal: chemistry_goal, to_goal: physics_goal) do |rule|
  rule.priority = 1
end

NextGoalRule.find_or_create_by!(from_goal: chemistry_goal, to_goal: stem_subjects_goal) do |rule|
  rule.priority = 2
end

puts "Seed data created successfully!"
puts "Created users: #{User.count}"
puts "Created students: #{Student.count}"
puts "Created skills: #{Skill.count}"
puts "Created practice items: #{PracticeItem.count}"
puts "Created goals: #{Goal.count}"
puts "Created sessions: #{Session.count}"
puts "Created companion memories: #{CompanionMemory.count}"
puts "Created embeddings: #{Embedding.count}"

if ENV["OPENAI_API_KEY"].blank?
  puts "\n⚠️  Note: Sessions were created but not summarized/embedded."
  puts "   Add OPENAI_API_KEY to your .env file and run 'rails db:seed' again to enable AI memory."
else
  puts "\n✅ Sessions have been summarized and embedded for AI retrieval!"
end
