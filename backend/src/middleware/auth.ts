import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { ApiResponse } from '../types';

// Extend Express Request interface to include user
declare global {
  namespace Express {
    interface Request {
      user?: {
        id: number;
        email: string;
        username: string;
      };
    }
  }
}

/**
 * Authentication middleware
 * Supports both JWT tokens and anonymous posting
 */
export const authenticate = (req: Request, res: Response, next: NextFunction): void => {
  try {
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.startsWith('Bearer ') ? authHeader.substring(7) : null;

    // If no token, allow anonymous posting (user will be null)
    if (!token) {
      return next();
    }

    // Verify JWT token
    const secret = process.env.JWT_SECRET;
    if (!secret) {
      console.error('JWT_SECRET not configured');
      const response: ApiResponse = {
        success: false,
        message: 'Server configuration error',
        error: 'INTERNAL_ERROR'
      };
      res.status(500).json(response);
      return;
    }

    const decoded = jwt.verify(token, secret) as {
      id: number;
      email: string;
      username: string;
    };

    // Attach user to request
    req.user = decoded;
    next();
  } catch (error) {
    // Invalid token, but allow anonymous posting
    console.warn('Invalid JWT token, proceeding with anonymous access:', error);
    next();
  }
};

/**
 * Require authentication middleware
 * Unlike authenticate(), this middleware requires a valid user
 */
export const requireAuth = (req: Request, res: Response, next: NextFunction): void => {
  if (!req.user) {
    const response: ApiResponse = {
      success: false,
      message: 'Authentication required',
      error: 'AUTH_REQUIRED'
    };
    res.status(401).json(response);
    return;
  }
  next();
};