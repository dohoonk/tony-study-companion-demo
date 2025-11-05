# Setup Guide

## Quick Start

1. **Install dependencies:**
   ```bash
   bundle install
   npm install
   ```

2. **Set up environment:**
   ```bash
   cp .env.example .env
   # Edit .env and add your OPENAI_API_KEY
   ```

3. **Database setup:**
   ```bash
   # Make sure PostgreSQL is running with pgvector extension
   rails db:create
   rails db:migrate
   rails db:seed
   ```

4. **Build assets:**
   ```bash
   npm run build
   npm run build:css
   ```

5. **Start server:**
   ```bash
   bin/dev
   ```

6. **Login:**
   - Go to http://localhost:3000
   - Use: maya@example.com / password123

## pgvector Installation

### macOS (Homebrew)
```bash
brew install pgvector
```

Then in PostgreSQL:
```sql
CREATE EXTENSION vector;
```

### Ubuntu/Debian
```bash
sudo apt-get install postgresql-pgvector
```

### Heroku
The pgvector extension is available on Heroku Postgres. Just run:
```bash
heroku run rails db:migrate
```

## Troubleshooting

### Vector Extension Error
If you see "extension vector does not exist":
1. Connect to your database: `psql your_database_name`
2. Run: `CREATE EXTENSION IF NOT EXISTS vector;`

### Build Errors
If React build fails:
```bash
npm install
npm run build
```

### Database Connection
Check `config/database.yml` matches your PostgreSQL setup.

