# PostgreSQL Database Setup Guide for GoRant

Quick setup instructions for getting the GoRant PostgreSQL database running.

## System Requirements

- PostgreSQL 12 or higher
- 2GB+ RAM
- 1GB+ disk space
- Unix/Linux/macOS or Windows with WSL2

## Installation

### macOS (with Homebrew)

```bash
# Install PostgreSQL
brew install postgresql

# Start PostgreSQL service
brew services start postgresql

# Create default user and database
/usr/local/opt/postgresql/bin/createdb
```

### Ubuntu/Debian

```bash
# Update package list
sudo apt update

# Install PostgreSQL
sudo apt install postgresql postgresql-contrib

# PostgreSQL starts automatically
sudo systemctl status postgresql
```

### Windows (WSL2)

```bash
# In WSL2 terminal
sudo apt update
sudo apt install postgresql postgresql-contrib

# Start PostgreSQL
sudo service postgresql start

# Grant WSL user database privileges
sudo -u postgres createuser $USER --createdb
```

### Docker

```bash
# Pull and run PostgreSQL container
docker run --name gorant-db \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=gorant \
  -p 5432:5432 \
  -v postgres_data:/var/lib/postgresql/data \
  -d postgres:15

# Verify it's running
docker logs gorant-db
docker exec -it gorant-db psql -U postgres
```

## Initial Setup

### 1. Connect to PostgreSQL

```bash
# As default user
psql

# Or specify user/database
psql -U postgres -h localhost -d postgres
```

### 2. Create Database

```bash
# In psql
CREATE DATABASE gorant;

# Or from command line
createdb gorant
```

### 3. Load Schema

```bash
# Option 1: From command line
psql -U postgres -d gorant -f DATABASE.sql

# Option 2: From psql prompt
psql -U postgres -d gorant
\i DATABASE.sql
```

### 4. Verify Installation

```bash
# Connect to gorant database
psql -d gorant

# List tables
\dt

# Show table structure
\d rants

# Exit
\q
```

### 5. Load Sample Data (Optional)

```bash
psql -U postgres -d gorant -f SEED_DATA.sql
```

### 6. Create Application User

```bash
psql -U postgres -c "CREATE ROLE gorant_app WITH PASSWORD 'your_secure_password' LOGIN;"

# Grant privileges
psql -U postgres -d gorant -c "GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO gorant_app;"
```

## Connection Strings

Use these connection strings in your application:

### Local Development
```
postgresql://postgres:password@localhost:5432/gorant
```

### Docker
```
postgresql://postgres:postgres@localhost:5432/gorant
```

### Production (example)
```
postgresql://gorant_app:secure_password@prod-db.example.com:5432/gorant
```

### Node.js/Express Example
```javascript
const connectionString = process.env.DATABASE_URL || 
  'postgresql://postgres:password@localhost:5432/gorant';

const pool = new Pool({ connectionString });
```

### Python/SQLAlchemy Example
```python
DATABASE_URL = "postgresql://gorant_app:password@localhost/gorant"
engine = create_engine(DATABASE_URL)
```

### Java/JDBC Example
```java
String url = "jdbc:postgresql://localhost:5432/gorant";
String user = "gorant_app";
String password = "password";
```

## Configuration

### PostgreSQL Configuration File

Location: `/etc/postgresql/14/main/postgresql.conf`

Recommended settings for development:
```
# Listen on all interfaces
listen_addresses = '*'

# Connection pool size
max_connections = 100
shared_buffers = 256MB

# Logging
log_statement = 'all'
log_min_duration_statement = 1000  # Log queries > 1 second
```

For production, use more conservative settings and enable SSL.

### Environment Variables

```bash
# Add to .env or .bashrc
export DATABASE_URL="postgresql://gorant_app:password@localhost/gorant"
export DB_HOST="localhost"
export DB_PORT="5432"
export DB_NAME="gorant"
export DB_USER="gorant_app"
export DB_PASSWORD="secure_password"
```

## Testing the Setup

### Test Connection

```bash
# Test with psql
psql -U gorant_app -d gorant -h localhost

# Should connect successfully
```

### Test Data Insertion

```sql
-- Run in psql as gorant_app
INSERT INTO users (username, email, password_hash, display_name) 
VALUES ('testuser', 'test@example.com', 'hash', 'Test User');

SELECT * FROM users WHERE username = 'testuser';
```

### Test Views

```sql
SELECT * FROM user_profiles;
SELECT * FROM rants_with_details LIMIT 5;
SELECT * FROM comments_with_details LIMIT 5;
```

## Common Operations

### Backup Database

```bash
# Full backup
pg_dump -U postgres -d gorant > backup.sql

# Compressed backup
pg_dump -U postgres -d gorant | gzip > backup.sql.gz

# Backup specific table
pg_dump -U postgres -d gorant -t rants > rants_backup.sql
```

### Restore Database

```bash
# From SQL file
psql -U postgres -d gorant < backup.sql

# From compressed
gunzip -c backup.sql.gz | psql -U postgres -d gorant

# Restore to new database
createdb gorant_restored
psql -U postgres -d gorant_restored < backup.sql
```

### Reset Database (Development Only!)

```bash
# Drop and recreate
dropdb -U postgres gorant
createdb -U postgres gorant
psql -U postgres -d gorant -f DATABASE.sql
psql -U postgres -d gorant -f SEED_DATA.sql
```

### Monitor Database

```bash
# Check active connections
psql -U postgres -c "SELECT * FROM pg_stat_activity;"

# Check database size
psql -U postgres -c "SELECT datname, pg_size_pretty(pg_database_size(datname)) FROM pg_database;"

# Check table sizes
psql -d gorant -c "SELECT schemaname, tablename, pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) FROM pg_tables ORDER BY pg_total_relation_size DESC;"
```

### Vacuum and Analyze

```bash
# Clean up and optimize
psql -d gorant -c "VACUUM ANALYZE;"

# Specific table
psql -d gorant -c "VACUUM ANALYZE rants;"

# With verbose output
psql -d gorant -c "VACUUM VERBOSE rants;"
```

## Troubleshooting

### Connection Refused

```bash
# Check if PostgreSQL is running
systemctl status postgresql

# Start PostgreSQL
systemctl start postgresql

# On macOS
brew services start postgresql

# Check PostgreSQL logs
tail -f /var/log/postgresql.log
```

### Permission Denied

```bash
# Create table as postgres user
sudo -u postgres psql -d gorant

# Or create application user first
sudo -u postgres createuser gorant_app
sudo -u postgres createdb -O gorant_app gorant
```

### "Database does not exist"

```bash
# Create database
createdb gorant

# Or with specific user
sudo -u postgres createdb -O gorant_app gorant
```

### Port Already in Use

```bash
# Find process using port 5432
lsof -i :5432

# Kill process
kill -9 <PID>

# Or use different port in connection string
postgresql://localhost:5433/gorant
```

### Authentication Failed

```bash
# Reset postgres password (Linux)
sudo -u postgres psql
ALTER USER postgres WITH PASSWORD 'new_password';
\q

# Try connection
psql -U postgres -h localhost
Password for user postgres: new_password
```

### Verify Schema Installation

```bash
# Check all tables exist
psql -d gorant -c "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' ORDER BY table_name;"

# Required tables: users, rants, comments, reactions, reports, etc.
```

## Development Workflow

### 1. Start Fresh

```bash
# Reset database with fresh schema and seed data
./setup.sh  # See script below
```

### 2. Make Schema Changes

```bash
# Create migration file
touch migrations/001_add_new_field.sql

# Apply migration
psql -d gorant -f migrations/001_add_new_field.sql
```

### 3. Backup Working Version

```bash
# Before making changes
pg_dump -U postgres -d gorant > backup_working.sql
```

### Example setup.sh Script

```bash
#!/bin/bash
set -e

echo "🗑️  Dropping existing database..."
dropdb -U postgres gorant 2>/dev/null || true

echo "🆕 Creating new database..."
createdb -U postgres gorant

echo "🏗️  Loading schema..."
psql -U postgres -d gorant -f DATABASE.sql

echo "🌱 Loading seed data..."
psql -U postgres -d gorant -f SEED_DATA.sql

echo "✅ Database ready!"
psql -U postgres -d gorant -c "SELECT COUNT(*) as user_count FROM users;"
```

## Performance Tips

### Indexing

Indexes are already created in DATABASE.sql for common queries:
- User lookups: `idx_users_username`, `idx_users_email`
- Timeline queries: `idx_rants_created_at`
- User's rants: `idx_rants_user_id`
- Rant's comments: `idx_comments_rant_id`

Monitor index usage:
```sql
SELECT schemaname, tablename, indexname, idx_scan 
FROM pg_stat_user_indexes 
ORDER BY idx_scan DESC;
```

### Know Your Queries

Use EXPLAIN to optimize:
```sql
EXPLAIN ANALYZE 
SELECT * FROM rants WHERE user_id = 1 ORDER BY created_at DESC LIMIT 20;
```

### Statistics

Keep statistics updated:
```sql
-- Update after large data changes
VACUUM ANALYZE;

-- Specific table
ANALYZE rants;
```

## Next Steps

1. ✅ Install PostgreSQL
2. ✅ Create database
3. ✅ Load schema
4. ✅ Load seed data
5. 📱 Connect backend application
6. 🧪 Run integration tests
7. ⚙️ Configure backups
8. 🚀 Deploy to production

## Security Checklist

- [ ] Change default postgres password
- [ ] Create restricted application user (gorant_app)
- [ ] Disable remote root access
- [ ] Enable SSL for remote connections
- [ ] Set up regular backups
- [ ] Configure pg_hba.conf for authentication
- [ ] Set up connection pooling (use pgBouncer)
- [ ] Monitor slow queries
- [ ] Set up audit logging
- [ ] Regular security updates

## Support

If you encounter issues:

1. Check PostgreSQL logs: `/var/log/postgresql/postgresql.log`
2. Test connection: `psql -U postgres -h localhost`
3. Review DATABASE_SCHEMA.md for detailed information
4. Check auth in pg_hba.conf: `/etc/postgresql/X/main/pg_hba.conf`

---

For more details, see DATABASE_SCHEMA.md and USEFUL_QUERIES.sql
