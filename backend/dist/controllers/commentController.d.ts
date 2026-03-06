import { Request, Response } from 'express';
/**
 * Controller for comment endpoints
 */
export declare class CommentController {
    /**
     * Get comments for a rant
     */
    static getComments(req: Request, res: Response): Promise<void>;
    /**
     * Create a new comment
     */
    static createComment(req: Request, res: Response): Promise<void>;
    /**
     * Update comment content
     */
    static updateComment(req: Request, res: Response): Promise<void>;
    /**
     * Delete comment
     */
    static deleteComment(req: Request, res: Response): Promise<void>;
}
//# sourceMappingURL=commentController.d.ts.map