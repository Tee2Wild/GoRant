"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.CommentService = exports.RantService = void 0;
const database_1 = require("../config/database");
/**
 * Service class for managing rants with anonymous posting support
 */
class RantService {
    /**
     * Create a new rant with anonymous support
     */
    static async createRant(data) {
        const { content, isAnonymous, userId } = data;
        const query = `
      SELECT create_rant($1, $2, $3) as rant_id
    `;
        try {
            const result = await database_1.pool.query(query, [userId || null, content, isAnonymous]);
            const rantId = result.rows[0].rant_id;
            // Fetch the created rant with details
            const rant = await this.getRantById(rantId);
            if (!rant) {
                throw new Error('Failed to create rant');
            }
            return rant;
        }
        catch (error) {
            console.error('Error creating rant:', error);
            throw error;
        }
    }
    /**
     * Get rant by ID with anonymous display logic
     */
    static async getRantById(id) {
        const query = `
      SELECT * FROM rants_with_details WHERE id = $1
    `;
        try {
            const result = await database_1.pool.query(query, [id]);
            if (result.rows.length === 0) {
                return null;
            }
            const row = result.rows[0];
            return {
                id: parseInt(row.id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                user: row.user_id ? {
                    id: parseInt(row.user_id),
                    username: row.username,
                    display_name: row.display_name,
                    email: '', // Not needed for display
                    bio: '',
                    avatar_url: row.avatar_url,
                    is_active: true, // Assume active for display
                    created_at: new Date(),
                    updated_at: new Date()
                } : undefined,
                content: row.content,
                is_anonymous: row.is_anonymous,
                is_rant_of_day: row.is_rant_of_day || false,
                created_at: new Date(row.created_at),
                updated_at: new Date(row.updated_at),
                comment_count: parseInt(row.comment_count),
                reaction_count: parseInt(row.reaction_count),
                reactions: {
                    supportive: parseInt(row.supportive_count),
                    helpful: parseInt(row.helpful_count),
                    funny: parseInt(row.funny_count),
                    inspiring: parseInt(row.inspiring_count)
                }
            };
        }
        catch (error) {
            console.error('Error getting rant by ID:', error);
            return null;
        }
    }
    /**
     * Get rants feed with pagination
     */
    static async getRants(page = 1, limit = 20) {
        const offset = (page - 1) * limit;
        const query = `
      SELECT * FROM rants_with_details
      ORDER BY created_at DESC
      LIMIT $1 OFFSET $2
    `;
        const countQuery = `SELECT COUNT(*) as total FROM rants`;
        try {
            const [rantsResult, countResult] = await Promise.all([
                database_1.pool.query(query, [limit, offset]),
                database_1.pool.query(countQuery)
            ]);
            const total = parseInt(countResult.rows[0].total);
            const items = rantsResult.rows.map(row => ({
                id: parseInt(row.id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                user: row.user_id ? {
                    id: parseInt(row.user_id),
                    username: row.username,
                    display_name: row.display_name,
                    email: '',
                    bio: '',
                    avatar_url: row.avatar_url,
                    is_active: true,
                    created_at: new Date(),
                    updated_at: new Date()
                } : undefined,
                content: row.content,
                is_anonymous: row.is_anonymous,
                is_rant_of_day: row.is_rant_of_day || false,
                created_at: new Date(row.created_at),
                updated_at: new Date(row.updated_at),
                comment_count: parseInt(row.comment_count),
                reaction_count: parseInt(row.reaction_count),
                reactions: {
                    supportive: parseInt(row.supportive_count),
                    helpful: parseInt(row.helpful_count),
                    funny: parseInt(row.funny_count),
                    inspiring: parseInt(row.inspiring_count)
                }
            }));
            return {
                items,
                pagination: {
                    page,
                    limit,
                    total,
                    pages: Math.ceil(total / limit)
                }
            };
        }
        catch (error) {
            console.error('Error getting rants:', error);
            throw error;
        }
    }
    /**
     * Update rant content
     */
    static async updateRant(id, content, userId) {
        const query = `
      UPDATE rants
      SET content = $2, updated_at = CURRENT_TIMESTAMP
      WHERE id = $1 AND (user_id = $3 OR (user_id IS NULL AND is_anonymous = true))
      RETURNING *
    `;
        try {
            const result = await database_1.pool.query(query, [id, content, userId]);
            if (result.rows.length === 0) {
                return null;
            }
            return await this.getRantById(id);
        }
        catch (error) {
            console.error('Error updating rant:', error);
            throw error;
        }
    }
    /**
     * Delete rant
     */
    static async deleteRant(id, userId) {
        const query = `
      DELETE FROM rants
      WHERE id = $1 AND (user_id = $2 OR (user_id IS NULL AND is_anonymous = true))
    `;
        try {
            const result = await database_1.pool.query(query, [id, userId]);
            return (result.rowCount ?? 0) > 0;
        }
        catch (error) {
            console.error('Error deleting rant:', error);
            throw error;
        }
    }
    /**
     * Search rants by content
     */
    static async searchRants(query, page = 1, limit = 20) {
        const offset = (page - 1) * limit;
        const searchTerm = `%${query}%`;
        const searchQuery = `
      SELECT * FROM rants_with_details
      WHERE content ILIKE $1
      ORDER BY created_at DESC
      LIMIT $2 OFFSET $3
    `;
        const countQuery = `
      SELECT COUNT(*) as total FROM rants
      WHERE content ILIKE $1
    `;
        try {
            const [rantsResult, countResult] = await Promise.all([
                database_1.pool.query(searchQuery, [searchTerm, limit, offset]),
                database_1.pool.query(countQuery, [searchTerm])
            ]);
            const total = parseInt(countResult.rows[0].total);
            const items = rantsResult.rows.map(row => ({
                id: parseInt(row.id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                user: row.user_id ? {
                    id: parseInt(row.user_id),
                    username: row.username,
                    display_name: row.display_name,
                    email: '',
                    bio: '',
                    avatar_url: row.avatar_url,
                    is_active: true,
                    created_at: new Date(),
                    updated_at: new Date()
                } : undefined,
                content: row.content,
                is_anonymous: row.is_anonymous,
                is_rant_of_day: row.is_rant_of_day || false,
                created_at: new Date(row.created_at),
                updated_at: new Date(row.updated_at),
                comment_count: parseInt(row.comment_count),
                reaction_count: parseInt(row.reaction_count),
                reactions: {
                    supportive: parseInt(row.supportive_count),
                    helpful: parseInt(row.helpful_count),
                    funny: parseInt(row.funny_count),
                    inspiring: parseInt(row.inspiring_count)
                }
            }));
            return {
                items,
                pagination: {
                    page,
                    limit,
                    total,
                    pages: Math.ceil(total / limit)
                }
            };
        }
        catch (error) {
            console.error('Error searching rants:', error);
            throw error;
        }
    }
}
exports.RantService = RantService;
/**
 * Service class for managing comments with anonymous posting support
 */
class CommentService {
    /**
     * Create a new comment with anonymous support
     */
    static async createComment(data) {
        const { rantId, content, isAnonymous, userId } = data;
        const query = `
      SELECT create_comment($1, $2, $3, $4) as comment_id
    `;
        try {
            const result = await database_1.pool.query(query, [rantId, userId || null, content, isAnonymous]);
            const commentId = result.rows[0].comment_id;
            // Fetch the created comment with details
            return await this.getCommentById(commentId);
        }
        catch (error) {
            console.error('Error creating comment:', error);
            throw error;
        }
    }
    /**
     * Get comment by ID with anonymous display logic
     */
    static async getCommentById(id) {
        const query = `
      SELECT * FROM comments_with_details WHERE id = $1
    `;
        try {
            const result = await database_1.pool.query(query, [id]);
            if (result.rows.length === 0) {
                return null;
            }
            const row = result.rows[0];
            return {
                id: parseInt(row.id),
                rant_id: parseInt(row.rant_id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                user: row.user_id ? {
                    id: parseInt(row.user_id),
                    username: row.username,
                    display_name: row.display_name,
                    email: '',
                    bio: '',
                    avatar_url: row.avatar_url,
                    created_at: new Date(),
                    updated_at: new Date()
                } : undefined,
                content: row.content,
                is_anonymous: row.is_anonymous,
                created_at: new Date(row.created_at),
                updated_at: new Date(row.updated_at),
                reaction_count: parseInt(row.reaction_count),
                reactions: {
                    supportive: parseInt(row.supportive_count),
                    helpful: parseInt(row.helpful_count),
                    funny: parseInt(row.funny_count),
                    inspiring: parseInt(row.inspiring_count)
                }
            };
        }
        catch (error) {
            console.error('Error getting comment by ID:', error);
            return null;
        }
    }
    /**
     * Get comments for a rant
     */
    static async getCommentsForRant(rantId, page = 1, limit = 20) {
        const offset = (page - 1) * limit;
        const query = `
      SELECT * FROM comments_with_details
      WHERE rant_id = $1
      ORDER BY created_at ASC
      LIMIT $2 OFFSET $3
    `;
        const countQuery = `SELECT COUNT(*) as total FROM comments WHERE rant_id = $1`;
        try {
            const [commentsResult, countResult] = await Promise.all([
                database_1.pool.query(query, [rantId, limit, offset]),
                database_1.pool.query(countQuery, [rantId])
            ]);
            const total = parseInt(countResult.rows[0].total);
            const items = commentsResult.rows.map(row => ({
                id: parseInt(row.id),
                rant_id: parseInt(row.rant_id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                user: row.user_id ? {
                    id: parseInt(row.user_id),
                    username: row.username,
                    display_name: row.display_name,
                    email: '',
                    bio: '',
                    avatar_url: row.avatar_url,
                    created_at: new Date(),
                    updated_at: new Date()
                } : undefined,
                content: row.content,
                is_anonymous: row.is_anonymous,
                created_at: new Date(row.created_at),
                updated_at: new Date(row.updated_at),
                reaction_count: parseInt(row.reaction_count),
                reactions: {
                    supportive: parseInt(row.supportive_count),
                    helpful: parseInt(row.helpful_count),
                    funny: parseInt(row.funny_count),
                    inspiring: parseInt(row.inspiring_count)
                }
            }));
            return {
                items,
                pagination: {
                    page,
                    limit,
                    total,
                    pages: Math.ceil(total / limit)
                }
            };
        }
        catch (error) {
            console.error('Error getting comments for rant:', error);
            throw error;
        }
    }
    /**
     * Update comment content
     */
    static async updateComment(id, content, userId) {
        const query = `
      UPDATE comments
      SET content = $2, updated_at = CURRENT_TIMESTAMP
      WHERE id = $1 AND (user_id = $3 OR (user_id IS NULL AND is_anonymous = true))
      RETURNING *
    `;
        try {
            const result = await database_1.pool.query(query, [id, content, userId]);
            if (result.rows.length === 0) {
                return null;
            }
            return await this.getCommentById(id);
        }
        catch (error) {
            console.error('Error updating comment:', error);
            throw error;
        }
    }
    /**
     * Delete comment
     */
    static async deleteComment(id, userId) {
        const query = `
      DELETE FROM comments
      WHERE id = $1 AND (user_id = $2 OR (user_id IS NULL AND is_anonymous = true))
    `;
        try {
            const result = await database_1.pool.query(query, [id, userId]);
            return (result.rowCount ?? 0) > 0;
        }
        catch (error) {
            console.error('Error deleting comment:', error);
            throw error;
        }
    }
}
exports.CommentService = CommentService;
//# sourceMappingURL=rantService.js.map