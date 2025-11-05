# System Patterns

## Architecture Overview
Rails backend with React frontend, using RAG (Retrieval Augmented Generation) for context-aware responses.

## Data Flow

### Session Ingestion → Memory Storage
```
Tutor Session → Transcript (JSON/CSV) → Summarizer Agent (GPT-4) → 
Structured Memory → Postgres + Embedding (pgvector) → Ready for RAG
```

### Question Answering Flow
```
Student Question → Embed Query → Vector Search (Top 3) → 
Context Assembly → Conversational Agent (GPT-4o-mini) → 
Answer + Confidence → Response
```

### Practice Flow
```
Start Practice → Select Skill → Get Next Problem (based on difficulty tier) → 
Student Answer → Validate (rules + LLM fallback) → 
Update Attempt → Recalculate Mastery → Adjust Difficulty → Next Problem
```

## Key Design Patterns

### 1. Memory-Based RAG
- **Vector Store**: pgvector with ivfflat index
- **Retrieval**: Top-K = 3, similarity threshold ≥ 0.72
- **Context Window**: ≤ 800 tokens
- **Embedding Model**: text-embedding-3-small

### 2. Adaptive Difficulty
- **Tiers**: Easy → Medium → Stretch
- **Progression Rules**:
  - ≥75% accuracy (last 5) → Increase difficulty
  - ≤50% accuracy (last 5) → Decrease difficulty
  - Stretch ≥60% twice → Master skill
  - Repeated Easy failures → Tutor review

### 3. Progress Calculation
- **Source of Truth**: Skill mastery
- **Formula**: `(mastered_skills / total_skills_for_goal) * 100`
- **Mastery Criteria**: Stretch tier ≥60% accuracy twice on different days

### 4. Goal Recommendation
- **Data Structure**: `next_goal_rules` table (from_goal_id, to_goal_id, priority)
- **Trigger**: When goal progress reaches 100%
- **Display**: Show recommended goals with priorities

## Component Relationships

### Models
- `User` → `Student` (has_one)
- `Student` → `Session` → `CompanionMemory` → `Embedding`
- `Student` → `Goal` → `GoalSkill` → `Skill`
- `Student` → `PracticeAttempt` → `PracticeItem` → `Skill`

### API Layer
- `/api/companion/chat` - RAG-powered Q&A
- `/api/practice/start` - Begin practice session
- `/api/practice/submit` - Submit answer and get next problem
- `/api/sessions/:id/summarize` - Process transcript
- `/api/companion/progress` - Get goals and skill progress

### Frontend Structure
- React mounted in Rails layout
- Context API for state management
- React Query for data fetching
- Components: CompanionPanel, PracticeModal, NudgeBanner

