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
*/