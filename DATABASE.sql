-- GoRant PostgreSQL Database Schema
-- This schema supports the GoRant social media platform with anonymous posting

-- ============================================================================
-- USERS TABLE
-- ============================================================================
-- Stores user account information
CREATE TABLE users (
  id BIGSERIAL PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(100) NOT NULL,
  bio TEXT,
  avatar_url VARCHAR(500),
  is_active BOOLEAN DEFAULT true,
  last_login_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for common queries
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_created_at ON users(created_at DESC);

-- ============================================================================
-- RANTS TABLE
-- ============================================================================
-- Stores user rants with support for anonymous posting
CREATE TABLE rants (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_anonymous BOOLEAN NOT NULL DEFAULT false,
  is_rant_of_day BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  
  -- Constraints
  CHECK (LENGTH(content) > 0 AND LENGTH(content) <= 300),
  CHECK (user_id IS NOT NULL OR is_anonymous = true)
);

-- Create indexes for common queries
CREATE INDEX idx_rants_user_id ON rants(user_id);
CREATE INDEX idx_rants_created_at ON rants(created_at DESC);
CREATE INDEX idx_rants_updated_at ON rants(updated_at DESC);
CREATE INDEX idx_rants_is_rant_of_day ON rants(is_rant_of_day);
CREATE INDEX idx_rants_anonymous ON rants(is_anonymous);

-- ============================================================================
-- COMMENTS TABLE
-- ============================================================================
-- Stores comments on rants with support for anonymous posting
CREATE TABLE comments (
  id BIGSERIAL PRIMARY KEY,
  rant_id BIGINT NOT NULL REFERENCES rants(id) ON DELETE CASCADE,
  user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_anonymous BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  
  -- Constraints
  CHECK (LENGTH(content) > 0 AND LENGTH(content) <= 1000),
  CHECK (user_id IS NOT NULL OR is_anonymous = true)
);

-- Create indexes for common queries
CREATE INDEX idx_comments_rant_id ON comments(rant_id);
CREATE INDEX idx_comments_user_id ON comments(user_id);
CREATE INDEX idx_comments_created_at ON comments(created_at DESC);
CREATE INDEX idx_comments_anonymous ON comments(is_anonymous);

-- ============================================================================
-- REACTIONS TABLE
-- ============================================================================
-- Stores reactions (supportive, helpful, funny, inspiring) on rants and comments
CREATE TABLE reactions (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  rant_id BIGINT REFERENCES rants(id) ON DELETE CASCADE,
  comment_id BIGINT REFERENCES comments(id) ON DELETE CASCADE,
  reaction_type VARCHAR(20) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

  -- Constraints
  CHECK (reaction_type IN ('supportive', 'helpful', 'funny', 'inspiring')),
  CHECK ((rant_id IS NOT NULL AND comment_id IS NULL) OR (rant_id IS NULL AND comment_id IS NOT NULL))
);

-- Create unique indexes for reactions (one reaction type per user per rant/comment)
CREATE UNIQUE INDEX idx_reactions_user_rant_unique ON reactions(user_id, rant_id, reaction_type) WHERE rant_id IS NOT NULL;
CREATE UNIQUE INDEX idx_reactions_user_comment_unique ON reactions(user_id, comment_id, reaction_type) WHERE comment_id IS NOT NULL;

-- Create indexes for common queries
CREATE INDEX idx_reactions_user_id ON reactions(user_id);
CREATE INDEX idx_reactions_rant_id ON reactions(rant_id);
CREATE INDEX idx_reactions_comment_id ON reactions(comment_id);
CREATE INDEX idx_reactions_reaction_type ON reactions(reaction_type);
CREATE INDEX idx_reactions_created_at ON reactions(created_at DESC);

-- ============================================================================
-- REPORTS TABLE
-- ============================================================================
-- Stores user reports for inappropriate content or behavior
CREATE TABLE reports (
  id BIGSERIAL PRIMARY KEY,
  reporter_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
  rant_id BIGINT REFERENCES rants(id) ON DELETE CASCADE,
  comment_id BIGINT REFERENCES comments(id) ON DELETE CASCADE,
  reason VARCHAR(100) NOT NULL,
  description TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'pending',
  reviewed_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
  review_notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  resolved_at TIMESTAMP WITH TIME ZONE,
  
  -- Constraints
  CHECK (reason IN ('spam', 'inappropriate', 'harassment', 'misinformation', 'other')),
  CHECK (status IN ('pending', 'under_review', 'resolved', 'dismissed')),
  CHECK ((rant_id IS NOT NULL AND comment_id IS NULL) OR (rant_id IS NULL AND comment_id IS NOT NULL))
);

-- Create indexes for common queries
CREATE INDEX idx_reports_reporter_id ON reports(reporter_id);
CREATE INDEX idx_reports_rant_id ON reports(rant_id);
CREATE INDEX idx_reports_comment_id ON reports(comment_id);
CREATE INDEX idx_reports_status ON reports(status);
CREATE INDEX idx_reports_created_at ON reports(created_at DESC);
CREATE INDEX idx_reports_reviewed_by ON reports(reviewed_by);

-- ============================================================================
-- STATISTICS/DENORMALIZED DATA TABLES (Optional, for performance)
-- ============================================================================
-- These tables can be updated via triggers or background jobs to improve
-- query performance for frequently accessed statistics

-- User statistics (updated via triggers)
CREATE TABLE user_stats (
  user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  rants_count BIGINT NOT NULL DEFAULT 0,
  comments_count BIGINT NOT NULL DEFAULT 0,
  followers_count BIGINT NOT NULL DEFAULT 0,
  following_count BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_stats_rants_count ON user_stats(rants_count DESC);
CREATE INDEX idx_user_stats_comments_count ON user_stats(comments_count DESC);
CREATE INDEX idx_user_stats_followers_count ON user_stats(followers_count DESC);

-- Rant statistics (updated via triggers)
CREATE TABLE rant_stats (
  rant_id BIGINT PRIMARY KEY REFERENCES rants(id) ON DELETE CASCADE,
  comment_count BIGINT NOT NULL DEFAULT 0,
  supportive_count BIGINT NOT NULL DEFAULT 0,
  helpful_count BIGINT NOT NULL DEFAULT 0,
  funny_count BIGINT NOT NULL DEFAULT 0,
  inspiring_count BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_rant_stats_comment_count ON rant_stats(comment_count DESC);
CREATE INDEX idx_rant_stats_total_reactions ON rant_stats(
  (supportive_count + helpful_count + funny_count + inspiring_count) DESC
);

-- Comment statistics (updated via triggers)
CREATE TABLE comment_stats (
  comment_id BIGINT PRIMARY KEY REFERENCES comments(id) ON DELETE CASCADE,
  supportive_count BIGINT NOT NULL DEFAULT 0,
  helpful_count BIGINT NOT NULL DEFAULT 0,
  funny_count BIGINT NOT NULL DEFAULT 0,
  inspiring_count BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_comment_stats_total_reactions ON comment_stats(
  (supportive_count + helpful_count + funny_count + inspiring_count) DESC
);

-- ============================================================================
-- FOLLOWS TABLE (for future friend/follow features)
-- ============================================================================
CREATE TABLE follows (
  follower_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  following_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
  
  PRIMARY KEY (follower_id, following_id),
  CHECK (follower_id != following_id)
);

CREATE INDEX idx_follows_follower_id ON follows(follower_id);
CREATE INDEX idx_follows_following_id ON follows(following_id);

-- ============================================================================
-- AUDIT LOG TABLE (for tracking important actions)
-- ============================================================================
CREATE TABLE audit_logs (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
  action VARCHAR(50) NOT NULL,
  entity_type VARCHAR(50) NOT NULL,
  entity_id BIGINT,
  changes JSONB,
  ip_address INET,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_entity_type ON audit_logs(entity_type);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at DESC);

-- ============================================================================
-- VIEWS for convenient queries
-- ============================================================================

-- View for rants with user info and stats
CREATE VIEW rants_with_details AS
SELECT
  r.id,
  r.user_id,
  CASE WHEN r.is_anonymous THEN NULL ELSE u.username END AS username,
  CASE WHEN r.is_anonymous THEN 'Anonymous' ELSE u.display_name END AS display_name,
  CASE WHEN r.is_anonymous THEN NULL ELSE u.avatar_url END AS avatar_url,
  r.content,
  r.is_anonymous,
  r.is_rant_of_day,
  COALESCE(rs.comment_count, 0) AS comment_count,
  COALESCE(
    rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count,
    0
  ) AS reaction_count,
  rs.supportive_count,
  rs.helpful_count,
  rs.funny_count,
  rs.inspiring_count,
  r.created_at,
  r.updated_at
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
ORDER BY r.created_at DESC;

-- View for comments with user info and stats
CREATE VIEW comments_with_details AS
SELECT
  c.id,
  c.rant_id,
  c.user_id,
  CASE WHEN c.is_anonymous THEN NULL ELSE u.username END AS username,
  CASE WHEN c.is_anonymous THEN 'Anonymous' ELSE u.display_name END AS display_name,
  CASE WHEN c.is_anonymous THEN NULL ELSE u.avatar_url END AS avatar_url,
  c.content,
  c.is_anonymous,
  COALESCE(
    cs.supportive_count + cs.helpful_count + cs.funny_count + cs.inspiring_count,
    0
  ) AS reaction_count,
  cs.supportive_count,
  cs.helpful_count,
  cs.funny_count,
  cs.inspiring_count,
  c.created_at,
  c.updated_at
FROM comments c
LEFT JOIN users u ON c.user_id = u.id
LEFT JOIN comment_stats cs ON c.id = cs.comment_id
ORDER BY c.created_at DESC;

-- View for user profiles with stats
CREATE VIEW user_profiles AS
SELECT
  u.id,
  u.username,
  u.email,
  u.display_name,
  u.bio,
  u.avatar_url,
  u.is_active,
  u.last_login_at,
  COALESCE(us.rants_count, 0) AS rants_count,
  COALESCE(us.comments_count, 0) AS comments_count,
  COALESCE(us.followers_count, 0) AS followers_count,
  COALESCE(us.following_count, 0) AS following_count,
  u.created_at,
  u.updated_at
FROM users u
LEFT JOIN user_stats us ON u.id = us.user_id;

-- ============================================================================
-- PERMISSIONS (PostgreSQL role-based access control)
-- ============================================================================
-- Create application role with limited permissions
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'gorant_app') THEN
    CREATE ROLE gorant_app WITH PASSWORD 'change_me_in_production' LOGIN;
  END IF;
END
$$;

-- Grant read permissions on all tables
GRANT SELECT ON users, rants, comments, reactions, reports, user_stats, rant_stats, comment_stats, follows, audit_logs TO gorant_app;
GRANT SELECT ON rants_with_details, comments_with_details, user_profiles TO gorant_app;

-- Grant write permissions on specific tables
GRANT INSERT, UPDATE ON users, rants, comments, reactions, reports, user_stats, rant_stats, comment_stats, follows, audit_logs TO gorant_app;

-- Grant delete on user-specific content
GRANT DELETE ON rants, comments TO gorant_app;

-- Grant sequence permissions (for SERIAL/BIGSERIAL)
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO gorant_app;

-- ============================================================================
-- COMMENTS
-- ============================================================================
COMMENT ON TABLE users IS 'Stores user account information';
COMMENT ON TABLE rants IS 'Stores user rants with support for anonymous posting';
COMMENT ON TABLE comments IS 'Stores comments on rants with anonymous posting support';
COMMENT ON TABLE reactions IS 'Stores reactions (supportive, helpful, funny, inspiring) on rants and comments';
COMMENT ON TABLE reports IS 'Stores user reports for inappropriate content or behavior';
COMMENT ON TABLE user_stats IS 'Denormalized user statistics for performance';
COMMENT ON TABLE rant_stats IS 'Denormalized rant statistics for performance';
COMMENT ON TABLE comment_stats IS 'Denormalized comment statistics for performance';
COMMENT ON TABLE follows IS 'Stores follow relationships between users';
COMMENT ON TABLE audit_logs IS 'Audit trail of important actions';

COMMENT ON COLUMN rants.is_anonymous IS 'When true, user_id is hidden from display';
COMMENT ON COLUMN rants.is_rant_of_day IS 'Flag for featured daily rant';
COMMENT ON COLUMN reactions.reaction_type IS 'One of: supportive, helpful, funny, inspiring';
COMMENT ON COLUMN reports.status IS 'One of: pending, under_review, resolved, dismissed';
