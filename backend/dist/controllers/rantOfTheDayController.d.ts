import { Request, Response } from 'express';
/**
 * Controller for Rant of the Day endpoints
 */
export declare class RantOfTheDayController {
    /**
     * Get the current rant of the day
     */
    static getCurrentRantOfTheDay(req: Request, res: Response): Promise<void>;
    /**
     * Get the potential rant of the day (top from last 24 hours)
     */
    static getRantOfTheDay(req: Request, res: Response): Promise<void>;
    /**
     * Update the rant of the day (admin/system endpoint)
     */
    static updateRantOfTheDay(req: Request, res: Response): Promise<void>;
    /**
     * Get top rants from last 24 hours (for analysis/debugging)
     */
    static getTopRantsLast24Hours(req: Request, res: Response): Promise<void>;
    /**
     * Get detailed scoring analysis for a specific rant
     */
    static getRantScoringAnalysis(req: Request, res: Response): Promise<void>;
    /**
     * Check if a rant is currently the rant of the day
     */
    static isRantOfTheDay(req: Request, res: Response): Promise<void>;
    /**
     * Get rant of the day history
     */
    static getRantOfTheDayHistory(req: Request, res: Response): Promise<void>;
    /**
     * Run daily rant selection (system endpoint for cron jobs)
     */
    static runDailyRantSelection(req: Request, res: Response): Promise<void>;
}
//# sourceMappingURL=rantOfTheDayController.d.ts.map