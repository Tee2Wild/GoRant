"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.CommentController = void 0;
const rantService_1 = require("../services/rantService");
/**
 * Controller for comment endpoints
 */
class CommentController {
    /**
     * Get comments for a rant
     */
    static async getComments(req, res) {
        try {
            const rantId = parseInt(req.params.rantId);
            const page = parseInt(req.query.page) || 1;
            const limit = Math.min(parseInt(req.query.limit) || 20, 100);
            if (isNaN(rantId)) {
                const response = {
                    success: false,
                    message: 'Invalid rant ID',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            const result = await rantService_1.CommentService.getCommentsForRant(rantId, page, limit);
            const response = {
                success: true,
                data: result
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error getting comments:', error);
            const response = {
                success: false,
                message: 'Failed to get comments',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Create a new comment
     */
    static async createComment(req, res) {
        try {
            const rantId = parseInt(req.params.rantId);
            const { content, is_anonymous } = req.body;
            const userId = req.user?.id; // From auth middleware
            if (isNaN(rantId)) {
                const response = {
                    success: false,
                    message: 'Invalid rant ID',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            // Validation
            if (!content || typeof content !== 'string' || content.trim().length === 0) {
                const response = {
                    success: false,
                    message: 'Comment content is required',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            if (content.length > 200) {
                const response = {
                    success: false,
                    message: 'Comment content cannot exceed 200 characters',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            // Anonymous posting logic
            const isAnonymous = Boolean(is_anonymous);
            const finalUserId = isAnonymous && !userId ? null : userId;
            if (isAnonymous && !userId) {
                // Fully anonymous posting (no account required)
            }
            else if (isAnonymous && userId) {
                // User choosing to post anonymously
            }
            else if (!isAnonymous && !userId) {
                const response = {
                    success: false,
                    message: 'Authentication required for non-anonymous posting',
                    error: 'AUTH_REQUIRED'
                };
                res.status(401).json(response);
                return;
            }
            const comment = await rantService_1.CommentService.createComment({
                rantId,
                content: content.trim(),
                isAnonymous,
                userId: finalUserId
            });
            const response = {
                success: true,
                message: 'Comment created successfully',
                data: comment
            };
            res.status(201).json(response);
        }
        catch (error) {
            console.error('Error creating comment:', error);
            const response = {
                success: false,
                message: 'Failed to create comment',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Update comment content
     */
    static async updateComment(req, res) {
        try {
            const id = parseInt(req.params.id);
            const { content } = req.body;
            const userId = req.user?.id;
            if (isNaN(id)) {
                const response = {
                    success: false,
                    message: 'Invalid comment ID',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            if (!content || typeof content !== 'string' || content.trim().length === 0) {
                const response = {
                    success: false,
                    message: 'Comment content is required',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            if (content.length > 200) {
                const response = {
                    success: false,
                    message: 'Comment content cannot exceed 200 characters',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            if (!userId) {
                const response = {
                    success: false,
                    message: 'Authentication required',
                    error: 'AUTH_REQUIRED'
                };
                res.status(401).json(response);
                return;
            }
            const comment = await rantService_1.CommentService.updateComment(id, content.trim(), userId);
            if (!comment) {
                const response = {
                    success: false,
                    message: 'Comment not found or you do not have permission to edit it',
                    error: 'NOT_FOUND'
                };
                res.status(404).json(response);
                return;
            }
            const response = {
                success: true,
                message: 'Comment updated successfully',
                data: comment
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error updating comment:', error);
            const response = {
                success: false,
                message: 'Failed to update comment',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Delete comment
     */
    static async deleteComment(req, res) {
        try {
            const id = parseInt(req.params.id);
            const userId = req.user?.id;
            if (isNaN(id)) {
                const response = {
                    success: false,
                    message: 'Invalid comment ID',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            if (!userId) {
                const response = {
                    success: false,
                    message: 'Authentication required',
                    error: 'AUTH_REQUIRED'
                };
                res.status(401).json(response);
                return;
            }
            const deleted = await rantService_1.CommentService.deleteComment(id, userId);
            if (!deleted) {
                const response = {
                    success: false,
                    message: 'Comment not found or you do not have permission to delete it',
                    error: 'NOT_FOUND'
                };
                res.status(404).json(response);
                return;
            }
            const response = {
                success: true,
                message: 'Comment deleted successfully'
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error deleting comment:', error);
            const response = {
                success: false,
                message: 'Failed to delete comment',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
}
exports.CommentController = CommentController;
//# sourceMappingURL=commentController.js.map