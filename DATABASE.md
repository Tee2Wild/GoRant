# Database Migrations - GoRant

## Setup

Run these SQL migrations in order to set up your PostgreSQL database.

---

## Migration 001: Create Users Table

```sql
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(100),
  bio TEXT,
  avatar_url VARCHAR(500),
  is_anonymous BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_created_at ON users(created_at DESC);
```

---

## Migration 002: Create Rants Table

```sql
CREATE TABLE rants (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content VARCHAR(300) NOT NULL,
  is_anonymous BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_rant_of_day BOOLEAN DEFAULT FALSE,
  rant_of_day_date DATE NULL,
  comment_count INTEGER DEFAULT 0,
  reaction_count INTEGER DEFAULT 0,
  deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_rants_user_id ON rants(user_id);
CREATE INDEX idx_rants_created_at ON rants(created_at DESC);
CREATE INDEX idx_rants_is_rant_of_day ON rants(is_rant_of_day);
CREATE INDEX idx_rants_rant_of_day_date ON rants(rant_of_day_date DESC);
```

---

## Migration 003: Create Comments Table

```sql
CREATE TABLE comments (
  id SERIAL PRIMARY KEY,
  rant_id INTEGER NOT NULL REFERENCES rants(id) ON DELETE CASCADE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_anonymous BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  reaction_count INTEGER DEFAULT 0,
  deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_comments_rant_id ON comments(rant_id);
CREATE INDEX idx_comments_user_id ON comments(user_id);
CREATE INDEX idx_comments_created_at ON comments(created_at DESC);
```

---

## Migration 004: Create Reactions Table

```sql
CREATE TABLE reactions (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  rant_id INTEGER REFERENCES rants(id) ON DELETE CASCADE,
  comment_id INTEGER REFERENCES comments(id) ON DELETE CASCADE,
  reaction_type VARCHAR(20) NOT NULL CHECK (reaction_type IN ('supportive', 'helpful', 'funny', 'inspiring')),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id, rant_id, reaction_type),
  UNIQUE(user_id, comment_id, reaction_type),
  CHECK (
    (rant_id IS NOT NULL AND comment_id IS NULL) OR
    (rant_id IS NULL AND comment_id IS NOT NULL)
  )
);

CREATE INDEX idx_reactions_rant_id ON reactions(rant_id);
CREATE INDEX idx_reactions_comment_id ON reactions(comment_id);
CREATE INDEX idx_reactions_user_id ON reactions(user_id);
CREATE INDEX idx_reactions_created_at ON reactions(created_at DESC);
```

---

## Migration 005: Create Rant of the Day Table

```sql
CREATE TABLE rant_of_the_day (
  id SERIAL PRIMARY KEY,
  rant_id INTEGER NOT NULL REFERENCES rants(id) ON DELETE CASCADE,
  date_selected DATE UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_rant_of_day_date ON rant_of_the_day(date_selected DESC);
```

---

## Sample Data (for testing)

```sql
-- Insert test users
INSERT INTO users (username, email, password_hash, display_name, bio)
VALUES
  ('john_doe', 'john@example.com', '$2b$10$...', 'John Doe', 'Software engineer'),
  ('jane_smith', 'jane@example.com', '$2b$10$...', 'Jane Smith', 'Product manager'),
  ('tech_enthusiast', 'tech@example.com', '$2b$10$...', 'Tech Enthusiast', 'Love coding'),
  ('mindful_soul', 'mindful@example.com', '$2b$10$...', 'Mindful Soul', 'Yoga & meditation');

-- Insert test rants
INSERT INTO rants (user_id, content, is_anonymous)
VALUES
  (1, 'Just finished a 10-hour debugging session. Found a missing semicolon. FML.', FALSE),
  (2, 'Why do coffee meetings always run 30 minutes longer than scheduled?', FALSE),
  (1, 'My code finally compiled on the first try. Is this real life?', FALSE),
  (3, 'Spent 2 hours setting up Docker, still getting permission errors.', FALSE);

-- Insert test comments
INSERT INTO comments (rant_id, user_id, content, is_anonymous)
VALUES
  (1, 2, 'I feel you! The classic missing semicolon hunt. Been there!', FALSE),
  (1, 4, 'This is so relatable. Sending supportive vibes! 💙', TRUE),
  (2, 1, 'Coffee drinkers always find a reason to chat!', FALSE),
  (3, 4, 'Amazing! This is the best feeling in development!', TRUE);

-- Insert test reactions
INSERT INTO reactions (user_id, rant_id, reaction_type)
VALUES
  (2, 1, 'supportive'),
  (3, 1, 'funny'),
  (4, 1, 'supportive'),
  (1, 2, 'funny'),
  (4, 3, 'inspiring'),
  (2, 4, 'supportive');
```

---

## Running Migrations

### Using Node.js with `pg` module:

```javascript
const { Pool } = require('pg');
const fs = require('fs');
const path = require('path');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

async function runMigrations() {
  const migrationsDir = path.join(__dirname, 'migrations');
  const files = fs.readdirSync(migrationsDir).sort();

  for (const file of files) {
    if (file.endsWith('.sql')) {
      const sql = fs.readFileSync(path.join(migrationsDir, file), 'utf8');
      try {
        await pool.query(sql);
        console.log(`✓ Executed ${file}`);
      } catch (error) {
        console.error(`✗ Failed to execute ${file}:`, error.message);
      }
    }
  }

  await pool.end();
}

runMigrations();
```

### Or using `psql` CLI:

```bash
psql -U username -d gorant -h localhost < migrations/001_create_users.sql
psql -U username -d gorant -h localhost < migrations/002_create_rants.sql
psql -U username -d gorant -h localhost < migrations/003_create_comments.sql
psql -U username -d gorant -h localhost < migrations/004_create_reactions.sql
psql -U username -d gorant -h localhost < migrations/005_create_rant_of_day.sql
```

---

## Notes

- All migrations include proper foreign keys with CASCADE delete
- Indexes are strategic for performance on frequently queried columns
- Use `UNIQUE` constraints where needed to prevent duplicates
- `CHECK` constraints ensure data integrity
- Timestamps track when records are created and updated
- Soft deletes allow data recovery without losing relationships
