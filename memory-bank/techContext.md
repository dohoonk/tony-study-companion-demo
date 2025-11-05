# Technical Context

## Tech Stack

### Backend
- **Framework**: Ruby on Rails 7
- **Database**: PostgreSQL with pgvector extension
- **Vector Index**: ivfflat (pgvector)
- **Authentication**: Session-based (Devise optional)

### Frontend
- **Framework**: React
- **Build Tool**: esbuild (Rails 7 default)
- **State Management**: React Context + React Query
- **Mounting**: Embedded in Rails layout

### AI/LLM Services
- **Chat & Reasoning**: GPT-4o-mini (`gpt-4o-mini`)
- **Summarization**: GPT-4 (`gpt-4`)
- **Embeddings**: text-embedding-3-small
- **Provider**: OpenAI API

### Infrastructure
- **Deployment**: Heroku
- **Database**: Heroku Postgres (Hobby/Basic tier minimum)
- **Logging**: Rails.logger + optional Sentry/Honeybadger

## Environment Variables
```bash
OPENAI_API_KEY=sk-...
OPENAI_SUMMARY_MODEL=gpt-4
OPENAI_CHAT_MODEL=gpt-4o-mini
OPENAI_EMBED_MODEL=text-embedding-3-small
DEMO_MODE=true
```

## Dependencies

### Key Gems
- `pg` - PostgreSQL adapter
- `pgvector` - Vector database support
- `faraday` - HTTP client for OpenAI
- `rack-attack` - Rate limiting
- `devise` - Optional authentication

### Node Packages
- `react` - UI library
- `react-dom` - React DOM bindings
- `react-query` - Data fetching
- `@types/react` - TypeScript types (if using TS)

## Database Schema

### Core Tables
- `users` - Authentication (Devise optional)
- `students` - Learning profile (belongs_to :user)
- `sessions` - Tutoring sessions
- `companion_memories` - Summarized session memories
- `embeddings` - Vector embeddings (pgvector)
- `goals` - Academic goals
- `skills` - Learning skills
- `goal_skills` - Goal-Skill mapping
- `practice_items` - Practice problems
- `practice_attempts` - Student attempts
- `next_goal_rules` - Goal progression rules

### Key Indexes
- Vector index on `embeddings.embedding` (ivfflat)
- Indexes on foreign keys
- Indexes on frequently queried fields (student_id, skill_id, etc.)

## API Authentication
- **Demo**: Session cookie (CSRF-protected)
- **Production**: Session-based, current_user → current_user.student
- **External API**: HMAC signed header or static API key (env)

## Error Handling Strategy
- **Retries**: Exponential backoff (max 3 attempts) for OpenAI calls
- **Rate Limiting**: rack-attack (60 chat hits / 15 min per user)
- **Circuit Breaker**: Cache "LLM_DOWN" flag for 5 min after failures
- **Graceful Degradation**: Safe mode when OpenAI failing

## Development Setup
1. Rails 7 with esbuild
2. PostgreSQL with pgvector extension
3. OpenAI API key
4. Node.js for esbuild
5. Heroku CLI for deployment

