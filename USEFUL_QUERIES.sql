-- GoRant Database - Useful Queries for Backend Development
-- These queries are ready-to-use for common backend operations

-- ============================================================================
-- AUTHENTICATION (Users)
-- ============================================================================

-- Get user by username and verifying password
SELECT id, username, email, display_name, password_hash 
FROM users 
WHERE username = $1 AND is_active = true;

-- Create new user
INSERT INTO users (username, email, password_hash, display_name, created_at, updated_at)
VALUES ($1, $2, $3, $4, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
RETURNING id, username, email, display_name, created_at;

-- Update user profile
UPDATE users 
SET display_name = $2, bio = $3, avatar_url = $4, updated_at = CURRENT_TIMESTAMP
WHERE id = $1
RETURNING *;

-- Get user with stats
SELECT 
  u.id, u.username, u.email, u.display_name, u.bio, u.avatar_url, u.is_active,
  COALESCE(us.rants_count, 0) as rants_count,
  COALESCE(us.comments_count, 0) as comments_count,
  COALESCE(us.followers_count, 0) as followers_count,
  COALESCE(us.following_count, 0) as following_count
FROM users u
LEFT JOIN user_stats us ON u.id = us.user_id
WHERE u.id = $1;

-- Get user profile by username
SELECT * FROM user_profiles WHERE username = $1;

-- Update last login
UPDATE users SET last_login_at = CURRENT_TIMESTAMP WHERE id = $1;

-- Check if email exists
SELECT EXISTS(SELECT 1 FROM users WHERE email = $1);

-- Check if username exists
SELECT EXISTS(SELECT 1 FROM users WHERE username = $1);

-- ============================================================================
-- RANTS (Timeline)
-- ============================================================================

-- Get rants feed (with pagination)
SELECT 
  r.id, r.user_id, r.content, r.is_anonymous, r.is_rant_of_day,
  CASE WHEN r.is_anonymous THEN NULL ELSE u.username END as username,
  CASE WHEN r.is_anonymous THEN 'Anonymous' ELSE u.display_name END as display_name,
  CASE WHEN r.is_anonymous THEN NULL ELSE u.avatar_url END as avatar_url,
  COALESCE(rs.comment_count, 0) as comment_count,
  COALESCE(
    rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count,
    0
  ) as reaction_count,
  r.created_at, r.updated_at
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
ORDER BY r.created_at DESC
LIMIT $1 OFFSET $2;

-- Get single rant with details
SELECT 
  r.id, r.user_id, r.content, r.is_anonymous, r.is_rant_of_day,
  u.username, u.display_name, u.avatar_url, u.bio,
  COALESCE(rs.comment_count, 0) as comment_count,
  COALESCE(rs.supportive_count, 0) as supportive_count,
  COALESCE(rs.helpful_count, 0) as helpful_count,
  COALESCE(rs.funny_count, 0) as funny_count,
  COALESCE(rs.inspiring_count, 0) as inspiring_count,
  r.created_at, r.updated_at
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.id = $1;

-- Get user's rants
SELECT 
  r.id, r.content, r.is_anonymous, r.is_rant_of_day,
  COALESCE(rs.comment_count, 0) as comment_count,
  COALESCE(
    rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count,
    0
  ) as reaction_count,
  r.created_at
FROM rants r
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.user_id = $1
ORDER BY r.created_at DESC
LIMIT $2 OFFSET $3;

-- Create rant
INSERT INTO rants (user_id, content, is_anonymous, created_at, updated_at)
VALUES ($1, $2, $3, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
RETURNING id, user_id, content, is_anonymous, created_at;

-- Update rant
UPDATE rants 
SET content = $2, updated_at = CURRENT_TIMESTAMP
WHERE id = $1 AND user_id = $3
RETURNING *;

-- Delete rant
DELETE FROM rants WHERE id = $1 AND user_id = $2;

-- Get rant of day
SELECT 
  r.id, r.user_id, r.content, r.is_anonymous,
  u.username, u.display_name, u.avatar_url,
  COALESCE(rs.comment_count, 0) as comment_count,
  COALESCE(
    rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count,
    0
  ) as reaction_count
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.is_rant_of_day = true 
  AND DATE(r.created_at) = CURRENT_DATE
LIMIT 1;

-- Search rants by content
SELECT 
  r.id, r.content, r.created_at,
  u.username, u.display_name
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
WHERE r.content ILIKE '%' || $1 || '%'
ORDER BY r.created_at DESC
LIMIT $2 OFFSET $3;

-- Count user's rants
SELECT COUNT(*) FROM rants WHERE user_id = $1;

-- ============================================================================
-- COMMENTS
-- ============================================================================

-- Get comments on a rant (with pagination)
SELECT 
  c.id, c.rant_id, c.user_id, c.content, c.is_anonymous,
  CASE WHEN c.is_anonymous THEN NULL ELSE u.username END as username,
  CASE WHEN c.is_anonymous THEN 'Anonymous' ELSE u.display_name END as display_name,
  CASE WHEN c.is_anonymous THEN NULL ELSE u.avatar_url END as avatar_url,
  COALESCE(
    cs.supportive_count + cs.helpful_count + cs.funny_count + cs.inspiring_count,
    0
  ) as reaction_count,
  c.created_at, c.updated_at
FROM comments c
LEFT JOIN users u ON c.user_id = u.id
LEFT JOIN comment_stats cs ON c.id = cs.comment_id
WHERE c.rant_id = $1
ORDER BY c.created_at ASC
LIMIT $2 OFFSET $3;

-- Get single comment with stats
SELECT 
  c.id, c.rant_id, c.user_id, c.content, c.is_anonymous,
  u.username, u.display_name, u.avatar_url,
  COALESCE(cs.supportive_count, 0) as supportive_count,
  COALESCE(cs.helpful_count, 0) as helpful_count,
  COALESCE(cs.funny_count, 0) as funny_count,
  COALESCE(cs.inspiring_count, 0) as inspiring_count,
  c.created_at, c.updated_at
FROM comments c
LEFT JOIN users u ON c.user_id = u.id
LEFT JOIN comment_stats cs ON c.id = cs.comment_id
WHERE c.id = $1;

-- Post comment
INSERT INTO comments (rant_id, user_id, content, is_anonymous, created_at, updated_at)
VALUES ($1, $2, $3, $4, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
RETURNING id, rant_id, user_id, content, is_anonymous, created_at;

-- Update comment
UPDATE comments 
SET content = $2, updated_at = CURRENT_TIMESTAMP
WHERE id = $1 AND user_id = $3
RETURNING *;

-- Delete comment
DELETE FROM comments WHERE id = $1 AND user_id = $2;

-- Count comments on rant
SELECT COUNT(*) FROM comments WHERE rant_id = $1;

-- Get user's recent comments
SELECT 
  c.id, c.rant_id, c.content, c.created_at,
  r.content as rant_content
FROM comments c
JOIN rants r ON c.rant_id = r.id
WHERE c.user_id = $1
ORDER BY c.created_at DESC
LIMIT $2;

-- ============================================================================
-- REACTIONS
-- ============================================================================

-- Get reaction summary for a rant
SELECT 
  reaction_type,
  COUNT(*) as count
FROM reactions
WHERE rant_id = $1
GROUP BY reaction_type
ORDER BY count DESC;

-- Get all reactions on a rant
SELECT 
  reaction_type, 
  COUNT(*) as count,
  ARRAY_AGG(user_id) as user_ids
FROM reactions
WHERE rant_id = $1 AND comment_id IS NULL
GROUP BY reaction_type;

-- Check if user already reacted
SELECT reaction_type 
FROM reactions 
WHERE user_id = $1 AND rant_id = $2 AND comment_id IS NULL;

-- Add reaction to rant
INSERT INTO reactions (user_id, rant_id, reaction_type, created_at)
VALUES ($1, $2, $3, CURRENT_TIMESTAMP)
ON CONFLICT (user_id, rant_id, reaction_type) DO UPDATE
SET created_at = CURRENT_TIMESTAMP
RETURNING id, reaction_type;

-- Remove reaction
DELETE FROM reactions 
WHERE user_id = $1 AND rant_id = $2 AND reaction_type = $3;

-- Get all reactions by user
SELECT 
  reaction_type,
  COUNT(*) as count
FROM reactions
WHERE user_id = $1
GROUP BY reaction_type;

-- Get reactions on comments
SELECT 
  reaction_type, 
  COUNT(*) as count
FROM reactions
WHERE comment_id = $1
GROUP BY reaction_type;

-- Add comment reaction
INSERT INTO reactions (user_id, comment_id, reaction_type, created_at)
VALUES ($1, $2, $3, CURRENT_TIMESTAMP)
ON CONFLICT (user_id, comment_id, reaction_type) DO UPDATE
SET created_at = CURRENT_TIMESTAMP;

-- ============================================================================
-- STATISTICS/AGGREGATIONS
-- ============================================================================

-- Get trending rants (most reactions in last 24 hours)
SELECT 
  r.id, r.content, u.display_name,
  COALESCE(rs.supportive_count, 0) +
  COALESCE(rs.helpful_count, 0) +
  COALESCE(rs.funny_count, 0) +
  COALESCE(rs.inspiring_count, 0) as total_reactions,
  COALESCE(rs.comment_count, 0) as comment_count,
  r.created_at
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.created_at > CURRENT_TIMESTAMP - INTERVAL '24 hours'
ORDER BY 
  COALESCE(rs.supportive_count, 0) +
  COALESCE(rs.helpful_count, 0) +
  COALESCE(rs.funny_count, 0) +
  COALESCE(rs.inspiring_count, 0) DESC
LIMIT $1;

-- Get most active users (last 7 days)
SELECT 
  u.id, u.username, u.display_name,
  COUNT(DISTINCT r.id) as rants_count,
  COUNT(DISTINCT c.id) as comments_count,
  COUNT(DISTINCT re.id) as reactions_count
FROM users u
LEFT JOIN rants r ON u.id = r.user_id AND r.created_at > CURRENT_TIMESTAMP - INTERVAL '7 days'
LEFT JOIN comments c ON u.id = c.user_id AND c.created_at > CURRENT_TIMESTAMP - INTERVAL '7 days'
LEFT JOIN reactions re ON u.id = re.user_id AND re.created_at > CURRENT_TIMESTAMP - INTERVAL '7 days'
GROUP BY u.id, u.username, u.display_name
HAVING COUNT(r.id) + COUNT(c.id) + COUNT(re.id) > 0
ORDER BY COUNT(r.id) + COUNT(c.id) + COUNT(re.id) DESC
LIMIT $1;

-- Get user ranking by rants posted
SELECT 
  u.id, u.username, u.display_name,
  COUNT(r.id) as rants_count,
  ROW_NUMBER() OVER (ORDER BY COUNT(r.id) DESC) as rank
FROM users u
LEFT JOIN rants r ON u.id = r.user_id
WHERE u.is_active = true
GROUP BY u.id, u.username, u.display_name
HAVING COUNT(r.id) > 0
ORDER BY rank
LIMIT $1;

-- Get statistics for user
SELECT 
  COUNT(DISTINCT r.id) as rants_count,
  COUNT(DISTINCT c.id) as comments_count,
  COUNT(DISTINCT f1.follower_id) as followers_count,
  COUNT(DISTINCT f2.following_id) as following_count
FROM users u
LEFT JOIN rants r ON u.id = r.user_id
LEFT JOIN comments c ON u.id = c.user_id
LEFT JOIN follows f1 ON u.id = f1.following_id
LEFT JOIN follows f2 ON u.id = f2.follower_id
WHERE u.id = $1;

-- Platform statistics
SELECT 
  (SELECT COUNT(*) FROM users WHERE is_active = true) as active_users,
  (SELECT COUNT(*) FROM rants) as total_rants,
  (SELECT COUNT(*) FROM comments) as total_comments,
  (SELECT COUNT(*) FROM reactions) as total_reactions,
  (SELECT COUNT(*) FROM users WHERE created_at > CURRENT_TIMESTAMP - INTERVAL '7 days') as new_users_7d;

-- ============================================================================
-- REPORTING/MODERATION
-- ============================================================================

-- Get pending reports
SELECT 
  rep.id, rep.reason, rep.description, rep.status,
  CASE 
    WHEN rep.rant_id IS NOT NULL THEN 'rant'
    WHEN rep.comment_id IS NOT NULL THEN 'comment'
  END as entity_type,
  COALESCE(rep.rant_id, rep.comment_id) as entity_id,
  u.username as reporter_username,
  rep.created_at
FROM reports rep
LEFT JOIN users u ON rep.reporter_id = u.id
WHERE rep.status = 'pending'
ORDER BY rep.created_at ASC;

-- Get reports for review with details
SELECT 
  rep.id, rep.reason, rep.description, rep.status,
  CASE WHEN rep.rant_id IS NOT NULL 
    THEN r.content 
    ELSE c.content 
  END as entity_content,
  CASE WHEN rep.rant_id IS NOT NULL THEN u.username ELSE u2.username END as author,
  rep.created_at
FROM reports rep
LEFT JOIN rants r ON rep.rant_id = r.id
LEFT JOIN comments c ON rep.comment_id = c.id
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN users u2 ON c.user_id = u2.id
WHERE rep.status IN ('pending', 'under_review')
ORDER BY rep.created_at ASC;

-- Update report status
UPDATE reports
SET status = $2, reviewed_by = $3, review_notes = $4, updated_at = CURRENT_TIMESTAMP
WHERE id = $1
RETURNING *;

-- Get report history for content
SELECT 
  id, reporter_id, reason, status, created_at, updated_at
FROM reports
WHERE rant_id = $1 OR comment_id = $1
ORDER BY created_at DESC;

-- ============================================================================
-- FOLLOWS (Future Feature)
-- ============================================================================

-- Get user's followers
SELECT 
  u.id, u.username, u.display_name, u.avatar_url,
  f.created_at as followed_at
FROM users u
JOIN follows f ON u.id = f.follower_id
WHERE f.following_id = $1
ORDER BY f.created_at DESC;

-- Get users the user is following
SELECT 
  u.id, u.username, u.display_name, u.avatar_url
FROM users u
JOIN follows f ON u.id = f.following_id
WHERE f.follower_id = $1
ORDER BY f.created_at DESC;

-- Check if following
SELECT EXISTS(
  SELECT 1 FROM follows 
  WHERE follower_id = $1 AND following_id = $2
);

-- Add follow
INSERT INTO follows (follower_id, following_id, created_at)
VALUES ($1, $2, CURRENT_TIMESTAMP);

-- Remove follow
DELETE FROM follows 
WHERE follower_id = $1 AND following_id = $2;

-- ============================================================================
-- MAINTENANCE QUERIES
-- ============================================================================

-- Update rant statistics (run periodically or via trigger)
UPDATE rant_stats rs
SET 
  comment_count = (SELECT COUNT(*) FROM comments WHERE rant_id = rs.rant_id),
  supportive_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'supportive'),
  helpful_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'helpful'),
  funny_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'funny'),
  inspiring_count = (SELECT COUNT(*) FROM reactions WHERE rant_id = rs.rant_id AND reaction_type = 'inspiring'),
  updated_at = CURRENT_TIMESTAMP
WHERE rant_id = $1;

-- Update user statistics
UPDATE user_stats us
SET 
  rants_count = (SELECT COUNT(*) FROM rants WHERE user_id = us.user_id),
  comments_count = (SELECT COUNT(*) FROM comments WHERE user_id = us.user_id AND is_anonymous = false),
  followers_count = (SELECT COUNT(*) FROM follows WHERE following_id = us.user_id),
  following_count = (SELECT COUNT(*) FROM follows WHERE follower_id = us.user_id),
  updated_at = CURRENT_TIMESTAMP
WHERE user_id = $1;

-- Bulk update all statistics
UPDATE rant_stats SET (comment_count, supportive_count, helpful_count, funny_count, inspiring_count, updated_at) = (
  (SELECT COUNT(*) FROM comments WHERE rant_id = rant_stats.rant_id),
  (SELECT COUNT(*) FROM reactions WHERE rant_id = rant_stats.rant_id AND reaction_type = 'supportive'),
  (SELECT COUNT(*) FROM reactions WHERE rant_id = rant_stats.rant_id AND reaction_type = 'helpful'),
  (SELECT COUNT(*) FROM reactions WHERE rant_id = rant_stats.rant_id AND reaction_type = 'funny'),
  (SELECT COUNT(*) FROM reactions WHERE rant_id = rant_stats.rant_id AND reaction_type = 'inspiring'),
  CURRENT_TIMESTAMP
);

-- Clean up soft deletes (if implementing soft deletes)
DELETE FROM rants WHERE updated_at < CURRENT_TIMESTAMP - INTERVAL '1 year' AND content IS NULL;

-- ============================================================================
-- ADVANCED QUERIES
-- ============================================================================

-- Get rants with full context (include user, stats, and current user's reactions)
WITH user_reactions AS (
  SELECT rant_id, reaction_type 
  FROM reactions 
  WHERE user_id = $2 AND comment_id IS NULL
)
SELECT 
  r.id, r.user_id, r.content, r.is_anonymous, r.is_rant_of_day,
  u.username, u.display_name, u.avatar_url,
  COALESCE(rs.comment_count, 0) as comment_count,
  COALESCE(rs.supportive_count, 0) as supportive_count,
  COALESCE(rs.helpful_count, 0) as helpful_count,
  COALESCE(rs.funny_count, 0) as funny_count,
  COALESCE(rs.inspiring_count, 0) as inspiring_count,
  ur.reaction_type as current_user_reaction,
  r.created_at, r.updated_at
FROM rants r
LEFT JOIN users u ON r.user_id = u.id
LEFT JOIN rant_stats rs ON r.id = rs.rant_id
LEFT JOIN user_reactions ur ON r.id = ur.rant_id
WHERE r.id = $1
ORDER BY r.created_at DESC;

-- Get personalized feed (rants from followed users + trending)
WITH followed_users AS (
  SELECT following_id FROM follows WHERE follower_id = $1
)
SELECT 
  r.id, r.content, u.display_name, 'followed' as feed_type, r.created_at
FROM rants r
JOIN users u ON r.user_id = u.id
WHERE r.user_id IN (SELECT * FROM followed_users)
UNION ALL
SELECT 
  r.id, r.content, u.display_name, 'trending' as feed_type, r.created_at
FROM rants r
JOIN users u ON r.user_id = u.id
JOIN rant_stats rs ON r.id = rs.rant_id
WHERE r.created_at > CURRENT_TIMESTAMP - INTERVAL '24 hours'
  AND (rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count) > $2
ORDER BY created_at DESC
LIMIT $3;

-- Export user data (GDPR compliance)
SELECT 
  'users' as entity_type,
  row_to_json(u) as data
FROM users u
WHERE u.id = $1
UNION ALL
SELECT 'rants', row_to_json(r) FROM rants r WHERE r.user_id = $1 AND r.created_at > CURRENT_TIMESTAMP - INTERVAL '1 year'
UNION ALL
SELECT 'comments', row_to_json(c) FROM comments c WHERE c.user_id = $1
UNION ALL
SELECT 'reactions', row_to_json(re) FROM reactions re WHERE re.user_id = $1;

-- ============================================================================
-- NOTES
-- ============================================================================
-- - Replace $1, $2, etc. with actual values or use parameterized queries
-- - All queries support pagination with LIMIT and OFFSET
-- - Use transactions for multi-step operations
-- - Consider adding partial indexes for common filters
-- - Monitor query performance with EXPLAIN ANALYZE
