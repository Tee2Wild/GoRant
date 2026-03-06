# GoRant PostgreSQL Database Schema

## Overview

This document describes the PostgreSQL database schema for GoRant, a supportive social media platform. The schema supports core features including rants, comments, reactions, and reporting with built-in anonymous posting capabilities.

## Table of Contents

1. [Core Tables](#core-tables)
2. [Statistics Tables](#statistics-tables)
3. [Supporting Tables](#supporting-tables)
4. [Views](#views)
5. [Setup Instructions](#setup-instructions)
6. [Data Model Relationships](#data-model-relationships)
7. [Indexing Strategy](#indexing-strategy)
8. [Security](#security)
9. [Backup & Recovery](#backup--recovery)

## Core Tables

### 1. `users`

Stores user account information.

**Columns:**
- `id` (BIGSERIAL, PK) - Unique user identifier
- `username` (VARCHAR 50, UNIQUE) - Unique username
- `email` (VARCHAR 255, UNIQUE) - Unique email address
- `password_hash` (VARCHAR 255) - Bcrypt/Argon2 hashed password
- `display_name` (VARCHAR 100) - User's display name
- `bio` (TEXT) - User biography/about section
- `avatar_url` (VARCHAR 500) - URL to avatar image
- `is_active` (BOOLEAN) - Account active status
- `last_login_at` (TIMESTAMP) - Last login timestamp
- `created_at` (TIMESTAMP) - Account creation timestamp
- `updated_at` (TIMESTAMP) - Last profile update timestamp

**Indexes:**
```sql
idx_users_username      -- For login queries
idx_users_email         -- For email verification
idx_users_created_at    -- For user listings by registration date
```

**Example Query:**
```sql
SELECT * FROM users WHERE username = 'john_doe' AND is_active = true;
```

---

### 2. `rants`

Stores user rants with anonymous posting support.

**Columns:**
- `id` (BIGSERIAL, PK) - Unique rant identifier
- `user_id` (BIGINT, FK→users) - Author user ID (nullable for anonymous)
- `content` (TEXT) - Rant content (max 300 characters)
- `is_anonymous` (BOOLEAN) - Whether the rant is posted anonymously
- `is_rant_of_day` (BOOLEAN) - Whether this is the featured rant
- `created_at` (TIMESTAMP) - Creation timestamp
- `updated_at` (TIMESTAMP) - Last update timestamp

**Constraints:**
- `user_id IS NOT NULL OR is_anonymous = true` - Either has author or is anonymous
- Content length between 1 and 300 characters

**Indexes:**
```sql
idx_rants_user_id       -- Query rants by user
idx_rants_created_at    -- Rant feed/timeline
idx_rants_updated_at    -- Recent updates
idx_rants_is_rant_of_day -- Find featured rant
idx_rants_anonymous     -- Track anonymous rants
```

**Example Queries:**
```sql
-- Get feed rants (public timeline)
SELECT * FROM rants WHERE is_active = true ORDER BY created_at DESC LIMIT 20;

-- Get user's rants
SELECT * FROM rants WHERE user_id = 1 ORDER BY created_at DESC;

-- Get today's featured rant
SELECT * FROM rants WHERE is_rant_of_day = true AND DATE(created_at) = CURRENT_DATE;
```

---

### 3. `comments`

Stores comments on rants with anonymous posting support.

**Columns:**
- `id` (BIGSERIAL, PK) - Unique comment identifier
- `rant_id` (BIGINT, FK→rants) - Parent rant ID (ON DELETE CASCADE)
- `user_id` (BIGINT, FK→users) - Author user ID (nullable for anonymous)
- `content` (TEXT) - Comment content (max 1000 characters)
- `is_anonymous` (BOOLEAN) - Whether the comment is anonymous
- `created_at` (TIMESTAMP) - Creation timestamp
- `updated_at` (TIMESTAMP) - Last update timestamp

**Constraints:**
- `user_id IS NOT NULL OR is_anonymous = true` - Either has author or is anonymous
- Content length between 1 and 1000 characters
- `ON DELETE CASCADE` - Comments deleted when rant is deleted

**Indexes:**
```sql
idx_comments_rant_id    -- Get all comments for a rant
idx_comments_user_id    -- Get user's comments
idx_comments_created_at -- Recent comments
idx_comments_anonymous  -- Track anonymous comments
```

**Example Queries:**
```sql
-- Get all comments for a rant (with pagination)
SELECT * FROM comments WHERE rant_id = 1 
ORDER BY created_at DESC LIMIT 20 OFFSET 0;

-- Get user's recent comments
SELECT * FROM comments WHERE user_id = 1 
ORDER BY created_at DESC LIMIT 10;

-- Count comments on a rant
SELECT COUNT(*) FROM comments WHERE rant_id = 1;
```

---

### 4. `reactions`

Stores reactions on rants and comments.

**Columns:**
- `id` (BIGSERIAL, PK) - Unique reaction identifier
- `user_id` (BIGINT, FK→users) - Reacting user (ON DELETE CASCADE)
- `rant_id` (BIGINT, FK→rants) - Rant being reacted to (nullable, ON DELETE CASCADE)
- `comment_id` (BIGINT, FK→comments) - Comment being reacted to (nullable, ON DELETE CASCADE)
- `reaction_type` (VARCHAR 20) - One of: supportive, helpful, funny, inspiring
- `created_at` (TIMESTAMP) - Reaction timestamp

**Constraints:**
- `reaction_type IN ('supportive', 'helpful', 'funny', 'inspiring')`
- Exactly one of `rant_id` or `comment_id` must be NOT NULL
- `UNIQUE(user_id, rant_id, reaction_type)` - One reaction per user per rant per type
- `UNIQUE(user_id, comment_id, reaction_type)` - One reaction per user per comment per type

**Indexes:**
```sql
idx_reactions_user_id       -- Get user's reactions
idx_reactions_rant_id       -- Get all reactions on rant
idx_reactions_comment_id    -- Get all reactions on comment
idx_reactions_reaction_type -- Filter by reaction type
idx_reactions_created_at    -- Recent reactions
```

**Example Queries:**
```sql
-- Get all reactions on a rant
SELECT reaction_type, COUNT(*) as count 
FROM reactions WHERE rant_id = 1 
GROUP BY reaction_type;

-- Check if user already reacted to rant
SELECT * FROM reactions 
WHERE user_id = 1 AND rant_id = 5 AND reaction_type = 'supportive';

-- Get user's favorite reactions made
SELECT rant_id, reaction_type, count(*) 
FROM reactions WHERE user_id = 1 
GROUP BY rant_id, reaction_type;
```

---

### 5. `reports`

Stores user reports for content moderation.

**Columns:**
- `id` (BIGSERIAL, PK) - Unique report identifier
- `reporter_id` (BIGINT, FK→users) - User who reported (nullable for anonymous reports)
- `rant_id` (BIGINT, FK→rants) - Reported rant (nullable if reporting comment)
- `comment_id` (BIGINT, FK→comments) - Reported comment (nullable if reporting rant)
- `reason` (VARCHAR 100) - Report reason: spam, inappropriate, harassment, misinformation, other
- `description` (TEXT) - Detailed report description
- `status` (VARCHAR 20) - Report status: pending, under_review, resolved, dismissed
- `reviewed_by` (BIGINT, FK→users) - Admin reviewer (nullable)
- `review_notes` (TEXT) - Reviewer's notes
- `created_at` (TIMESTAMP) - Report timestamp
- `updated_at` (TIMESTAMP) - Last update timestamp
- `resolved_at` (TIMESTAMP) - When report was resolved

**Constraints:**
- `reason IN ('spam', 'inappropriate', 'harassment', 'misinformation', 'other')`
- `status IN ('pending', 'under_review', 'resolved', 'dismissed')`
- Exactly one of `rant_id` or `comment_id` must be NOT NULL

**Indexes:**
```sql
idx_reports_reporter_id -- Get user's reports
idx_reports_rant_id     -- Get all reports on rant
idx_reports_comment_id  -- Get all reports on comment
idx_reports_status      -- Find pending reports (for moderation)
idx_reports_created_at  -- Recent reports
idx_reports_reviewed_by -- Get reports reviewed by admin
```

**Example Queries:**
```sql
-- Get all pending reports for review
SELECT * FROM reports WHERE status = 'pending' 
ORDER BY created_at ASC;

-- Get reports on a specific rant
SELECT * FROM reports WHERE rant_id = 1;

-- Get admin's review activity
SELECT * FROM reports WHERE reviewed_by = 42 
ORDER BY updated_at DESC;
```

---

## Statistics Tables

These denormalized tables improve query performance for frequently-accessed statistics. Updated via triggers or background jobs.

### 6. `user_stats`

Cached user statistics.

**Columns:**
- `user_id` (BIGINT, PK, FK→users)
- `rants_count` (BIGINT) - Total rants posted
- `comments_count` (BIGINT) - Total comments posted
- `followers_count` (BIGINT) - Number of followers
- `following_count` (BIGINT) - Number of users following
- `updated_at` (TIMESTAMP) - Last cache update

**Indexes:**
```sql
idx_user_stats_rants_count      -- Top rant authors
idx_user_stats_comments_count   -- Most active commenters
idx_user_stats_followers_count  -- Most popular users
```

---

### 7. `rant_stats`

Cached rant statistics.

**Columns:**
- `rant_id` (BIGINT, PK, FK→rants)
- `comment_count` (BIGINT) - Total comments
- `supportive_count` (BIGINT) - Supportive reactions
- `helpful_count` (BIGINT) - Helpful reactions
- `funny_count` (BIGINT) - Funny reactions
- `inspiring_count` (BIGINT) - Inspiring reactions
- `updated_at` (TIMESTAMP)

---

### 8. `comment_stats`

Cached comment statistics.

**Columns:**
- `comment_id` (BIGINT, PK, FK→comments)
- `supportive_count` (BIGINT)
- `helpful_count` (BIGINT)
- `funny_count` (BIGINT)
- `inspiring_count` (BIGINT)
- `updated_at` (TIMESTAMP)

---

## Supporting Tables

### 9. `follows` (Optional for future features)

User follow relationships.

**Columns:**
- `follower_id` (BIGINT, FK→users) - User doing the following
- `following_id` (BIGINT, FK→users) - User being followed
- `created_at` (TIMESTAMP)

**Primary Key:** (follower_id, following_id)

**Constraint:** `follower_id != following_id` - Cannot follow self

---

### 10. `audit_logs`

Audit trail for important actions.

**Columns:**
- `id` (BIGSERIAL, PK)
- `user_id` (BIGINT, FK→users) - User who performed action
- `action` (VARCHAR 50) - Action type (e.g., 'DELETE_RANT')
- `entity_type` (VARCHAR 50) - Entity type (e.g., 'rant', 'comment')
- `entity_id` (BIGINT) - Which entity was modified
- `changes` (JSONB) - Before/after values
- `ip_address` (INET) - Request IP
- `created_at` (TIMESTAMP)

---

## Views

### 1. `rants_with_details`

Convenient view combining rants with user info and statistics.

```sql
SELECT
  id, user_id, username, display_name, avatar_url,
  content, is_anonymous, is_rant_of_day,
  comment_count, reaction_count,
  supportive_count, helpful_count, funny_count, inspiring_count,
  created_at, updated_at
FROM rants_with_details
WHERE is_anonymous = false
ORDER BY created_at DESC;
```

**Features:**
- Hides username/avatar when `is_anonymous = true`
- Includes statistics from `rant_stats`
- Pre-calculates total reaction count

---

### 2. `comments_with_details`

Comments with user info and statistics.

```sql
SELECT * FROM comments_with_details
WHERE rant_id = 1
ORDER BY created_at DESC;
```

---

### 3. `user_profiles`

User profiles with statistics.

```sql
SELECT * FROM user_profiles
WHERE username = 'john_doe';
```

---

## Setup Instructions

### 1. Prerequisites

```bash
# Install PostgreSQL (version 12+)
sudo apt-get install postgresql postgresql-contrib

# Connect to PostgreSQL
psql -U postgres
```

### 2. Create Database

```sql
CREATE DATABASE gorant
  WITH
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8';

\c gorant  -- Connect to database
```

### 3. Load Schema

```bash
# From command line
psql -U postgres -d gorant -f DATABASE.sql

# Or from psql prompt
\i DATABASE.sql
```

### 4. Verify Installation

```sql
-- List all tables
\dt

-- List all views
\dv

-- Check schema structure
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
```

### 5. Create Application User

```sql
-- Create user for application (if not already created)
CREATE ROLE gorant_app WITH PASSWORD 'secure_password' LOGIN;

-- The schema already grants proper permissions
```

### 6. Initial Data (Optional)

```bash
psql -U postgres -d gorant -f SEED_DATA.sql
```

---

## Data Model Relationships

```
users (1) ──────────────── (many) rants
           ──────────────── (many) comments
           ──────────────── (many) reactions
           ──────────────── (many) reports (as reporter)
           ──────────────── (many) follows

rants (1) ──────────────── (many) comments
          ──────────────── (many) reactions
          ──────────────── (many) reports
          ──────────────── (1) rant_stats

comments (1) ──────────────── (many) reactions
             ──────────────── (1) comment_stats

user_stats (1:1) ──────────────── users
rant_stats (1:1) ──────────────── rants
comment_stats (1:1) ──────────────── comments
```

---

## Indexing Strategy

### Fast Queries Enabled

| Query Type | Index | Estimated Impact |
|-----------|-------|------------------|
| Get feed (timeline) | `idx_rants_created_at` | 1000x faster |
| User's rants | `idx_rants_user_id` | 100x faster |
| Rant's comments | `idx_comments_rant_id` | 100x faster |
| Login | `idx_users_username` | Instant |
| Email search | `idx_users_email` | Instant |
| Recent comments | `idx_comments_created_at` | Fast |
| Reactions summary | `idx_reactions_rant_id` | Fast |
| Find rant of day | `idx_rants_is_rant_of_day` | Very fast |

### Index Maintenance

```sql
-- Analyze table statistics
ANALYZE rants;
ANALYZE comments;
ANALYZE reactions;

-- Reindex if performance degrades
REINDEX INDEX idx_rants_created_at;

-- Check index usage
SELECT schemaname, tablename, indexname, idx_scan, idx_tup_read, idx_tup_fetch
FROM pg_stat_user_indexes
ORDER BY idx_scan DESC;
```

---

## Security

### Row-Level Security (Optional)

```sql
-- Enable RLS on sensitive tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Create policy: users can only see their own data
CREATE POLICY user_isolation ON users
  FOR SELECT USING (id = current_user_id());
```

### Password Hashing

**Important:** Always hash passwords in application code before storing:

```python
# Python example with bcrypt
import bcrypt

password = "user_password"
hashed = bcrypt.hashpw(password.encode(), bcrypt.gensalt(rounds=12))
# Store hashed in database
```

### Connection Security

```bash
# Configure postgresql.conf for secure connections
ssl = on
ssl_cert_file = '/path/to/cert.pem'
ssl_key_file = '/path/to/key.pem'

# Require SSL from applications
# Edit pg_hba.conf
hostssl all gorant_app 0.0.0.0/0 md5
```

---

## Backup & Recovery

### Create Backup

```bash
# Full database backup
pg_dump -U postgres -d gorant -F custom > gorant_backup.sql

# Compressed backup
pg_dump -U postgres -d gorant -F custom -Z 9 > gorant_backup.sql.gz

# Backup with verbose timing
pg_dump -U postgres -d gorant -F custom -v > gorant_backup.sql
```

### Restore Backup

```bash
# Restore from backup
pg_restore -U postgres -d gorant -v gorant_backup.sql

# Restore to new database
createdb -U postgres gorant_restored
pg_restore -U postgres -d gorant_restored gorant_backup.sql
```

### Automated Backups

```bash
#!/bin/bash
# backup.sh - Daily automated backups

BACKUP_DIR="/backups/postgres"
DB_NAME="gorant"
DATE=$(date +%Y%m%d_%H%M%S)

pg_dump -U postgres -d $DB_NAME -F custom -Z 9 \
  > "$BACKUP_DIR/gorant_$DATE.sql.gz"

# Cleanup old backups (keep 30 days)
find $BACKUP_DIR -name "gorant_*.sql.gz" -mtime +30 -delete
```

---

## Troubleshooting

### Connection Issues

```bash
# Test connection
psql -h localhost -U gorant_app -d gorant

# Check PostgreSQL status
sudo systemctl status postgresql

# View connection logs
sudo tail -f /var/log/postgresql/postgresql.log
```

### Performance Issues

```sql
-- Find slow queries
SELECT * FROM pg_stat_statements 
WHERE query NOT LIKE '%pg_stat%' 
ORDER BY total_time DESC LIMIT 10;

-- Analyze slow query
EXPLAIN ANALYZE SELECT ...;

-- Check table sizes
SELECT
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

### Replication & High Availability

For production environments, consider:
- **Streaming Replication** - Real-time data syncing
- **WAL Archiving** - Write-Ahead Logs for recovery
- **Point-in-Time Recovery** - PITR for data recovery
- **PostgreSQL High Availability** (Patroni) - Automatic failover

---

## API Endpoint Examples

The schema supports these API endpoint patterns:

```
GET    /api/rants                    # Get feed
POST   /api/rants                    # Create rant
GET    /api/rants/:id                # Get rant details
PUT    /api/rants/:id                # Update rant
DELETE /api/rants/:id                # Delete rant

GET    /api/rants/:id/comments       # Get rant's comments
POST   /api/rants/:id/comments       # Add comment
DELETE /api/comments/:id             # Delete comment

GET    /api/reactions?rant_id=:id    # Get rant reactions
POST   /api/reactions                # Add reaction
DELETE /api/reactions/:id            # Remove reaction

GET    /api/users/:id                # Get user profile
GET    /api/users/:id/stats          # Get user stats
GET    /api/users/:id/rants          # Get user's rants

POST   /api/reports                  # Report content
GET    /api/reports                  # List reports (admin)
PUT    /api/reports/:id              # Review report (admin)
```

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2024 | Initial schema with all core tables |
| 1.1 | - | Added statistics tables |
| 1.2 | - | Added views for simplified queries |

---

## License

This schema is part of the GoRant project.
