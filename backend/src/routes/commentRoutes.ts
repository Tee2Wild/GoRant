import { Router } from 'express';
import { CommentController } from '../controllers/commentController';
import { authenticate } from '../middleware/auth';

const router = Router();

/**
 * Comment routes
 * All routes are nested under /api/rants/:rantId/comments
 */

// GET /api/rants/:rantId/comments - Get comments for a rant
router.get('/rants/:rantId/comments', CommentController.getComments);

// POST /api/rants/:rantId/comments - Create a new comment (authenticated or anonymous)
router.post('/rants/:rantId/comments', authenticate, CommentController.createComment);

// PUT /api/rants/:rantId/comments/:id - Update comment (authenticated only)
router.put('/rants/:rantId/comments/:id', authenticate, CommentController.updateComment);

// DELETE /api/rants/:rantId/comments/:id - Delete comment (authenticated only)
router.delete('/rants/:rantId/comments/:id', authenticate, CommentController.deleteComment);

export default router;