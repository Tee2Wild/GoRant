import { Request, Response } from 'express';
import { RantOfTheDayService } from '../services/rantOfTheDayService';
import { ApiResponse } from '../types';

/**
 * Controller for Rant of the Day endpoints
 */
export class RantOfTheDayController {
  /**
   * Get the current rant of the day
   */
  static async getCurrentRantOfTheDay(req: Request, res: Response): Promise<void> {
    try {
      const rantOfTheDay = await RantOfTheDayService.getCurrentRantOfTheDay();

      if (!rantOfTheDay) {
        const response: ApiResponse = {
          success: false,
          message: 'No rant of the day selected yet today'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        data: rantOfTheDay
      };
      res.json(response);
    } catch (error) {
      console.error('Error getting current rant of the day:', error);
      const response: ApiResponse = {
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
  static async getRantOfTheDay(req: Request, res: Response): Promise<void> {
    try {
      const rantOfTheDay = await RantOfTheDayService.getRantOfTheDay();

      if (!rantOfTheDay) {
        const response: ApiResponse = {
          success: false,
          message: 'No eligible rants in the last 24 hours'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        data: rantOfTheDay
      };
      res.json(response);
    } catch (error) {
      console.error('Error getting rant of the day:', error);
      const response: ApiResponse = {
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
  static async updateRantOfTheDay(req: Request, res: Response): Promise<void> {
    try {
      const rantId = await RantOfTheDayService.updateRantOfTheDay();

      if (!rantId) {
        const response: ApiResponse = {
          success: false,
          message: 'No eligible rants to select as rant of the day'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        message: 'Rant of the day updated successfully',
        data: { rant_id: rantId }
      };
      res.json(response);
    } catch (error) {
      console.error('Error updating rant of the day:', error);
      const response: ApiResponse = {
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
  static async getTopRantsLast24Hours(req: Request, res: Response): Promise<void> {
    try {
      const limit = Math.min(parseInt(req.query.limit as string) || 10, 50); // Max 50
      const topRants = await RantOfTheDayService.getTopRantsLast24Hours(limit);

      const response: ApiResponse = {
        success: true,
        data: topRants
      };
      res.json(response);
    } catch (error) {
      console.error('Error getting top rants:', error);
      const response: ApiResponse = {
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
  static async getRantScoringAnalysis(req: Request, res: Response): Promise<void> {
    try {
      const rantId = parseInt(req.params.rantId);

      if (isNaN(rantId)) {
        const response: ApiResponse = {
          success: false,
          message: 'Invalid rant ID',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      const analysis = await RantOfTheDayService.getRantScoringAnalysis(rantId);

      if (!analysis) {
        const response: ApiResponse = {
          success: false,
          message: 'Rant not found',
          error: 'NOT_FOUND'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        data: analysis
      };
      res.json(response);
    } catch (error) {
      console.error('Error getting rant scoring analysis:', error);
      const response: ApiResponse = {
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
  static async isRantOfTheDay(req: Request, res: Response): Promise<void> {
    try {
      const rantId = parseInt(req.params.rantId);

      if (isNaN(rantId)) {
        const response: ApiResponse = {
          success: false,
          message: 'Invalid rant ID',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      const isRantOfTheDay = await RantOfTheDayService.isRantOfTheDay(rantId);

      const response: ApiResponse = {
        success: true,
        data: { is_rant_of_day: isRantOfTheDay }
      };
      res.json(response);
    } catch (error) {
      console.error('Error checking if rant is of the day:', error);
      const response: ApiResponse = {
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
  static async getRantOfTheDayHistory(req: Request, res: Response): Promise<void> {
    try {
      const limit = Math.min(parseInt(req.query.limit as string) || 30, 100); // Max 100
      const history = await RantOfTheDayService.getRantOfTheDayHistory(limit);

      const response: ApiResponse = {
        success: true,
        data: history
      };
      res.json(response);
    } catch (error) {
      console.error('Error getting rant of the day history:', error);
      const response: ApiResponse = {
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
  static async runDailyRantSelection(req: Request, res: Response): Promise<void> {
    try {
      await RantOfTheDayService.runDailyRantSelection();

      const response: ApiResponse = {
        success: true,
        message: 'Daily rant selection completed successfully'
      };
      res.json(response);
    } catch (error) {
      console.error('Error running daily rant selection:', error);
      const response: ApiResponse = {
        success: false,
        message: 'Failed to run daily rant selection',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
    }
  }
}