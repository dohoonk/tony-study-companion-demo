# Testing Guide for Retention Features

This guide helps you quickly test the retention enhancement features.

## Quick Test Scenarios

### 1. Goal Completion with Recommendations

**Setup:**
```bash
rails test:goal_completion
```

**What it does:**
- Creates a test student (or uses existing)
- Creates a goal with a skill
- Creates recommended goals (2 goals with priorities)
- Masters the skill by creating practice attempts
- Goal reaches 100% completion

**Test:**
1. Login as `test@example.com` / `password123`
2. Check dashboard - you should see:
   - Goal marked as complete
   - "Next Goal Card" showing recommended goals
   - Recommendations sorted by priority

---

### 2. Retention Nudge (<3 sessions by Day 7)

**Setup:**
```bash
rails test:retention_nudge
```

**What it does:**
- Creates a student with first session 8 days ago
- Creates only 2 completed sessions (less than required 3)
- Triggers nudge condition

**Test:**
1. Login as `test@example.com` / `password123`
2. Check dashboard - you should see:
   - Yellow/orange nudge banner at top
   - Message about booking next session
   - Session count (2/3)
   - "Book Next Session" button

---

### 3. Multi-Goal Progress Tracking

**Setup:**
```bash
rails test:multi_goal
```

**What it does:**
- Creates 4 goals with different progress levels:
  - Goal 1: 45% (In Progress)
  - Goal 2: 85% (Almost Done)
  - Goal 3: 100% (Complete)
  - Goal 4: 10% (Just Started)

**Test:**
1. Login as `test@example.com` / `password123`
2. Check dashboard - you should see:
   - All 4 goals displayed
   - Different progress bars for each
   - Completed goal highlighted in green
   - Skills mastered count per goal

---

### 4. Complete Demo (All Features)

**Setup:**
```bash
rails test:demo
```

**What it does:**
- Sets up all features at once:
  - Completed goal with 3 recommendations
  - Retention nudge active
  - Multiple goals with progress

**Test:**
1. Login as `test@example.com` / `password123`
2. See all retention features working together

---

## Manual Testing Commands

### Reset Progress
```bash
rails test:reset_progress
```
Resets all practice attempts and goal progress to 0%.

### Master a Specific Skill
```bash
rails test:master_skill[1]
```
Masters skill ID 1 by creating the required practice attempts.

### Using Rails Console

```ruby
# Get student
student = Student.first

# Check if nudge should show
student.should_show_retention_nudge?

# Complete a goal manually
goal = student.goals.first
goal.update(progress_pct: 100)
goal.recalculate_progress!

# Check recommended goals
goal.recommended_goals

# Create practice attempts to master a skill
skill = Skill.first
practice_item = skill.practice_items.where(difficulty: :stretch).first

2.times do |day_offset|
  10.times do |i|
    PracticeAttempt.create!(
      student: student,
      practice_item: practice_item,
      correct: i < 6, # 60% accuracy
      student_answer: "answer",
      created_at: day_offset.days.ago
    )
  end
end

# Check if skill is mastered
skill.mastered_by?(student)

# Recalculate goal progress
goal.recalculate_progress!
```

---

## Testing Checklist

### Goal Completion Recommendations
- [ ] Goal reaches 100% → recommendations appear
- [ ] Recommendations are sorted by priority
- [ ] "Start Next Goal" button is visible
- [ ] Multiple recommendations display correctly

### Retention Nudge
- [ ] Nudge appears when <3 sessions by Day 7
- [ ] Nudge shows correct session count
- [ ] Nudge message is personalized
- [ ] "Book Next Session" button works

### Multi-Goal Progress
- [ ] All goals display simultaneously
- [ ] Progress bars show correct percentages
- [ ] Completed goals are highlighted in green
- [ ] Skills mastered count is accurate
- [ ] Progress updates when skills are mastered

---

## Common Test Accounts

After running seed data:
- **Maya**: `maya@example.com` / `password123` (has full seed data)
- **Test Student**: `test@example.com` / `password123` (created by test scenarios)

---

## Troubleshooting

**Nudge not showing?**
- Check: `student.should_show_retention_nudge?` in console
- Verify first session date is 7+ days ago
- Check completed sessions count < 3

**Recommendations not showing?**
- Verify goal is actually 100%: `goal.completed?`
- Check `NextGoalRule` exists: `goal.next_goal_rules_from`
- Verify recommended goals exist: `goal.recommended_goals`

**Progress not updating?**
- Run: `goal.recalculate_progress!`
- Check skill mastery: `skill.mastered_by?(student)`
- Verify practice attempts exist for stretch difficulty


