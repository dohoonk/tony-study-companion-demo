# Installing pgvector for Postgres.app

## For Postgres.app (macOS)

Postgres.app doesn't include pgvector by default. Here are your options:

### Option 1: Install via Homebrew (Recommended)

1. Install pgvector:
   ```bash
   brew install pgvector
   ```

2. Find your Postgres.app installation path:
   ```bash
   ls -la /Applications/Postgres.app/Contents/Versions/
   ```
   You'll see something like `15` or `16` - note the version number.

3. Copy pgvector files to Postgres.app:
   ```bash
   # Replace 15 with your actual Postgres version
   PG_VERSION=15
   
   # Find where Homebrew installed pgvector
   PGVECTOR_PATH=$(brew --prefix pgvector)
   
   # Copy the extension files
   sudo cp -R $PGVECTOR_PATH/share/postgresql/extension/* /Applications/Postgres.app/Contents/Versions/$PG_VERSION/share/postgresql/extension/
   sudo cp -R $PGVECTOR_PATH/lib/postgresql/* /Applications/Postgres.app/Contents/Versions/$PG_VERSION/lib/
   ```

4. Restart Postgres.app

5. Run migrations:
   ```bash
   rails db:migrate
   ```

### Option 2: Use Homebrew PostgreSQL Instead

If Postgres.app is causing issues, you can switch to Homebrew's PostgreSQL:

```bash
# Install PostgreSQL via Homebrew (includes pgvector support)
brew install postgresql@15 pgvector

# Start PostgreSQL
brew services start postgresql@15

# Update your database.yml to use the new PostgreSQL
# Or set DATABASE_URL environment variable
```

### Option 3: Use Docker (Easiest for Development)

1. Create a `docker-compose.yml`:
   ```yaml
   version: '3.8'
   services:
     db:
       image: pgvector/pgvector:pg15
       environment:
         POSTGRES_PASSWORD: postgres
         POSTGRES_DB: ai_study_companion_development
       ports:
         - "5432:5432"
       volumes:
         - postgres_data:/var/lib/postgresql/data

   volumes:
     postgres_data:
   ```

2. Start Docker:
   ```bash
   docker-compose up -d
   ```

3. Update `config/database.yml` to use localhost:
   ```yaml
   development:
     host: localhost
     port: 5432
     username: postgres
     password: postgres
   ```

### Option 4: Skip pgvector for Now (Development Only)

If you just want to test the app without vector features:

1. Comment out the vector extension migration temporarily
2. Comment out the Embedding model's vector column
3. The app will work but RAG features won't function

### Verification

After installation, verify pgvector is available:

```bash
psql your_database_name
```

Then in psql:
```sql
CREATE EXTENSION IF NOT EXISTS vector;
\dx
```

You should see `vector` in the list of extensions.

## Troubleshooting

### "extension vector is not available"
- Make sure pgvector files are in the correct Postgres.app directory
- Check that Postgres.app version matches the pgvector installation
- Try restarting Postgres.app

### "Permission denied" when copying files
- Use `sudo` for the copy commands
- Or change ownership of the Postgres.app directories

### Still having issues?
Consider using Heroku Postgres for development, which has pgvector pre-installed:
```bash
heroku addons:create heroku-postgresql:basic
heroku config:get DATABASE_URL
```

Then set `DATABASE_URL` in your `.env` file.

