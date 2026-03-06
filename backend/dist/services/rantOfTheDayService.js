"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.RantOfTheDayService = void 0;
const database_1 = require("../config/database");
/**
 * Service class for managing "Rant of the Day" selection algorithm
 */
class RantOfTheDayService {
    /**
     * Calculate the score for a specific rant using the comprehensive algorithm
     */
    static async calculateRantScore(rantId) {
        const query = `
      SELECT calculate_rant_score($1) as score
    `;
        try {
            const result = await database_1.pool.query(query, [rantId]);
            return parseFloat(result.rows[0].score) || 0;
        }
        catch (error) {
            console.error('Error calculating rant score:', error);
            return 0;
        }
    }
    /**
     * Get the current rant of the day
     */
    static async getCurrentRantOfTheDay() {
        const query = `
      SELECT * FROM get_current_rant_of_the_day()
    `;
        try {
            const result = await database_1.pool.query(query);
            if (result.rows.length === 0) {
                return null;
            }
            const row = result.rows[0];
            return {
                rant_id: parseInt(row.rant_id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                username: row.username,
                display_name: row.display_name,
                content: row.content,
                is_anonymous: row.is_anonymous,
                score: parseFloat(row.score),
                total_reactions: parseInt(row.total_reactions),
                comment_count: parseInt(row.comment_count),
                created_at: new Date(row.created_at)
            };
        }
        catch (error) {
            console.error('Error getting current rant of the day:', error);
            return null;
        }
    }
    /**
     * Get the top rant from the last 24 hours (potential rant of the day)
     */
    static async getRantOfTheDay() {
        const query = `
      SELECT * FROM get_rant_of_the_day()
    `;
        try {
            const result = await database_1.pool.query(query);
            if (result.rows.length === 0) {
                return null;
            }
            const row = result.rows[0];
            return {
                rant_id: parseInt(row.rant_id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                username: row.username,
                display_name: row.display_name,
                content: row.content,
                is_anonymous: row.is_anonymous,
                score: parseFloat(row.score),
                total_reactions: parseInt(row.total_reactions),
                comment_count: parseInt(row.comment_count),
                created_at: new Date(row.created_at)
            };
        }
        catch (error) {
            console.error('Error getting rant of the day:', error);
            return null;
        }
    }
    /**
     * Update the rant of the day (mark new one, unmark old one)
     */
    static async updateRantOfTheDay() {
        const query = `
      SELECT update_rant_of_the_day() as rant_id
    `;
        try {
            const result = await database_1.pool.query(query);
            const rantId = result.rows[0].rant_id;
            if (rantId) {
                console.log(`Rant of the Day updated: ${rantId}`);
                return parseInt(rantId);
            }
            return null;
        }
        catch (error) {
            console.error('Error updating rant of the day:', error);
            throw error;
        }
    }
    /**
     * Get top rants from the last 24 hours for analysis/debugging
     */
    static async getTopRantsLast24Hours(limit = 10) {
        const query = `
      SELECT * FROM get_top_rants_last_24h($1)
    `;
        try {
            const result = await database_1.pool.query(query, [limit]);
            return result.rows.map(row => ({
                rant_id: parseInt(row.rant_id),
                content: row.content,
                score: parseFloat(row.score),
                total_reactions: parseInt(row.total_reactions),
                comment_count: parseInt(row.comment_count),
                created_at: new Date(row.created_at),
                rank: parseInt(row.rank)
            }));
        }
        catch (error) {
            console.error('Error getting top rants:', error);
            return [];
        }
    }
    /**
     * Run the daily rant selection process
     * This should be called by a cron job or scheduled task
     */
    static async runDailyRantSelection() {
        try {
            const query = `SELECT run_daily_rant_selection()`;
            await database_1.pool.query(query);
            console.log('Daily rant selection completed successfully');
        }
        catch (error) {
            console.error('Error running daily rant selection:', error);
            throw error;
        }
    }
    /**
     * Get detailed scoring breakdown for analysis
     */
    static async getRantScoringAnalysis(rantId) {
        const query = `
      SELECT
        r.id,
        LEFT(r.content, 200) || CASE WHEN LENGTH(r.content) > 200 THEN '...' ELSE '' END as content_preview,
        r.created_at,
        r.is_anonymous,
        calculate_rant_score(r.id) as total_score,
        COALESCE(rs.supportive_count, 0) as supportive_reactions,
        COALESCE(rs.helpful_count, 0) as helpful_reactions,
        COALESCE(rs.funny_count, 0) as funny_reactions,
        COALESCE(rs.inspiring_count, 0) as inspiring_reactions,
        COALESCE(rs.comment_count, 0) as comment_count,
        EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - r.created_at)) / 3600 as hours_old
      FROM rants r
      LEFT JOIN rant_stats rs ON r.id = rs.rant_id
      WHERE r.id = $1
    `;
        try {
            const result = await database_1.pool.query(query, [rantId]);
            if (result.rows.length === 0) {
                return null;
            }
            const row = result.rows[0];
            const totalReactions = row.supportive_reactions + row.helpful_reactions +
                row.funny_reactions + row.inspiring_reactions;
            return {
                rant_id: parseInt(row.id),
                content_preview: row.content_preview,
                created_at: new Date(row.created_at),
                is_anonymous: row.is_anonymous,
                total_score: parseFloat(row.total_score),
                hours_old: parseFloat(row.hours_old),
                breakdown: {
                    reactions: {
                        supportive: parseInt(row.supportive_reactions),
                        helpful: parseInt(row.helpful_reactions),
                        funny: parseInt(row.funny_reactions),
                        inspiring: parseInt(row.inspiring_reactions),
                        total: totalReactions
                    },
                    comments: {
                        count: parseInt(row.comment_count)
                    }
                }
            };
        }
        catch (error) {
            console.error('Error getting rant scoring analysis:', error);
            return null;
        }
    }
    /**
     * Check if a rant is currently the rant of the day
     */
    static async isRantOfTheDay(rantId) {
        const query = `
      SELECT is_rant_of_day
      FROM rants
      WHERE id = $1 AND is_rant_of_day = true AND DATE(created_at) = CURRENT_DATE
    `;
        try {
            const result = await database_1.pool.query(query, [rantId]);
            return result.rows.length > 0;
        }
        catch (error) {
            console.error('Error checking if rant is of the day:', error);
            return false;
        }
    }
    /**
     * Get rant of the day history (past selections)
     */
    static async getRantOfTheDayHistory(limit = 30) {
        const query = `
      SELECT
        r.id as rant_id,
        r.user_id,
        CASE WHEN r.is_anonymous THEN NULL ELSE u.username END as username,
        CASE WHEN r.is_anonymous THEN 'Anonymous' ELSE u.display_name END as display_name,
        r.content,
        r.is_anonymous,
        calculate_rant_score(r.id) as score,
        COALESCE(rs.supportive_count + rs.helpful_count + rs.funny_count + rs.inspiring_count, 0) as total_reactions,
        COALESCE(rs.comment_count, 0) as comment_count,
        r.created_at
      FROM rants r
      LEFT JOIN users u ON r.user_id = u.id
      LEFT JOIN rant_stats rs ON r.id = rs.rant_id
      WHERE r.is_rant_of_day = true
      ORDER BY r.created_at DESC
      LIMIT $1
    `;
        try {
            const result = await database_1.pool.query(query, [limit]);
            return result.rows.map(row => ({
                rant_id: parseInt(row.rant_id),
                user_id: row.user_id ? parseInt(row.user_id) : null,
                username: row.username,
                display_name: row.display_name,
                content: row.content,
                is_anonymous: row.is_anonymous,
                score: parseFloat(row.score),
                total_reactions: parseInt(row.total_reactions),
                comment_count: parseInt(row.comment_count),
                created_at: new Date(row.created_at)
            }));
        }
        catch (error) {
            console.error('Error getting rant of the day history:', error);
            return [];
        }
    }
}
exports.RantOfTheDayService = RantOfTheDayService;
//# sourceMappingURL=rantOfTheDayService.js.map