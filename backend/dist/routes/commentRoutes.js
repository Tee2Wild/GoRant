"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const commentController_1 = require("../controllers/commentController");
const auth_1 = require("../middleware/auth");
const router = (0, express_1.Router)();
/**
 * Comment routes
 * All routes are nested under /api/rants/:rantId/comments
 */
// GET /api/rants/:rantId/comments - Get comments for a rant
router.get('/rants/:rantId/comments', commentController_1.CommentController.getComments);
// POST /api/rants/:rantId/comments - Create a new comment (authenticated or anonymous)
router.post('/rants/:rantId/comments', auth_1.authenticate, commentController_1.CommentController.createComment);
// PUT /api/rants/:rantId/comments/:id - Update comment (authenticated only)
router.put('/rants/:rantId/comments/:id', auth_1.authenticate, commentController_1.CommentController.updateComment);
// DELETE /api/rants/:rantId/comments/:id - Delete comment (authenticated only)
router.delete('/rants/:rantId/comments/:id', auth_1.authenticate, commentController_1.CommentController.deleteComment);
exports.default = router;
//# sourceMappingURL=commentRoutes.js.map