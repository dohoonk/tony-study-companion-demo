# Active Context

## Current Focus
Initial implementation of AI Study Companion from scratch. Building MVP to demonstrate:
1. Memory-based RAG responses
2. Adaptive practice engine
3. Goal progression and recommendations
4. Tutor handoff mechanism

## Recent Decisions
- **Auth**: User model with has_one :student (Devise optional for demo)
- **React Setup**: Rails 7 + esbuild
- **Session Ingestion**: Admin upload + API endpoint (JSON format)
- **Goal Recommendations**: DB table `next_goal_rules` for flexibility
- **Progress**: Skill mastery-based (Stretch ≥60% twice)
- **Validation**: Rules first, LLM fallback, tutor flag if ambiguous

## Implementation Phases
1. ✅ Project setup and Memory Bank
2. 🔄 Rails app initialization
3. ⏳ Database schema and models
4. ⏳ OpenAI service integration
5. ⏳ RAG implementation
6. ⏳ Practice engine
7. ⏳ React frontend
8. ⏳ Seed data
9. ⏳ Polish and deploy

## Key Implementation Details

### Session Transcript Format
```json
{
  "student_external_id": "maya-001",
  "subject": "Grade 10 Math",
  "duration_minutes": 55,
  "transcript": "Tutor: ... Student: ...",
  "occurred_at": "2025-10-15T22:00:00Z"
}
```

### Practice Validation Priority
1. Pattern/rule check (e.g., verify b²-4ac < 0)
2. LLM validator with rubric
3. Flag for tutor review if ambiguous

### Nudge Logic
- Anchor: First session's `occurred_at`
- Condition: < 3 completed sessions by Day 7
- Display: Once/day until booked or dismissed

## Next Steps
1. Initialize Rails 7 app
2. Set up pgvector extension
3. Create all migrations
4. Build models with associations
5. Implement OpenAI service classes

