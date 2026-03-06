import { Request, Response } from 'express';
/**
 * Controller for rant endpoints
 */
export declare class RantController {
    /**
     * Get all rants with pagination
     */
    static getRants(req: Request, res: Response): Promise<void>;
    /**
     * Get rant by ID
     */
    static getRantById(req: Request, res: Response): Promise<void>;
    /**
     * Create a new rant
     */
    static createRant(req: Request, res: Response): Promise<void>;
    /**
     * Update rant content
     */
    static updateRant(req: Request, res: Response): Promise<void>;
    /**
     * Delete rant
     */
    static deleteRant(req: Request, res: Response): Promise<void>;
    /**
     * Search rants
     */
    static searchRants(req: Request, res: Response): Promise<void>;
}
//# sourceMappingURL=rantController.d.ts.map