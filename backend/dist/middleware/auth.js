"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.requireAuth = exports.authenticate = void 0;
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
/**
 * Authentication middleware
 * Supports both JWT tokens and anonymous posting
 */
const authenticate = (req, res, next) => {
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
            const response = {
                success: false,
                message: 'Server configuration error',
                error: 'INTERNAL_ERROR'
            };
            res.status(500).json(response);
            return;
        }
        const decoded = jsonwebtoken_1.default.verify(token, secret);
        // Attach user to request
        req.user = decoded;
        next();
    }
    catch (error) {
        // Invalid token, but allow anonymous posting
        console.warn('Invalid JWT token, proceeding with anonymous access:', error);
        next();
    }
};
exports.authenticate = authenticate;
/**
 * Require authentication middleware
 * Unlike authenticate(), this middleware requires a valid user
 */
const requireAuth = (req, res, next) => {
    if (!req.user) {
        const response = {
            success: false,
            message: 'Authentication required',
            error: 'AUTH_REQUIRED'
        };
        res.status(401).json(response);
        return;
    }
    next();
};
exports.requireAuth = requireAuth;
//# sourceMappingURL=auth.js.map