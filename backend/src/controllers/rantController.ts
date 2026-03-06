import { Request, Response } from 'express';
import { RantService } from '../services/rantService';
import { ApiResponse } from '../types';

/**
 * Controller for rant endpoints
 */
export class RantController {
  /**
   * Get all rants with pagination
   */
  static async getRants(req: Request, res: Response): Promise<void> {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = Math.min(parseInt(req.query.limit as string) || 20, 100);

      const result = await RantService.getRants(page, limit);

      const response: ApiResponse = {
        success: true,
        data: result
      };
      res.json(response);
    } catch (error) {
      console.error('Error getting rants:', error);
      const response: ApiResponse = {
        success: false,
        message: 'Failed to get rants',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
    }
  }

  /**
   * Get rant by ID
   */
  static async getRantById(req: Request, res: Response): Promise<void> {
    try {
      const id = parseInt(req.params.id);

      if (isNaN(id)) {
        const response: ApiResponse = {
          success: false,
          message: 'Invalid rant ID',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      const rant = await RantService.getRantById(id);

      if (!rant) {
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
        data: rant
      };
      res.json(response);
    } catch (error) {
      console.error('Error getting rant by ID:', error);
      const response: ApiResponse = {
        success: false,
        message: 'Failed to get rant',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
    }
  }

  /**
   * Create a new rant
   */
  static async createRant(req: Request, res: Response): Promise<void> {
    try {
      const { content, is_anonymous } = req.body;
      const userId = req.user?.id; // From auth middleware

      // Validation
      if (!content || typeof content !== 'string' || content.trim().length === 0) {
        const response: ApiResponse = {
          success: false,
          message: 'Rant content is required',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      if (content.length > 300) {
        const response: ApiResponse = {
          success: false,
          message: 'Rant content cannot exceed 300 characters',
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
      } else if (isAnonymous && userId) {
        // User choosing to post anonymously
      } else if (!isAnonymous && !userId) {
        const response: ApiResponse = {
          success: false,
          message: 'Authentication required for non-anonymous posting',
          error: 'AUTH_REQUIRED'
        };
        res.status(401).json(response);
        return;
      }

      const rant = await RantService.createRant({
        content: content.trim(),
        isAnonymous,
        userId: finalUserId
      });

      const response: ApiResponse = {
        success: true,
        message: 'Rant created successfully',
        data: rant
      };
      res.status(201).json(response);
    } catch (error) {
      console.error('Error creating rant:', error);
      const response: ApiResponse = {
        success: false,
        message: 'Failed to create rant',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
    }
  }

  /**
   * Update rant content
   */
  static async updateRant(req: Request, res: Response): Promise<void> {
    try {
      const id = parseInt(req.params.id);
      const { content } = req.body;
      const userId = req.user?.id;

      if (isNaN(id)) {
        const response: ApiResponse = {
          success: false,
          message: 'Invalid rant ID',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      if (!content || typeof content !== 'string' || content.trim().length === 0) {
        const response: ApiResponse = {
          success: false,
          message: 'Rant content is required',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      if (content.length > 300) {
        const response: ApiResponse = {
          success: false,
          message: 'Rant content cannot exceed 300 characters',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      if (!userId) {
        const response: ApiResponse = {
          success: false,
          message: 'Authentication required',
          error: 'AUTH_REQUIRED'
        };
        res.status(401).json(response);
        return;
      }

      const rant = await RantService.updateRant(id, content.trim(), userId);

      if (!rant) {
        const response: ApiResponse = {
          success: false,
          message: 'Rant not found or you do not have permission to edit it',
          error: 'NOT_FOUND'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        message: 'Rant updated successfully',
        data: rant
      };
      res.json(response);
    } catch (error) {
      console.error('Error updating rant:', error);
      const response: ApiResponse = {
        success: false,
        message: 'Failed to update rant',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
    }
  }

  /**
   * Delete rant
   */
  static async deleteRant(req: Request, res: Response): Promise<void> {
    try {
      const id = parseInt(req.params.id);
      const userId = req.user?.id;

      if (isNaN(id)) {
        const response: ApiResponse = {
          success: false,
          message: 'Invalid rant ID',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      if (!userId) {
        const response: ApiResponse = {
          success: false,
          message: 'Authentication required',
          error: 'AUTH_REQUIRED'
        };
        res.status(401).json(response);
        return;
      }

      const deleted = await RantService.deleteRant(id, userId);

      if (!deleted) {
        const response: ApiResponse = {
          success: false,
          message: 'Rant not found or you do not have permission to delete it',
          error: 'NOT_FOUND'
        };
        res.status(404).json(response);
        return;
      }

      const response: ApiResponse = {
        success: true,
        message: 'Rant deleted successfully'
      };
      res.json(response);
    } catch (error) {
      console.error('Error deleting rant:', error);
      const response: ApiResponse = {
        success: false,
        message: 'Failed to delete rant',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
    }
  }

  /**
   * Search rants
   */
  static async searchRants(req: Request, res: Response): Promise<void> {
    try {
      const query = req.query.q as string;
      const page = parseInt(req.query.page as string) || 1;
      const limit = Math.min(parseInt(req.query.limit as string) || 20, 100);

      if (!query || query.trim().length === 0) {
        const response: ApiResponse = {
          success: false,
          message: 'Search query is required',
          error: 'VALIDATION_ERROR'
        };
        res.status(400).json(response);
        return;
      }

      const result = await RantService.searchRants(query.trim(), page, limit);

      const response: ApiResponse = {
        success: true,
        data: result
      };
      res.json(response);
    } catch (error) {
      console.error('Error searching rants:', error);
      const response: ApiResponse = {
        success: false,
        message: 'Failed to search rants',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
    }
  }
}