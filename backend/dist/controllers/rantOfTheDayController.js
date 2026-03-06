"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.RantOfTheDayController = void 0;
const rantOfTheDayService_1 = require("../services/rantOfTheDayService");
/**
 * Controller for Rant of the Day endpoints
 */
class RantOfTheDayController {
    /**
     * Get the current rant of the day
     */
    static async getCurrentRantOfTheDay(req, res) {
        try {
            const rantOfTheDay = await rantOfTheDayService_1.RantOfTheDayService.getCurrentRantOfTheDay();
            if (!rantOfTheDay) {
                const response = {
                    success: false,
                    message: 'No rant of the day selected yet today'
                };
                res.status(404).json(response);
                return;
            }
            const response = {
                success: true,
                data: rantOfTheDay
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error getting current rant of the day:', error);
            const response = {
                success: false,
                message: 'Failed to get current rant of the day',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Get the potential rant of the day (top from last 24 hours)
     */
    static async getRantOfTheDay(req, res) {
        try {
            const rantOfTheDay = await rantOfTheDayService_1.RantOfTheDayService.getRantOfTheDay();
            if (!rantOfTheDay) {
                const response = {
                    success: false,
                    message: 'No eligible rants in the last 24 hours'
                };
                res.status(404).json(response);
                return;
            }
            const response = {
                success: true,
                data: rantOfTheDay
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error getting rant of the day:', error);
            const response = {
                success: false,
                message: 'Failed to get rant of the day',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Update the rant of the day (admin/system endpoint)
     */
    static async updateRantOfTheDay(req, res) {
        try {
            const rantId = await rantOfTheDayService_1.RantOfTheDayService.updateRantOfTheDay();
            if (!rantId) {
                const response = {
                    success: false,
                    message: 'No eligible rants to select as rant of the day'
                };
                res.status(404).json(response);
                return;
            }
            const response = {
                success: true,
                message: 'Rant of the day updated successfully',
                data: { rant_id: rantId }
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error updating rant of the day:', error);
            const response = {
                success: false,
                message: 'Failed to update rant of the day',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Get top rants from last 24 hours (for analysis/debugging)
     */
    static async getTopRantsLast24Hours(req, res) {
        try {
            const limit = Math.min(parseInt(req.query.limit) || 10, 50); // Max 50
            const topRants = await rantOfTheDayService_1.RantOfTheDayService.getTopRantsLast24Hours(limit);
            const response = {
                success: true,
                data: topRants
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error getting top rants:', error);
            const response = {
                success: false,
                message: 'Failed to get top rants',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Get detailed scoring analysis for a specific rant
     */
    static async getRantScoringAnalysis(req, res) {
        try {
            const rantId = parseInt(req.params.rantId);
            if (isNaN(rantId)) {
                const response = {
                    success: false,
                    message: 'Invalid rant ID',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            const analysis = await rantOfTheDayService_1.RantOfTheDayService.getRantScoringAnalysis(rantId);
            if (!analysis) {
                const response = {
                    success: false,
                    message: 'Rant not found',
                    error: 'NOT_FOUND'
                };
                res.status(404).json(response);
                return;
            }
            const response = {
                success: true,
                data: analysis
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error getting rant scoring analysis:', error);
            const response = {
                success: false,
                message: 'Failed to get rant scoring analysis',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Check if a rant is currently the rant of the day
     */
    static async isRantOfTheDay(req, res) {
        try {
            const rantId = parseInt(req.params.rantId);
            if (isNaN(rantId)) {
                const response = {
                    success: false,
                    message: 'Invalid rant ID',
                    error: 'VALIDATION_ERROR'
                };
                res.status(400).json(response);
                return;
            }
            const isRantOfTheDay = await rantOfTheDayService_1.RantOfTheDayService.isRantOfTheDay(rantId);
            const response = {
                success: true,
                data: { is_rant_of_day: isRantOfTheDay }
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error checking if rant is of the day:', error);
            const response = {
                success: false,
                message: 'Failed to check rant of the day status',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Get rant of the day history
     */
    static async getRantOfTheDayHistory(req, res) {
        try {
            const limit = Math.min(parseInt(req.query.limit) || 30, 100); // Max 100
            const history = await rantOfTheDayService_1.RantOfTheDayService.getRantOfTheDayHistory(limit);
            const response = {
                success: true,
                data: history
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error getting rant of the day history:', error);
            const response = {
                success: false,
                message: 'Failed to get rant of the day history',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
    /**
     * Run daily rant selection (system endpoint for cron jobs)
     */
    static async runDailyRantSelection(req, res) {
        try {
            await rantOfTheDayService_1.RantOfTheDayService.runDailyRantSelection();
            const response = {
                success: true,
                message: 'Daily rant selection completed successfully'
            };
            res.json(response);
        }
        catch (error) {
            console.error('Error running daily rant selection:', error);
            const response = {
                success: false,
                message: 'Failed to run daily rant selection',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
        }
    }
}
exports.RantOfTheDayController = RantOfTheDayController;
//# sourceMappingURL=rantOfTheDayController.js.map