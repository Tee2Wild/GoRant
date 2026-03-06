export interface RantOfTheDayResult {
    rant_id: number;
    user_id: number | null;
    username: string | null;
    display_name: string;
    content: string;
    is_anonymous: boolean;
    score: number;
    total_reactions: number;
    comment_count: number;
    created_at: Date;
}
export interface RantScoreBreakdown {
    rant_id: number;
    content: string;
    score: number;
    total_reactions: number;
    comment_count: number;
    created_at: Date;
    rank: number;
}
/**
 * Service class for managing "Rant of the Day" selection algorithm
 */
export declare class RantOfTheDayService {
    /**
     * Calculate the score for a specific rant using the comprehensive algorithm
     */
    static calculateRantScore(rantId: number): Promise<number>;
    /**
     * Get the current rant of the day
     */
    static getCurrentRantOfTheDay(): Promise<RantOfTheDayResult | null>;
    /**
     * Get the top rant from the last 24 hours (potential rant of the day)
     */
    static getRantOfTheDay(): Promise<RantOfTheDayResult | null>;
    /**
     * Update the rant of the day (mark new one, unmark old one)
     */
    static updateRantOfTheDay(): Promise<number | null>;
    /**
     * Get top rants from the last 24 hours for analysis/debugging
     */
    static getTopRantsLast24Hours(limit?: number): Promise<RantScoreBreakdown[]>;
    /**
     * Run the daily rant selection process
     * This should be called by a cron job or scheduled task
     */
    static runDailyRantSelection(): Promise<void>;
    /**
     * Get detailed scoring breakdown for analysis
     */
    static getRantScoringAnalysis(rantId: number): Promise<any>;
    /**
     * Check if a rant is currently the rant of the day
     */
    static isRantOfTheDay(rantId: number): Promise<boolean>;
    /**
     * Get rant of the day history (past selections)
     */
    static getRantOfTheDayHistory(limit?: number): Promise<RantOfTheDayResult[]>;
}
//# sourceMappingURL=rantOfTheDayService.d.ts.map