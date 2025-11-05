# AI Study Companion

A tutoring support system that helps students maintain continuity between tutoring sessions using AI-powered memory and adaptive practice.

## Features

- **Memory-based RAG**: Remembers past lessons and provides context-aware answers
- **Adaptive Practice**: Adjusts difficulty based on student performance
- **Goal Progression**: Tracks progress and recommends next goals
- **Tutor Handoff**: Knows when to suggest human help
- **Retention Nudges**: Encourages session booking when needed

## Tech Stack

- **Backend**: Ruby on Rails 8
- **Frontend**: React with esbuild
- **Database**: PostgreSQL with pgvector
- **AI/LLM**: OpenAI (GPT-4, GPT-4o-mini, text-embedding-3-small)
- **Styling**: Tailwind CSS

## Setup

### Prerequisites

- Ruby 3.3+
- PostgreSQL (with pgvector extension)
- Node.js 18+
- OpenAI API key

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   bundle install
   npm install
   ```

3. Set up environment variables:
   ```bash
   cp .env.example .env
   # Edit .env with your OpenAI API key
   ```

4. Create and set up the database:
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

5. Build assets:
   ```bash
   npm run build
   npm run build:css
   ```

6. Start the server:
   ```bash
   bin/dev
   ```

### Database Setup with pgvector

The app requires PostgreSQL with the pgvector extension. For Heroku:

```bash
heroku addons:create heroku-postgresql:basic
heroku run rails db:migrate
```

For local development, ensure pgvector is installed:
- macOS: `brew install pgvector`
- Ubuntu: `sudo apt-get install postgresql-pgvector`

Then enable the extension:
```sql
CREATE EXTENSION vector;
```

## Usage

### Demo Accounts

After seeding, you can log in with:
- **Email**: maya@example.com
- **Password**: password123

### API Endpoints

- `POST /api/companion/chat` - Ask questions
- `GET /api/companion/progress` - Get goals and progress
- `POST /api/practice/start` - Start practice session
- `POST /api/practice/submit` - Submit practice answer
- `POST /api/sessions/:id/summarize` - Summarize a tutoring session

### Session Ingestion

To ingest a new session transcript:

```bash
curl -X POST http://localhost:3000/api/sessions \
  -H "Content-Type: application/json" \
  -H "X-API-Key: your-external-api-key" \
  -d '{
    "student_external_id": "maya@example.com",
    "subject": "Grade 10 Math",
    "duration_minutes": 55,
    "transcript": "Tutor: ... Student: ...",
    "occurred_at": "2025-01-15T10:00:00Z"
  }'
```

## Development

### Running Tests

```bash
rails test
```

### Building Assets

```bash
npm run build        # Build JavaScript
npm run build:css    # Build CSS
```

### Database Migrations

```bash
rails db:migrate
rails db:rollback
```

## Project Structure

```
app/
  controllers/
    api/              # API endpoints
    dashboard_controller.rb
    sessions_controller.rb
  models/             # ActiveRecord models
  services/           # Business logic services
    openai_service.rb
    rag_service.rb
    practice_engine_service.rb
  javascript/         # React components
    companion.tsx
    components/
views/                # ERB templates
db/
  migrate/            # Database migrations
  seeds.rb            # Seed data
config/
  routes.rb
  initializers/       # rack_attack.rb, etc.
```

## Environment Variables

See `.env.example` for required environment variables.

## Rate Limiting

The app uses rack-attack for rate limiting:
- 60 requests per 15 minutes per IP
- 60 chat requests per 15 minutes per user
- 100 practice submissions per 15 minutes per user

## License

Private - All rights reserved
