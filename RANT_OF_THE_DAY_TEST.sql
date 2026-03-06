-- Test Script for Rant of the Day Algorithm
-- This script demonstrates the algorithm with sample data

-- First, let's create some test data
INSERT INTO users (username, email, password_hash, display_name, created_at, updated_at)
VALUES
  ('testuser1', 'test1@example.com', 'hash1', 'Test User 1', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP),
  ('testuser2', 'test2@example.com', 'hash2', 'Test User 2', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP),
  ('testuser3', 'test3@example.com', 'hash3', 'Test User 3', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP)
ON CONFLICT (username) DO NOTHING;

-- Create test rants with different ages and engagement levels
INSERT INTO rants (user_id, content, is_anonymous, created_at, updated_at)
VALUES
  -- Recent rant with high engagement (should score high)
  (1, 'This is a highly engaging rant that should get lots of reactions and comments!', false, CURRENT_TIMESTAMP - INTERVAL '2 hours', CURRENT_TIMESTAMP),

  -- Recent rant with moderate engagement
  (2, 'Another recent rant with some engagement', false, CURRENT_TIMESTAMP - INTERVAL '4 hours', CURRENT_TIMESTAMP),

  -- Older rant (should score lower due to recency)
  (3, 'This is an older rant from yesterday', false, CURRENT_TIMESTAMP - INTERVAL '20 hours', CURRENT_TIMESTAMP),

  -- Anonymous rant
  (NULL, 'Anonymous rant with decent engagement', true, CURRENT_TIMESTAMP - INTERVAL '6 hours', CURRENT_TIMESTAMP),

  -- Low engagement rant (should score low)
  (1, 'This rant has very little engagement', false, CURRENT_TIMESTAMP - INTERVAL '1 hour', CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

-- Add reactions to simulate engagement
INSERT INTO reactions (user_id, rant_id, reaction_type, created_at)
SELECT
  (random() * 2 + 1)::int as user_id,
  r.id as rant_id,
  (ARRAY['supportive', 'helpful', 'funny', 'inspiring'])[(random() * 3 + 1)::int] as reaction_type,
  CURRENT_TIMESTAMP - (random() * INTERVAL '24 hours') as created_at
FROM rants r
CROSS JOIN generate_series(1, (random() * 15 + 5)::int) -- 5-20 reactions per rant
ON CONFLICT DO NOTHING;

-- Add comments to rants
INSERT INTO comments (rant_id, user_id, content, is_anonymous, created_at, updated_at)
SELECT
  r.id as rant_id,
  CASE WHEN random() > 0.3 THEN (random() * 2 + 1)::int ELSE NULL END as user_id,
  'This is a test comment on the rant with some thoughts and feelings about the situation.' as content,
  CASE WHEN random() > 0.7 THEN true ELSE false END as is_anonymous,
  CURRENT_TIMESTAMP - (random() * INTERVAL '24 hours') as created_at,
  CURRENT_TIMESTAMP as updated_at
FROM rants r
CROSS JOIN generate_series(1, (random() * 8 + 2)::int) -- 2-10 comments per rant
ON CONFLICT DO NOTHING;

-- Add reactions to comments
INSERT INTO reactions (user_id, comment_id, reaction_type, created_at)
SELECT
  (random() * 2 + 1)::int as user_id,
  c.id as comment_id,
  (ARRAY['supportive', 'helpful', 'funny', 'inspiring'])[(random() * 3 + 1)::int] as reaction_type,
  CURRENT_TIMESTAMP - (random() * INTERVAL '24 hours') as created_at
FROM comments c
WHERE random() > 0.6 -- 40% of comments get reactions
ON CONFLICT DO NOTHING;

-- Update statistics (normally done by triggers)
UPDATE rant_stats rs
SET
  comment_count = (SELECT COUNT(*) FROM comments WHERE rant_id = rs.rant_id),
  supportive_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'supportive'),
  helpful_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'helpful'),
  funny_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'funny'),
  inspiring_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'inspiring'),
  updated_at = CURRENT_TIMESTAMP;

UPDATE comment_stats cs
SET
  supportive_count = (SELECT COUNT(*) FROM reactions WHERE comment_id = cs.comment_id AND reaction_type = 'supportive'),
  helpful_count = (SELECT COUNT(*) FROM reactions WHERE comment_id = cs.comment_id AND reaction_type = 'helpful'),
  funny_count = (SELECT COUNT(*) FROM reactions WHERE comment_id = cs.comment_id AND reaction_type = 'funny'),
  inspiring_count = (SELECT COUNT(*) FROM reactions WHERE comment_id = cs.comment_id AND reaction_type = 'inspiring'),
  updated_at = CURRENT_TIMESTAMP;

-- ============================================================================
-- TEST THE ALGORITHM
-- ============================================================================

-- 1. Show all rants with their current stats
SELECT
  r.id,
  LEFT(r.content, 50) || '...' as content_preview,
  r.created_at,
  EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.created_at)) / 3600 as hours_old,
  COALESCE(rs.comment_count, 0) as comments,
  COALESCE(rs.supportive_count, 0) as supportive,
  COALESCE(rs.helpful_count, 0) as helpful,
  COALESCE(rs.funny_count, 0) as funny,
  COALESCE(rs.inspiring_count, 0) as inspiring,
  COALESCE(rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count, 0) as total_reactions
FROM rants r
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.created_at >= CURRENT_TIMESTAMP - INTERVAL '24 hours'
ORDER BY r.created_at DESC;

-- 2. Calculate scores for all recent rants
SELECT
  r.id,
  LEFT(r.content, 50) || '...' as content_preview,
  calculate_rant_score(r.id) as score,
  COALESCE(rs.comment_count, 0) as comments,
  COALESCE(rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count, 0) as total_reactions,
  EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.created_at)) / 3600 as hours_old
FROM rants r
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.created_at >= CURRENT_TIMESTAMP - INTERVAL '24 hours'
ORDER BY calculate_rant_score(r.id) DESC;

-- 3. Get the rant of the day (top scorer)
SELECT * FROM get_rant_of_the_day();

-- 4. Update the rant of the day
SELECT update_rant_of_the_day() as selected_rant_id;

-- 5. Get the current rant of the day
SELECT * FROM get_current_rant_of_the_day();

-- 6. Get top 5 rants for analysis
SELECT * FROM get_top_rants_last_24h(5);

-- 7. Show detailed analysis of the top rant
WITH top_rant AS (
  SELECT rant_id FROM get_rant_of_the_day() LIMIT 1
)
SELECT
  r.id,
  LEFT(r.content, 100) || '...' as content,
  calculate_rant_score(r.id) as total_score,
  COALESCE(rs.supportive_count, 0) as supportive_reactions,
  COALESCE(rs.helpful_count, 0) as helpful_reactions,
  COALESCE(rs.funny_count, 0) as funny_reactions,
  COALESCE(rs.inspiring_count, 0) as inspiring_reactions,
  COALESCE(rs.comment_count, 0) as comment_count,
  EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.created_at)) / 3600 as hours_old,
  CASE
    WHEN EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.created_at)) / 3600 <= 12 THEN 1.0
    ELSE GREATEST(0.5, 1.0 - (EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.created_at)) / 3600 / 48.0))
  END as recency_multiplier
FROM rants r
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.id = (SELECT rant_id FROM top_rant);

-- ============================================================================
-- CLEANUP (run after testing)
-- ============================================================================

-- Remove test data
-- DELETE FROM reactions WHERE created_at >= CURRENT_TIMESTAMP - INTERVAL '1 day';
-- DELETE FROM comments WHERE created_at >= CURRENT_TIMESTAMP - INTERVAL '1 day';
-- DELETE FROM rants WHERE created_at >= CURRENT_TIMESTAMP - INTERVAL '1 day';
-- DELETE FROM users WHERE username LIKE 'testuser%';

-- Reset rant of the day
-- UPDATE rants SET is_rant_of_day = false WHERE is_rant_of_day = true;