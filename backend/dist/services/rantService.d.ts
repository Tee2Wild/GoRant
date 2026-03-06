import { Rant } from '../types';
export interface CreateRantData {
    content: string;
    isAnonymous: boolean;
    userId?: number | null;
}
export interface CreateCommentData {
    rantId: number;
    content: string;
    isAnonymous: boolean;
    userId?: number | null;
}
/**
 * Service class for managing rants with anonymous posting support
 */
export declare class RantService {
    /**
     * Create a new rant with anonymous support
     */
    static createRant(data: CreateRantData): Promise<Rant>;
    /**
     * Get rant by ID with anonymous display logic
     */
    static getRantById(id: number): Promise<Rant | null>;
    /**
     * Get rants feed with pagination
     */
    static getRants(page?: number, limit?: number): Promise<{
        items: Rant[];
        pagination: any;
    }>;
    /**
     * Update rant content
     */
    static updateRant(id: number, content: string, userId: number): Promise<Rant | null>;
    /**
     * Delete rant
     */
    static deleteRant(id: number, userId: number): Promise<boolean>;
    /**
     * Search rants by content
     */
    static searchRants(query: string, page?: number, limit?: number): Promise<{
        items: Rant[];
        pagination: any;
    }>;
}
/**
 * Service class for managing comments with anonymous posting support
 */
export declare class CommentService {
    /**
     * Create a new comment with anonymous support
     */
    static createComment(data: CreateCommentData): Promise<any>;
    /**
     * Get comment by ID with anonymous display logic
     */
    static getCommentById(id: number): Promise<any>;
    /**
     * Get comments for a rant
     */
    static getCommentsForRant(rantId: number, page?: number, limit?: number): Promise<{
        items: any[];
        pagination: any;
    }>;
    /**
     * Update comment content
     */
    static updateComment(id: number, content: string, userId: number): Promise<any>;
    /**
     * Delete comment
     */
    static deleteComment(id: number, userId: number): Promise<boolean>;
}
//# sourceMappingURL=rantService.d.ts.map