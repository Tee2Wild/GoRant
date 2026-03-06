-- GoRant Seed Data for Development/Testing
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
