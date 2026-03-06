export interface User {
    id: number;
    username: string;
    email: string;
    display_name: string;
    bio?: string;
    avatar_url?: string;
    is_active: boolean;
    created_at: Date;
    updated_at: Date;
    last_login_at?: Date;
}
export type ReactionType = 'supportive' | 'helpful' | 'funny' | 'inspiring';
export interface ReactionSummary {
    supportive: number;
    helpful: number;
    funny: number;
    inspiring: number;
}
export interface Rant {
    id: number;
    user_id: number | null;
    user?: User;
    content: string;
    is_anonymous: boolean;
    is_rant_of_day: boolean;
    created_at: Date;
    updated_at: Date;
    comment_count: number;
    reaction_count: number;
    reactions: ReactionSummary;
    user_reaction?: ReactionType;
}
export interface Comment {
    id: number;
    rant_id: number;
    user_id: number | null;
    user?: User;
    content: string;
    is_anonymous: boolean;
    created_at: Date;
    updated_at: Date;
    reaction_count: number;
    reactions: ReactionSummary;
}
export interface Reaction {
    id: number;
    user_id: number;
    rant_id?: number;
    comment_id?: number;
    reaction_type: ReactionType;
    created_at: Date;
}
export interface PaginationMeta {
    page: number;
    limit: number;
    total: number;
    pages: number;
}
export interface PaginatedResponse<T> {
    items: T[];
    pagination: PaginationMeta;
}
export interface ApiResponse<T = any> {
    success: boolean;
    message?: string;
    data?: T;
    error?: string;
    code?: string;
    details?: string;
}
export interface LoginRequest {
    email: string;
    password: string;
}
export interface RegisterRequest {
    username: string;
    email: string;
    password: string;
    display_name?: string;
}
export interface LoginResponse {
    id: number;
    username: string;
    email: string;
    display_name: string;
    avatar_url?: string;
    token: string;
    refreshToken: string;
}
export interface RegisterResponse {
    id: number;
    username: string;
    email: string;
    display_name: string;
    token: string;
}
export interface UserStats {
    rant_count: number;
    comment_count: number;
    reaction_count: number;
    joined_date: string;
    most_recent_rant?: string;
}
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
export interface Report {
    id: number;
    reporter_id: number;
    rant_id?: number;
    comment_id?: number;
    reason: 'spam' | 'inappropriate' | 'harassment' | 'misinformation' | 'other';
    description?: string;
    status: 'pending' | 'under_review' | 'resolved' | 'dismissed';
    reviewed_by?: number;
    created_at: Date;
    updated_at: Date;
    resolved_at?: Date;
}
export interface Follow {
    follower_id: number;
    following_id: number;
    created_at: Date;
}
export interface AuditLog {
    id: number;
    user_id?: number;
    action: string;
    entity_type: string;
    entity_id: number;
    changes: Record<string, any>;
    ip_address?: string;
    created_at: Date;
}
//# sourceMappingURL=index.d.ts.map