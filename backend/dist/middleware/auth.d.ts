import { Request, Response, NextFunction } from 'express';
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
export declare const authenticate: (req: Request, res: Response, next: NextFunction) => void;
/**
 * Require authentication middleware
 * Unlike authenticate(), this middleware requires a valid user
 */
export declare const requireAuth: (req: Request, res: Response, next: NextFunction) => void;
//# sourceMappingURL=auth.d.ts.map