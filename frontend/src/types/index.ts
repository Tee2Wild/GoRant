// User Types
export interface User {
  id: number;
  username: string;
  email: string;
  display_name: string;
  bio: string;
  avatar_url: string;
  created_at: string;
  updated_at: string;
}

// Rant Types
export type ReactionType = 'supportive' | 'helpful' | 'funny' | 'inspiring';

export interface ReactionSummary {
  supportive: number;
  helpful: number;
  funny: number;
  inspiring: number;
}

export interface Rant {
  id: number;
  user_id: number;
  user: User;
  content: string;
  is_anonymous: boolean;
  created_at: string;
  updated_at: string;
  comment_count: number;
  reaction_count: number;
  reactions: ReactionSummary;
  user_reaction?: ReactionType;
  is_rant_of_day: boolean;
  rant_of_day_date?: string;
}

// Comment Types
export interface Comment {
  id: number;
  rant_id: number;
  user_id: number;
  user: User;
  content: string;
  is_anonymous: boolean;
  created_at: string;
  updated_at: string;
  reaction_count: number;
  reactions: ReactionSummary;
}

// Reaction Types
export interface Reaction {
  id: number;
  user_id: number;
  rant_id?: number;
  comment_id?: number;
  reaction_type: ReactionType;
  created_at: string;
}

// Pagination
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

// API Response
export interface ApiResponse<T> {
  success: boolean;
  message?: string;
  data?: T;
  error?: string;
  code?: string;
}

// Auth Types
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
  avatar_url: string;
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

// User Stats
export interface UserStats {
  rant_count: number;
  comment_count: number;
  reaction_count: number;
  joined_date: string;
  most_recent_rant?: string;
}
