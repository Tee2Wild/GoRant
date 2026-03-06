-- GoRant "Rant of the Day" Algorithm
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
*/