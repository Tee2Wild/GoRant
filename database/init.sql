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
-- Anonymous Posting Enhancement for GoRant
-- Adds alias generation and consistency within comment threads

-- ============================================================================
-- DATABASE SCHEMA CHANGES
-- ============================================================================

-- Add anonymous alias fields to rants and comments
ALTER TABLE rants ADD COLUMN anonymous_alias VARCHAR(50);
ALTER TABLE comments ADD COLUMN anonymous_alias VARCHAR(50);

-- Create indexes for anonymous alias queries
CREATE INDEX idx_rants_anonymous_alias ON rants(anonymous_alias) WHERE is_anonymous = true;
CREATE INDEX idx_comments_anonymous_alias ON comments(anonymous_alias) WHERE is_anonymous = true;
CREATE INDEX idx_comments_rant_anonymous_alias ON comments(rant_id, anonymous_alias) WHERE is_anonymous = true;

-- ============================================================================
-- ANONYMOUS ALIAS GENERATION FUNCTIONS
-- ============================================================================

-- Generate a random anonymous alias
CREATE OR REPLACE FUNCTION generate_anonymous_alias()
RETURNS VARCHAR(50) AS $$
DECLARE
    adjectives TEXT[] := ARRAY[
        'Mysterious', 'Shadow', 'Ghost', 'Phantom', 'Enigmatic', 'Veiled', 'Masked',
        'Cloaked', 'Hidden', 'Secret', 'Anonymous', 'Unknown', 'Nameless',
        'Silent', 'Whispering', 'Elusive', 'Cryptic', 'Obscure', 'Arcane'
    ];
    animals TEXT[] := ARRAY[
        'Fox', 'Wolf', 'Owl', 'Raven', 'Cat', 'Tiger', 'Eagle', 'Bear',
        'Lion', 'Panda', 'Koala', 'Penguin', 'Dolphin', 'Shark', 'Falcon',
        'Hawk', 'Dragon', 'Phoenix', 'Unicorn', 'Griffin'
    ];
    alias VARCHAR(50);
    counter INTEGER := 0;
BEGIN
    -- Generate unique alias
    LOOP
        alias := adjectives[(random() * array_length(adjectives, 1) + 1)::int] ||
                animals[(random() * array_length(animals, 1) + 1)::int] ||
                (random() * 99 + 1)::text;

        -- Check if alias already exists (to ensure uniqueness)
        EXIT WHEN NOT EXISTS (
            SELECT 1 FROM (
                SELECT anonymous_alias FROM rants WHERE is_anonymous = true
                UNION
                SELECT anonymous_alias FROM comments WHERE is_anonymous = true
            ) existing_aliases
            WHERE existing_aliases.anonymous_alias = alias
        );

        counter := counter + 1;

        -- Prevent infinite loop (though very unlikely)
        IF counter > 100 THEN
            alias := 'AnonymousUser' || (random() * 99999 + 1)::text;
            EXIT;
        END IF;
    END LOOP;

    RETURN alias;
END;
$$ LANGUAGE plpgsql;

-- Get or create anonymous alias for a user within a rant thread
CREATE OR REPLACE FUNCTION get_or_create_anonymous_alias(
    p_user_id BIGINT,
    p_rant_id BIGINT,
    p_is_for_rant BOOLEAN DEFAULT false
)
RETURNS VARCHAR(50) AS $$
DECLARE
    existing_alias VARCHAR(50);
BEGIN
    -- If this is for a rant, check if user already has an alias on this rant
    IF p_is_for_rant THEN
        SELECT anonymous_alias INTO existing_alias
        FROM rants
        WHERE user_id = p_user_id AND id = p_rant_id AND is_anonymous = true;

        IF existing_alias IS NOT NULL THEN
            RETURN existing_alias;
        END IF;
    ELSE
        -- For comments, check if user already commented anonymously on this rant
        SELECT anonymous_alias INTO existing_alias
        FROM comments
        WHERE user_id = p_user_id AND rant_id = p_rant_id AND is_anonymous = true
        LIMIT 1;

        IF existing_alias IS NOT NULL THEN
            RETURN existing_alias;
        END IF;
    END IF;

    -- Generate new alias if none exists
    RETURN generate_anonymous_alias();
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- UPDATED RANT CREATION WITH ANONYMOUS SUPPORT
-- ============================================================================

-- Function to create a rant with anonymous alias support
CREATE OR REPLACE FUNCTION create_rant(
    p_content TEXT,
    p_is_anonymous BOOLEAN DEFAULT false,
    p_user_id BIGINT DEFAULT NULL
)
RETURNS BIGINT AS $$
DECLARE
    rant_id BIGINT;
    alias VARCHAR(50);
BEGIN
    -- Validate input
    IF p_content IS NULL OR LENGTH(TRIM(p_content)) = 0 THEN
        RAISE EXCEPTION 'Rant content cannot be empty';
    END IF;

    IF LENGTH(p_content) > 300 THEN
        RAISE EXCEPTION 'Rant content cannot exceed 300 characters';
    END IF;

    -- Anonymous posting validation
    IF p_is_anonymous AND p_user_id IS NULL THEN
        -- Fully anonymous (no user account)
        alias := generate_anonymous_alias();
    ELSIF p_is_anonymous AND p_user_id IS NOT NULL THEN
        -- User choosing to post anonymously
        alias := generate_anonymous_alias();
    ELSE
        -- Regular post
        alias := NULL;
    END IF;

    -- Insert rant
    INSERT INTO rants (user_id, content, is_anonymous, anonymous_alias, created_at, updated_at)
    VALUES (p_user_id, TRIM(p_content), p_is_anonymous, alias, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    RETURNING id INTO rant_id;

    -- Initialize rant stats
    INSERT INTO rant_stats (rant_id, comment_count, supportive_count, helpful_count, funny_count, inspiring_count)
    VALUES (rant_id, 0, 0, 0, 0, 0);

    -- Log the creation
    INSERT INTO audit_logs (user_id, action, entity_type, entity_id, changes, ip_address)
    VALUES (
        p_user_id,
        CASE WHEN p_is_anonymous THEN 'rant_created_anonymous' ELSE 'rant_created' END,
        'rant',
        rant_id,
        jsonb_build_object('content_length', LENGTH(p_content), 'is_anonymous', p_is_anonymous),
        '127.0.0.1'
    );

    RETURN rant_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- UPDATED COMMENT CREATION WITH ANONYMOUS SUPPORT
-- ============================================================================

-- Function to create a comment with anonymous alias consistency
CREATE OR REPLACE FUNCTION create_comment(
    p_rant_id BIGINT,
    p_content TEXT,
    p_is_anonymous BOOLEAN DEFAULT false,
    p_user_id BIGINT DEFAULT NULL
)
RETURNS BIGINT AS $$
DECLARE
    comment_id BIGINT;
    alias VARCHAR(50);
BEGIN
    -- Validate input
    IF p_content IS NULL OR LENGTH(TRIM(p_content)) = 0 THEN
        RAISE EXCEPTION 'Comment content cannot be empty';
    END IF;

    IF LENGTH(p_content) > 1000 THEN
        RAISE EXCEPTION 'Comment content cannot exceed 1000 characters';
    END IF;

    -- Validate rant exists
    IF NOT EXISTS (SELECT 1 FROM rants WHERE id = p_rant_id) THEN
        RAISE EXCEPTION 'Rant does not exist';
    END IF;

    -- Generate or get existing alias for consistency
    IF p_is_anonymous THEN
        IF p_user_id IS NOT NULL THEN
            -- User choosing anonymous - get consistent alias for this thread
            alias := get_or_create_anonymous_alias(p_user_id, p_rant_id, false);
        ELSE
            -- Fully anonymous - generate new alias
            alias := generate_anonymous_alias();
        END IF;
    ELSE
        alias := NULL;
    END IF;

    -- Insert comment
    INSERT INTO comments (rant_id, user_id, content, is_anonymous, anonymous_alias, created_at, updated_at)
    VALUES (p_rant_id, p_user_id, TRIM(p_content), p_is_anonymous, alias, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    RETURNING id INTO comment_id;

    -- Initialize comment stats
    INSERT INTO comment_stats (comment_id, supportive_count, helpful_count, funny_count, inspiring_count)
    VALUES (comment_id, 0, 0, 0, 0);

    -- Update rant comment count
    UPDATE rant_stats
    SET comment_count = comment_count + 1, updated_at = CURRENT_TIMESTAMP
    WHERE rant_id = p_rant_id;

    -- Log the creation
    INSERT INTO audit_logs (user_id, action, entity_type, entity_id, changes, ip_address)
    VALUES (
        p_user_id,
        CASE WHEN p_is_anonymous THEN 'comment_created_anonymous' ELSE 'comment_created' END,
        'comment',
        comment_id,
        jsonb_build_object('rant_id', p_rant_id, 'content_length', LENGTH(p_content), 'is_anonymous', p_is_anonymous),
        '127.0.0.1'
    );

    RETURN comment_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- UPDATED VIEW FOR ANONYMOUS DISPLAY
-- ============================================================================

-- Update the rants_with_details view to include anonymous aliases
CREATE OR REPLACE VIEW rants_with_details AS
SELECT
  r.id,
  r.user_id,
  r.content,
  r.is_anonymous,
  r.anonymous_alias,
  r.is_rant_of_day,
  r.created_at,
  r.updated_at,
  -- Display name logic with anonymous support
  CASE
    WHEN r.is_anonymous THEN COALESCE(r.anonymous_alias, 'Anonymous')
    ELSE u.display_name
  END as display_name,
  -- Username logic with anonymous support
  CASE
    WHEN r.is_anonymous THEN COALESCE(r.anonymous_alias, 'Anonymous')
    ELSE u.username
  END as username,
  -- Avatar logic (anonymous users don't have avatars)
  CASE
    WHEN r.is_anonymous THEN NULL
    ELSE u.avatar_url
  END as avatar_url,
  -- Stats
  COALESCE(rs.comment_count, 0) as comment_count,
  COALESCE(rs.supportive_count, 0) as supportive_count,
  COALESCE(rs.helpful_count, 0) as helpful_count,
  COALESCE(rs.funny_count, 0) as funny_count,
  COALESCE(rs.inspiring_count, 0) as inspiring_count,
  COALESCE(
    rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count,
    0
  ) as reaction_count
FROM rants r
LEFT JOIN users u ON r.user_id = u.id AND r.is_anonymous = false
LEFT JOIN rant_stats rs ON r.id = rs.rant_id;

-- Update the comments_with_details view to include anonymous aliases
CREATE OR REPLACE VIEW comments_with_details AS
SELECT
  c.id,
  c.rant_id,
  c.user_id,
  c.content,
  c.is_anonymous,
  c.anonymous_alias,
  c.created_at,
  c.updated_at,
  -- Display name logic with anonymous support
  CASE
    WHEN c.is_anonymous THEN COALESCE(c.anonymous_alias, 'Anonymous')
    ELSE u.display_name
  END as display_name,
  -- Username logic with anonymous support
  CASE
    WHEN c.is_anonymous THEN COALESCE(c.anonymous_alias, 'Anonymous')
    ELSE u.username
  END as username,
  -- Avatar logic (anonymous users don't have avatars)
  CASE
    WHEN c.is_anonymous THEN NULL
    ELSE u.avatar_url
  END as avatar_url,
  -- Stats
  COALESCE(cs.supportive_count, 0) as supportive_count,
  COALESCE(cs.helpful_count, 0) as helpful_count,
  COALESCE(cs.funny_count, 0) as funny_count,
  COALESCE(cs.inspiring_count, 0) as inspiring_count,
  COALESCE(
    cs.supportive_count + cs.helpful_count + cs.funny_count + cs.inspiring_count,
    0
  ) as reaction_count
FROM comments c
LEFT JOIN users u ON c.user_id = u.id AND c.is_anonymous = false
LEFT JOIN comment_stats cs ON c.id = cs.comment_id;

-- ============================================================================
-- UTILITY FUNCTIONS
-- ============================================================================

-- Get all aliases used by a user in a rant thread
CREATE OR REPLACE FUNCTION get_user_aliases_in_thread(p_user_id BIGINT, p_rant_id BIGINT)
RETURNS TABLE(alias VARCHAR(50), post_type VARCHAR(20)) AS $$
BEGIN
    RETURN QUERY
    -- Rant aliases
    SELECT r.anonymous_alias, 'rant'::VARCHAR(20)
    FROM rants r
    WHERE r.user_id = p_user_id AND r.id = p_rant_id AND r.is_anonymous = true AND r.anonymous_alias IS NOT NULL
    UNION
    -- Comment aliases
    SELECT c.anonymous_alias, 'comment'::VARCHAR(20)
    FROM comments c
    WHERE c.user_id = p_user_id AND c.rant_id = p_rant_id AND c.is_anonymous = true AND c.anonymous_alias IS NOT NULL;
END;
$$ LANGUAGE plpgsql;

-- Check if alias is available (for uniqueness)
CREATE OR REPLACE FUNCTION is_alias_available(p_alias VARCHAR(50))
RETURNS BOOLEAN AS $$
BEGIN
    RETURN NOT EXISTS (
        SELECT 1 FROM (
            SELECT anonymous_alias FROM rants WHERE is_anonymous = true AND anonymous_alias = p_alias
            UNION
            SELECT anonymous_alias FROM comments WHERE is_anonymous = true AND anonymous_alias = p_alias
        ) existing_aliases
    );
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- MIGRATION HELPERS
-- ============================================================================

-- Backfill anonymous aliases for existing anonymous posts
CREATE OR REPLACE FUNCTION backfill_anonymous_aliases()
RETURNS VOID AS $$
DECLARE
    rant_record RECORD;
    comment_record RECORD;
BEGIN
    -- Update existing anonymous rants without aliases
    FOR rant_record IN
        SELECT id, user_id FROM rants
        WHERE is_anonymous = true AND anonymous_alias IS NULL
    LOOP
        UPDATE rants
        SET anonymous_alias = get_or_create_anonymous_alias(rant_record.user_id, rant_record.id, true)
        WHERE id = rant_record.id;
    END LOOP;

    -- Update existing anonymous comments without aliases
    FOR comment_record IN
        SELECT id, user_id, rant_id FROM comments
        WHERE is_anonymous = true AND anonymous_alias IS NULL
    LOOP
        UPDATE comments
        SET anonymous_alias = get_or_create_anonymous_alias(comment_record.user_id, comment_record.rant_id, false)
        WHERE id = comment_record.id;
    END LOOP;

    RAISE NOTICE 'Anonymous aliases backfilled successfully';
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================

/*
-- Create an anonymous rant
SELECT create_rant(NULL, 'This is my anonymous rant!', true);

-- Create a rant from authenticated user choosing anonymous
SELECT create_rant(123, 'Posting anonymously as a logged-in user', true);

-- Create a regular rant
SELECT create_rant(123, 'Regular rant from authenticated user', false);

-- Create anonymous comment (will get consistent alias if user already posted anonymously on this rant)
SELECT create_comment(456, 123, 'Anonymous comment with consistent alias', true);

-- View rants with anonymous display names
SELECT * FROM rants_with_details WHERE is_anonymous = true;

-- View comments with anonymous display names
SELECT * FROM comments_with_details WHERE is_anonymous = true;

-- Backfill aliases for existing anonymous posts
SELECT backfill_anonymous_aliases();

-- Check user's aliases in a thread
SELECT * FROM get_user_aliases_in_thread(123, 456);
*/-- GoRant "Rant of the Day" Algorithm
-- This file contains the SQL functions and queries for selecting the daily top rant

-- ============================================================================
-- RANT OF THE DAY SCORING FUNCTION
-- ============================================================================
-- Calculates a comprehensive score for rants based on multiple factors:
-- 1. Direct reactions on the rant (weighted by positivity)
-- 2. Quality and positivity of comments
-- 3. Recency factor (posts in last 24 hours, with time decay)
-- 4. Engagement level (comment count and reaction diversity)

CREATE OR REPLACE FUNCTION calculate_rant_score(rant_id_param BIGINT)
RETURNS DECIMAL AS $$
DECLARE
    -- Direct rant reactions (weighted by positivity)
    supportive_reactions INT;
    helpful_reactions INT;
    funny_reactions INT;
    inspiring_reactions INT;
    total_rant_reactions INT;

    -- Comment quality metrics
    comment_count INT;
    avg_comment_reactions DECIMAL;
    positive_comment_ratio DECIMAL;

    -- Time-based factors
    hours_since_post DECIMAL;
    recency_multiplier DECIMAL;

    -- Final score components
    reaction_score DECIMAL;
    comment_quality_score DECIMAL;
    engagement_score DECIMAL;
    final_score DECIMAL;

BEGIN
    -- Get direct reactions on the rant
    SELECT
        COALESCE(supportive_count, 0),
        COALESCE(helpful_count, 0),
        COALESCE(funny_count, 0),
        COALESCE(inspiring_count, 0),
        COALESCE(supportive_count + helpful_count + funny_count + inspiring_count, 0)
    INTO supportive_reactions, helpful_reactions, funny_reactions, inspiring_reactions, total_rant_reactions
    FROM rant_stats
    WHERE rant_id = rant_id_param;

    -- Get comment metrics
    SELECT
        COALESCE(rs.comment_count, 0),
        CASE
            WHEN COALESCE(rs.comment_count, 0) > 0 THEN
                -- Average reactions per comment (weighted by positivity)
                COALESCE(AVG(
                    CASE
                        WHEN cs.supportive_count > 0 OR cs.helpful_count > 0 THEN
                            (cs.supportive_count * 2.0) + (cs.helpful_count * 1.5) + (cs.funny_count * 1.0) + (cs.inspiring_count * 1.2)
                        ELSE 0
                    END
                ), 0)
            ELSE 0
        END,
        CASE
            WHEN COALESCE(rs.comment_count, 0) > 0 THEN
                -- Ratio of comments with positive reactions
                COUNT(CASE WHEN (cs.supportive_count + cs.helpful_count) > 0 THEN 1 END)::DECIMAL /
                GREATEST(rs.comment_count, 1)
            ELSE 0
        END
    INTO comment_count, avg_comment_reactions, positive_comment_ratio
    FROM rant_stats rs
    LEFT JOIN comments c ON c.rant_id = rs.rant_id
    LEFT JOIN comment_stats cs ON cs.comment_id = c.id
    WHERE rs.rant_id = rant_id_param
    GROUP BY rs.rant_id, rs.comment_count;

    -- Calculate time-based factors
    SELECT EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.created_at)) / 3600
    INTO hours_since_post
    FROM rants r
    WHERE r.id = rant_id_param;

    -- Recency multiplier: posts in first 12 hours get bonus, then decay
    recency_multiplier := GREATEST(0.5, 1.0 - (hours_since_post / 48.0));

    -- Calculate reaction score (weighted by positivity)
    -- Supportive = 3 points, Helpful = 2 points, Funny/Inspiring = 1 point each
    reaction_score := (
        (supportive_reactions * 3.0) +
        (helpful_reactions * 2.0) +
        (funny_reactions * 1.0) +
        (inspiring_reactions * 1.0)
    );

    -- Calculate comment quality score
    -- Rewards both quantity and quality of comments
    comment_quality_score := (
        (comment_count * 2.0) +  -- Base points for each comment
        (avg_comment_reactions * 1.5) +  -- Bonus for reaction quality
        (positive_comment_ratio * comment_count * 3.0)  -- Bonus for positive engagement
    );

    -- Calculate engagement score
    -- Rewards diverse engagement patterns
    engagement_score := (
        total_rant_reactions * 1.0 +  -- Direct reactions
        LEAST(comment_count, 10) * 0.5 +  -- Comment participation (capped)
        CASE
            WHEN total_rant_reactions > 0 AND comment_count > 0 THEN 2.0  -- Discussion bonus
            ELSE 0
        END
    );

    -- Calculate final score with time weighting
    final_score := (
        (reaction_score * 0.4) +           -- 40% weight on direct reactions
        (comment_quality_score * 0.4) +    -- 40% weight on comment quality
        (engagement_score * 0.2)           -- 20% weight on engagement
    ) * recency_multiplier;

    RETURN final_score;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- SELECT RANT OF THE DAY
-- ============================================================================
-- Returns the top-scoring rant from the last 24 hours

CREATE OR REPLACE FUNCTION get_rant_of_the_day()
RETURNS TABLE (
    rant_id BIGINT,
    user_id BIGINT,
    username VARCHAR(50),
    display_name VARCHAR(100),
    content TEXT,
    is_anonymous BOOLEAN,
    score DECIMAL,
    total_reactions INT,
    comment_count INT,
    created_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
    RETURN QUERY
    WITH rant_scores AS (
        SELECT
            r.id as rant_id,
            r.user_id,
            r.content,
            r.is_anonymous,
            r.created_at,
            calculate_rant_score(r.id) as score,
            COALESCE(rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count, 0) as total_reactions,
            COALESCE(rs.comment_count, 0) as comment_count
        FROM rants r
        LEFT JOIN rant_stats rs ON r.id = rs.rant_id
        WHERE r.created_at >= CURRENT_TIMESTAMP - INTERVAL '24 hours'
          AND r.is_rant_of_day = false  -- Don't include already selected rants
    )
    SELECT
        rs.rant_id,
        rs.user_id,
        CASE WHEN rs.is_anonymous THEN NULL ELSE u.username END as username,
        CASE WHEN rs.is_anonymous THEN 'Anonymous' ELSE u.display_name END as display_name,
        rs.content,
        rs.is_anonymous,
        rs.score,
        rs.total_reactions,
        rs.comment_count,
        rs.created_at
    FROM rant_scores rs
    LEFT JOIN users u ON rs.user_id = u.id
    ORDER BY rs.score DESC
    LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- UPDATE RANT OF THE DAY
-- ============================================================================
-- Marks the top rant as "rant of the day" and unmarks previous ones

CREATE OR REPLACE FUNCTION update_rant_of_the_day()
RETURNS BIGINT AS $$
DECLARE
    top_rant_id BIGINT;
BEGIN
    -- Get the current top rant
    SELECT rant_id INTO top_rant_id
    FROM get_rant_of_the_day()
    LIMIT 1;

    IF top_rant_id IS NOT NULL THEN
        -- Unmark previous rant of the day (only for today's selection)
        UPDATE rants
        SET is_rant_of_day = false,
            updated_at = CURRENT_TIMESTAMP
        WHERE is_rant_of_day = true
          AND DATE(created_at) = CURRENT_DATE;

        -- Mark new rant of the day
        UPDATE rants
        SET is_rant_of_day = true,
            updated_at = CURRENT_TIMESTAMP
        WHERE id = top_rant_id;

        -- Log the selection
        INSERT INTO audit_logs (
            user_id,
            action,
            entity_type,
            entity_id,
            changes,
            ip_address
        ) VALUES (
            NULL,  -- System action
            'rant_of_day_selected',
            'rant',
            top_rant_id,
            jsonb_build_object('selected_at', CURRENT_TIMESTAMP, 'algorithm_version', '1.0'),
            '127.0.0.1'
        );
    END IF;

    RETURN top_rant_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- GET CURRENT RANT OF THE DAY
-- ============================================================================
-- Returns today's rant of the day with full details

CREATE OR REPLACE FUNCTION get_current_rant_of_the_day()
RETURNS TABLE (
    rant_id BIGINT,
    user_id BIGINT,
    username VARCHAR(50),
    display_name VARCHAR(100),
    content TEXT,
    is_anonymous BOOLEAN,
    total_reactions INT,
    comment_count INT,
    created_at TIMESTAMP WITH TIME ZONE,
    score DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        r.id,
        r.user_id,
        CASE WHEN r.is_anonymous THEN NULL ELSE u.username END,
        CASE WHEN r.is_anonymous THEN 'Anonymous' ELSE u.display_name END,
        r.content,
        r.is_anonymous,
        COALESCE(rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count, 0),
        COALESCE(rs.comment_count, 0),
        r.created_at,
        calculate_rant_score(r.id)
    FROM rants r
    LEFT JOIN users u ON r.user_id = u.id
    LEFT JOIN rant_stats rs ON r.id = rs.rant_id
    WHERE r.is_rant_of_day = true
      AND DATE(r.created_at) = CURRENT_DATE
    ORDER BY r.created_at DESC
    LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- SCHEDULED JOB TO RUN DAILY
-- ============================================================================
-- This can be called by a cron job or scheduled task every day at midnight

CREATE OR REPLACE FUNCTION run_daily_rant_selection()
RETURNS VOID AS $$
DECLARE
    selected_rant_id BIGINT;
BEGIN
    -- Update rant of the day
    SELECT update_rant_of_the_day() INTO selected_rant_id;

    -- Log the daily selection
    RAISE NOTICE 'Rant of the Day selected: %', selected_rant_id;

    -- Optional: Send notifications, update caches, etc.
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- UTILITY FUNCTIONS FOR ANALYSIS
-- ============================================================================

-- Get top rants from last 24 hours (for debugging/analysis)
CREATE OR REPLACE FUNCTION get_top_rants_last_24h(limit_count INT DEFAULT 10)
RETURNS TABLE (
    rant_id BIGINT,
    content TEXT,
    score DECIMAL,
    total_reactions INT,
    comment_count INT,
    created_at TIMESTAMP WITH TIME ZONE,
    rank BIGINT
) AS $$
BEGIN
    RETURN QUERY
    WITH ranked_rants AS (
        SELECT
            r.id,
            LEFT(r.content, 100) || CASE WHEN LENGTH(r.content) > 100 THEN '...' ELSE '' END as content,
            calculate_rant_score(r.id) as score,
            COALESCE(rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count, 0) as total_reactions,
            COALESCE(rs.comment_count, 0) as comment_count,
            r.created_at,
            ROW_NUMBER() OVER (ORDER BY calculate_rant_score(r.id) DESC) as rank
        FROM rants r
        LEFT JOIN rant_stats rs ON r.id = rs.rant_id
        WHERE r.created_at >= CURRENT_TIMESTAMP - INTERVAL '24 hours'
    )
    SELECT * FROM ranked_rants
    WHERE rank <= limit_count
    ORDER BY rank;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- USAGE EXAMPLES
-- ============================================================================

/*
-- Select today's rant of the day:
SELECT * FROM get_rant_of_the_day();

-- Update the rant of the day (run daily):
SELECT update_rant_of_the_day();

-- Get current rant of the day:
SELECT * FROM get_current_rant_of_the_day();

-- Run daily selection (for cron jobs):
SELECT run_daily_rant_selection();

-- Analyze top rants (for debugging):
SELECT * FROM get_top_rants_last_24h(5);

-- Calculate score for specific rant:
SELECT calculate_rant_score(123);

-- Example query to see scoring breakdown:
WITH rant_analysis AS (
    SELECT
        r.id,
        r.content,
        calculate_rant_score(r.id) as total_score,
        COALESCE(rs.supportive_count, 0) as supportive,
        COALESCE(rs.helpful_count, 0) as helpful,
        COALESCE(rs.funny_count, 0) as funny,
        COALESCE(rs.inspiring_count, 0) as inspiring,
        COALESCE(rs.comment_count, 0) as comments
    FROM rants r
    LEFT JOIN rant_stats rs ON r.id = rs.rant_id
    WHERE r.created_at >= CURRENT_TIMESTAMP - INTERVAL '24 hours'
    ORDER BY calculate_rant_score(r.id) DESC
    LIMIT 5
)
SELECT * FROM rant_analysis;
*/-- GoRant Seed Data for Development/Testing
-- Load this after DATABASE.sql: psql -d gorant -f SEED_DATA.sql

-- Note: In production, use proper password hashing in your application
-- These are placeholder hashes. Use bcrypt/Argon2 in production!

-- ============================================================================
-- CLEAR EXISTING DATA (for idempotency)
-- ============================================================================
TRUNCATE TABLE audit_logs CASCADE;
TRUNCATE TABLE reports CASCADE;
TRUNCATE TABLE reactions CASCADE;
TRUNCATE TABLE comments CASCADE;
TRUNCATE TABLE follows CASCADE;
TRUNCATE TABLE comment_stats CASCADE;
TRUNCATE TABLE rant_stats CASCADE;
TRUNCATE TABLE user_stats CASCADE;
TRUNCATE TABLE rants CASCADE;
TRUNCATE TABLE users CASCADE;

-- Reset sequences
ALTER SEQUENCE users_id_seq RESTART WITH 1;
ALTER SEQUENCE rants_id_seq RESTART WITH 1;
ALTER SEQUENCE comments_id_seq RESTART WITH 1;
ALTER SEQUENCE reactions_id_seq RESTART WITH 1;
ALTER SEQUENCE reports_id_seq RESTART WITH 1;

-- ============================================================================
-- SEED USERS
-- ============================================================================
INSERT INTO users (username, email, password_hash, display_name, bio, avatar_url, is_active, last_login_at, created_at) VALUES
(
  'john_doe',
  'john@example.com',
  '$2b$12$abc123def456ghi789jkl', -- bcrypt hash
  'John Doe',
  'Software engineer and coffee enthusiast ☕️',
  'https://api.example.com/avatars/john.jpg',
  true,
  NOW() - INTERVAL '1 day',
  NOW() - INTERVAL '30 days'
),
(
  'jane_smith',
  'jane@example.com',
  '$2b$12$xyz789uvw012ABC123def',
  'Jane Smith',
  'Designer and traveler 🌍',
  'https://api.example.com/avatars/jane.jpg',
  true,
  NOW() - INTERVAL '2 hours',
  NOW() - INTERVAL '45 days'
),
(
  'alice_wonder',
  'alice@example.com',
  '$2b$12$lmn456opq789rst012uvw',
  'Alice Wonder',
  'Product manager by day, gamer by night 🎮',
  'https://api.example.com/avatars/alice.jpg',
  true,
  NOW() - INTERVAL '3 days',
  NOW() - INTERVAL '20 days'
),
(
  'bob_builder',
  'bob@example.com',
  '$2b$12$xyz123abc456def789ghi',
  'Bob Builder',
  'Can we fix it? yes we can! 🔨',
  'https://api.example.com/avatars/bob.jpg',
  true,
  NOW() - INTERVAL '5 hours',
  NOW() - INTERVAL '60 days'
),
(
  'charlie_brown',
  'charlie@example.com',
  '$2b$12$pqr789stu012vwx123yz',
  'Charlie Brown',
  'Teacher and educator 📚',
  'https://api.example.com/avatars/charlie.jpg',
  false, -- inactive user
  NOW() - INTERVAL '90 days',
  NOW() - INTERVAL '100 days'
);

-- ============================================================================
-- SEED USER STATS
-- ============================================================================
INSERT INTO user_stats (user_id, rants_count, comments_count, followers_count, following_count, updated_at) VALUES
(1, 5, 12, 23, 18, NOW()),
(2, 8, 15, 45, 32, NOW()),
(3, 3, 8, 12, 25, NOW()),
(4, 6, 20, 67, 44, NOW()),
(5, 2, 3, 5, 10, NOW());

-- ============================================================================
-- SEED RANTS
-- ============================================================================
INSERT INTO rants (user_id, content, is_anonymous, is_rant_of_day, created_at, updated_at) VALUES
-- Recent rants
(1, 'Just spent 3 hours debugging a missing semicolon! Why JavaScript, why?! 😤', false, false, NOW() - INTERVAL '2 hours', NOW() - INTERVAL '2 hours'),
(2, 'Coffee machine broke on a Monday morning. This is a disaster. ☕😩', false, false, NOW() - INTERVAL '4 hours', NOW() - INTERVAL '4 hours'),
(NULL, 'Sometimes you just need to let things go and focus on what you can control.', true, false, NOW() - INTERVAL '6 hours', NOW() - INTERVAL '6 hours'),
(3, 'Finally finished that project everyone was stressing about! 🎉', false, true, NOW() - INTERVAL '10 hours', NOW() - INTERVAL '10 hours'),
(4, 'Why do meetings about meetings exist? Productivity 0', false, false, NOW() - INTERVAL '12 hours', NOW() - INTERVAL '12 hours'),

-- Older rants  
(1, 'Learning new frameworks is like climbing a mountain 🏔️', false, false, NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days'),
(NULL, 'Everyone has bad days. Remember to be kind to yourself and others. 💚', true, false, NOW() - INTERVAL '3 days', NOW() - INTERVAL '3 days'),
(2, 'Cooking a new recipe tonight. Wish me luck! 👨‍🍳', false, false, NOW() - INTERVAL '4 days', NOW() - INTERVAL '4 days'),
(4, 'Just realized how much time I waste scrolling. Need to change this habit.', false, false, NOW() - INTERVAL '5 days', NOW() - INTERVAL '5 days'),
(3, 'The internet was down for 2 hours. Felt like I was back in 1995! 📡', false, false, NOW() - INTERVAL '1 week', NOW() - INTERVAL '1 week');

-- ============================================================================
-- SEED RANT STATS
-- ============================================================================
INSERT INTO rant_stats (rant_id, comment_count, supportive_count, helpful_count, funny_count, inspiring_count, updated_at) VALUES
(1, 3, 2, 5, 8, 1, NOW()),
(2, 5, 4, 2, 10, 0, NOW()),
(3, 2, 8, 1, 0, 5, NOW()),
(4, 4, 1, 10, 0, 8, NOW()),
(5, 1, 2, 1, 15, 0, NOW()),
(6, 2, 3, 4, 1, 2, NOW()),
(7, 3, 12, 2, 0, 6, NOW()),
(8, 1, 2, 3, 5, 1, NOW()),
(9, 0, 5, 8, 2, 3, NOW()),
(10, 2, 1, 2, 8, 0, NOW());

-- ============================================================================
-- SEED COMMENTS
-- ============================================================================
INSERT INTO comments (rant_id, user_id, content, is_anonymous, created_at, updated_at) VALUES
-- Comments on rant 1 (JavaScript semicolon)
(1, 2, 'Haha been there! Use a linter like ESLint to catch that next time.', false, NOW() - INTERVAL '1.5 hours', NOW() - INTERVAL '1.5 hours'),
(1, 4, 'This is why I switched to TypeScript. Never again!', false, NOW() - INTERVAL '1 hour', NOW() - INTERVAL '1 hour'),
(1, NULL, 'Semicolons are optional in JS. Some people intentionally omit them. Maybe that\'s your style?', true, NOW() - INTERVAL '30 minutes', NOW() - INTERVAL '30 minutes'),

-- Comments on rant 2 (Coffee machine)
(2, 1, 'That\'s terrible! Hope it gets fixed soon. Sending you virtual coffee ☕️', false, NOW() - INTERVAL '3.5 hours', NOW() - INTERVAL '3.5 hours'),
(2, 3, 'Have you tried the break room? It might have manual options.', false, NOW() - INTERVAL '3 hours', NOW() - INTERVAL '3 hours'),
(2, 4, 'Time to try tea instead! 🍵', false, NOW() - INTERVAL '2 hours', NOW() - INTERVAL '2 hours'),
(2, NULL, 'I feel for you. Coffee is essential!', true, NOW() - INTERVAL '1 hour', NOW() - INTERVAL '1 hour'),

-- Comments on rant 3 (Anonymous)
(3, 1, 'Wise words! That\'s a great mindset to have.', false, NOW() - INTERVAL '5.5 hours', NOW() - INTERVAL '5.5 hours'),
(3, 3, 'Really needed this today. Thank you.', false, NOW() - INTERVAL '4 hours', NOW() - INTERVAL '4 hours'),

-- Comments on rant 4 (Project done)
(4, 2, 'Amazing! You must feel so relieved! 🎉', false, NOW() - INTERVAL '9 hours', NOW() - INTERVAL '9 hours'),
(4, 1, 'Congratulations! How are you celebrating?', false, NOW() - INTERVAL '8 hours', NOW() - INTERVAL '8 hours'),
(4, NULL, 'The team is probably grateful. Great work!', true, NOW() - INTERVAL '7 hours', NOW() - INTERVAL '7 hours'),

-- Comments on rant 5 (Meetings)
(5, 2, 'I\'ve always wondered the same thing lol', false, NOW() - INTERVAL '11 hours', NOW() - INTERVAL '11 hours');

-- ============================================================================
-- SEED COMMENT STATS
-- ============================================================================
INSERT INTO comment_stats (comment_id, supportive_count, helpful_count, funny_count, inspiring_count, updated_at) VALUES
(1, 0, 2, 1, 0, NOW()),
(2, 1, 5, 0, 0, NOW()),
(3, 0, 1, 0, 0, NOW()),
(4, 3, 0, 0, 0, NOW()),
(5, 0, 3, 0, 0, NOW()),
(6, 0, 0, 5, 0, NOW()),
(7, 2, 0, 0, 0, NOW()),
(8, 5, 0, 0, 3, NOW()),
(9, 3, 0, 0, 2, NOW()),
(10, 2, 0, 0, 0, NOW()),
(11, 1, 4, 0, 2, NOW()),
(12, 2, 0, 0, 0, NOW()),
(13, 0, 0, 1, 0, NOW());

-- ============================================================================
-- SEED REACTIONS
-- ============================================================================
-- Reactions to rants
INSERT INTO reactions (user_id, rant_id, reaction_type, created_at) VALUES
-- Rant 1
(2, 1, 'helpful', NOW() - INTERVAL '1.5 hours'),
(3, 1, 'funny', NOW() - INTERVAL '1.4 hours'),
(4, 1, 'supportive', NOW() - INTERVAL '1.3 hours'),
(1, 1, 'supportive', NOW() - INTERVAL '1.2 hours'),
(3, 1, 'helpful', NOW() - INTERVAL '1.1 hours'),
(2, 1, 'funny', NOW() - INTERVAL '1 hour'),
(4, 1, 'funny', NOW() - INTERVAL '50 minutes'),
(NULL, 1, 'supportive', NOW() - INTERVAL '40 minutes'), -- Anonymous reaction not stored (requires user_id)

-- Rant 2
(1, 2, 'supportive', NOW() - INTERVAL '3.5 hours'),
(3, 2, 'supportive', NOW() - INTERVAL '3 hours'),
(4, 2, 'funny', NOW() - INTERVAL '2.5 hours'),
(1, 2, 'funny', NOW() - INTERVAL '2 hours'),
(3, 2, 'helpful', NOW() - INTERVAL '1.5 hours'),
(2, 2, 'helpful', NOW() - INTERVAL '1 hour'),
(4, 2, 'funny', NOW() - INTERVAL '30 minutes'),
(1, 2, 'helpful', NOW() - INTERVAL '20 minutes'),
(3, 2, 'funny', NOW() - INTERVAL '10 minutes'),
(2, 2, 'funny', NOW() - INTERVAL '5 minutes'),

-- Rant 3 (Anonymous rant)
(1, 3, 'supportive', NOW() - INTERVAL '5.5 hours'),
(2, 3, 'supporting', NOW() - INTERVAL '5 hours'),
(3, 3, 'supportive', NOW() - INTERVAL '4.5 hours'),
(4, 3, 'supportive', NOW() - INTERVAL '4 hours'),
(1, 3, 'inspiring', NOW() - INTERVAL '3.5 hours'),
(2, 3, 'inspiring', NOW() - INTERVAL '3 hours'),
(3, 3, 'inspiring', NOW() - INTERVAL '2.5 hours'),
(4, 3, 'inspiring', NOW() - INTERVAL '2 hours'),
(1, 3, 'helpful', NOW() - INTERVAL '1 hour'),

-- Rant 4 (Rant of day)
(2, 4, 'funny', NOW() - INTERVAL '9 hours'),
(3, 4, 'inspiring', NOW() - INTERVAL '8.5 hours'),
(1, 4, 'helpful', NOW() - INTERVAL '8 hours'),
(2, 4, 'inspiring', NOW() - INTERVAL '7.5 hours'),
(4, 4, 'inspiring', NOW() - INTERVAL '7 hours'),
(3, 4, 'inspiring', NOW() - INTERVAL '6.5 hours'),
(1, 4, 'inspiring', NOW() - INTERVAL '6 hours'),
(2, 4, 'inspiring', NOW() - INTERVAL '5.5 hours'),
(4, 4, 'helpful', NOW() - INTERVAL '5 hours'),
(3, 4, 'helpful', NOW() - INTERVAL '4 hours'),

-- Rant 5
(1, 5, 'funny', NOW() - INTERVAL '11 hours'),
(3, 5, 'funny', NOW() - INTERVAL '10.5 hours'),
(2, 5, 'funny', NOW() - INTERVAL '10 hours'),
(4, 5, 'funny', NOW() - INTERVAL '9.5 hours'),
(1, 5, 'funny', NOW() - INTERVAL '9 hours'),
(3, 5, 'helpful', NOW() - INTERVAL '8.5 hours'),
(4, 5, 'helpful', NOW() - INTERVAL '8 hours'),
(2, 5, 'supportive', NOW() - INTERVAL '7.5 hours'),
(1, 5, 'supportive', NOW() - INTERVAL '7 hours'),
(4, 5, 'supportive', NOW() - INTERVAL '6.5 hours'),

-- Reactions to comments (sample)
(1, NULL, 'supportive', NOW() - INTERVAL '1.4 hours'); -- Comment reaction placeholder

-- ============================================================================
-- SEED FOLLOWS
-- ============================================================================
INSERT INTO follows (follower_id, following_id, created_at) VALUES
(1, 2, NOW() - INTERVAL '25 days'),
(1, 4, NOW() - INTERVAL '20 days'),
(2, 1, NOW() - INTERVAL '20 days'),
(2, 3, NOW() - INTERVAL '15 days'),
(2, 4, NOW() - INTERVAL '10 days'),
(3, 1, NOW() - INTERVAL '18 days'),
(3, 4, NOW() - INTERVAL '12 days'),
(4, 1, NOW() - INTERVAL '30 days'),
(4, 2, NOW() - INTERVAL '28 days'),
(4, 3, NOW() - INTERVAL '8 days'),
(1, 3, NOW() - INTERVAL '5 days'),
(3, 2, NOW() - INTERVAL '3 days');

-- ============================================================================
-- SEED REPORTS
-- ============================================================================
INSERT INTO reports (reporter_id, rant_id, reason, description, status, reviewed_by, review_notes, created_at, updated_at) VALUES
(
  1,
  5,
  'inappropriate',
  'This rant contains language that is not appropriate for the platform.',
  'reviewed',
  4, -- Reviewed by Bob Builder
  'Action taken: Warning sent to user.',
  NOW() - INTERVAL '2 weeks',
  NOW() - INTERVAL '1 week'
),
(
  2,
  8,
  'spam',
  'This appears to be promotional content disguised as a rant.',
  'dismissed',
  4,
  'Investigated and determined to be legitimate content.',
  NOW() - INTERVAL '10 days',
  NOW() - INTERVAL '5 days'
),
(
  NULL,
  NULL,
  'harassment',
  'This comment harasses another user.',
  'under_review',
  NULL,
  NULL,
  NOW() - INTERVAL '1 day',
  NOW()
),
(
  3,
  NULL,
  'misinformation',
  'This comment contains factually incorrect information that could mislead users.',
  'pending',
  NULL,
  NULL,
  NOW() - INTERVAL '6 hours',
  NOW() - INTERVAL '6 hours'
);

-- ============================================================================
-- SEED AUDIT LOGS
-- ============================================================================
INSERT INTO audit_logs (user_id, action, entity_type, entity_id, changes, ip_address, created_at) VALUES
(1, 'CREATE_RANT', 'rant', 1, '{"content": "Just spent 3 hours..."}', '192.168.1.100'::inet, NOW() - INTERVAL '2 hours'),
(2, 'CREATE_RANT', 'rant', 2, '{"content": "Coffee machine broke..."}', '192.168.1.101'::inet, NOW() - INTERVAL '4 hours'),
(4, 'CREATE_RANT', 'rant', 5, '{"content": "Why do meetings about meetings..."}', '192.168.1.104'::inet, NOW() - INTERVAL '12 hours'),
(1, 'CREATE_COMMENT', 'comment', 1, '{"content": "Haha been there..."}', '192.168.1.100'::inet, NOW() - INTERVAL '1.5 hours'),
(3, 'UPDATE_PROFILE', 'user', 3, '{"display_name": "Alice Wonder"}', '192.168.1.103'::inet, NOW() - INTERVAL '5 days'),
(1, 'CREATE_REACTION', 'reaction', 1, '{"reaction_type": "helpful", "rant_id": 1}', '192.168.1.100'::inet, NOW() - INTERVAL '1.4 hours'),
(2, 'CREATE_REPORT', 'report', 1, '{"reason": "inappropriate"}', '192.168.1.101'::inet, NOW() - INTERVAL '2 weeks');

-- ============================================================================
-- VERIFY DATA
-- ============================================================================
SELECT 'Users' as entity, COUNT(*) as count FROM users
UNION ALL
SELECT 'Rants', COUNT(*) FROM rants
UNION ALL
SELECT 'Comments', COUNT(*) FROM comments
UNION ALL
SELECT 'Reactions', COUNT(*) FROM reactions
UNION ALL
SELECT 'Reports', COUNT(*) FROM reports
UNION ALL
SELECT 'Follows', COUNT(*) FROM follows
UNION ALL
SELECT 'Audit Logs', COUNT(*) FROM audit_logs
ORDER BY entity;

-- Display sample data
\echo '✓ Seed data loaded successfully!'
\echo ''
\echo 'Sample Users:'
SELECT id, username, display_name, is_active FROM users LIMIT 5;

\echo ''
\echo 'Recent Rants:'
SELECT id, user_id, SUBSTRING(content, 1, 50) as content_preview, is_anonymous, created_at 
FROM rants 
ORDER BY created_at DESC 
LIMIT 5;

\echo ''
\echo 'Rant Reaction Summary:'
SELECT r.id, u.username, r.content, 
  COUNT(CASE WHEN re.reaction_type = 'supportive' THEN 1 END) as supportive,
  COUNT(CASE WHEN re.reaction_type = 'helpful' THEN 1 END) as helpful,
  COUNT(CASE WHEN re.reaction_type = 'funny' THEN 1 END) as funny,
  COUNT(CASE WHEN re.reaction_type = 'inspiring' THEN 1 END) as inspiring
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN reactions re ON r.id = re.rant_id
GROUP BY r.id, u.username, r.content
LIMIT 5;
