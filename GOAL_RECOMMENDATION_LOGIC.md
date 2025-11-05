# Goal Recommendation Logic

## Overview

The goal recommendation system uses a **hybrid approach** combining:
1. **Database-driven rules** (curriculum mapping)
2. **Intelligent scoring** (student context and learning patterns)

## How It Works

### 1. Database Rules (Base Layer)

Goals are connected via `next_goal_rules` table:
- `from_goal_id`: The completed goal
- `to_goal_id`: The recommended goal
- `priority`: Lower number = higher priority (1 = most recommended)

**Example:**
```ruby
# Grade 10 Math → Grade 11 Functions (priority 1)
# Grade 10 Math → Algebra II Booster (priority 2)
# Grade 10 Math → Study Skills (priority 3)
```

### 2. Intelligent Scoring (Enhancement Layer)

The `GoalRecommendationService` scores each recommendation based on:

#### Scoring Factors:

| Factor | Score Impact | Description |
|--------|-------------|-------------|
| **Base Priority** | +10 per priority level | Database rule priority (lower = better) |
| **Already Completed** | -1000 | Strong penalty - don't recommend completed goals |
| **Same Subject Area** | +50 | Bonus for natural progression (Math → Math) |
| **Shared Skills** | +20 per skill | Bonus for overlapping skills already mastered |
| **Prerequisites Met** | +100 | All required skills already mastered |
| **Prerequisites Not Met** | -50 | Missing required skills |
| **In Progress** | +30 | Student already started this goal |
| **Student Struggled** | -30 | Penalty if student struggled with related skills |

### 3. Selection Process

```
1. Get all goals linked via NextGoalRule (ordered by priority)
2. Score each goal based on student context
3. Filter out goals with score <= 0 (e.g., already completed)
4. Sort by score (descending), then priority (ascending)
5. Return top recommendations
```

## Examples

### Example 1: Natural Progression
**Student completes:** "Grade 10 Math"
**Recommendations:**
- "Grade 11 Functions" (priority 1, same subject, prerequisites met) → **Score: ~1150**
- "Algebra II Booster" (priority 2, same subject) → **Score: ~1140**
- "Study Skills" (priority 3, different subject) → **Score: ~1100**

**Result:** Grade 11 Functions shown first (highest score)

### Example 2: Prerequisites Check
**Student completes:** "SAT Math"
**Recommendations:**
- "College Essays" (priority 1, prerequisites met) → **Score: ~1110**
- "AP Calculus" (priority 2, prerequisites NOT met - needs calculus) → **Score: ~1050**

**Result:** College Essays shown first (prerequisites bonus)

### Example 3: Student Context
**Student completes:** "Chemistry Basics"
**Recommendations:**
- "Physics" (priority 1, same subject, but student struggled with math prerequisites) → **Score: ~1120**
- "Chemistry Advanced" (priority 2, same subject, prerequisites met) → **Score: ~1130**

**Result:** Chemistry Advanced shown first (better fit despite lower priority)

## Configuration

### Adding New Rules

In `db/seeds.rb` or Rails console:
```ruby
# Create a rule
from_goal = Goal.find_by(name: "SAT Complete")
to_goal = Goal.find_by(name: "College Essays")

NextGoalRule.create!(
  from_goal: from_goal,
  to_goal: to_goal,
  priority: 1  # Lower = higher priority
)
```

### Customizing Scoring

Edit `app/services/goal_recommendation_service.rb`:
- Adjust score multipliers
- Add new scoring factors
- Implement analytics-based scoring (e.g., "popular with similar students")

## Subject Detection

The system automatically detects subject areas:
- **Math**: math, algebra, geometry, calculus, functions, trigonometry
- **Science**: chemistry, physics, biology, science
- **English**: english, literature, writing, essay
- **Test Prep**: sat, act, ap, test, exam

Goals in the same subject area get a bonus for natural progression.

## Future Enhancements

Potential improvements:
1. **Analytics-based**: Track which goals students actually choose after completion
2. **Machine Learning**: Learn from student success patterns
3. **Time-based**: Consider time since completion
4. **Difficulty matching**: Match student's proven difficulty level
5. **Interest-based**: Consider student preferences or past choices
6. **Tutor recommendations**: Incorporate tutor suggestions

## Testing

```ruby
# In Rails console
student = Student.first
completed_goal = student.goals.find_by(progress_pct: 100)

service = GoalRecommendationService.new(student)
recommendations = service.recommendations_for(completed_goal)

recommendations.each do |goal|
  scored = service.send(:score_goal, goal, completed_goal)
  puts "#{goal.name}: Score #{scored[:score]} (#{scored[:reasons].join(', ')})"
end
```


