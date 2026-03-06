/**
 * Application constants
 */

export const APP_NAME = 'GoRant';
export const APP_DESCRIPTION = 'Share your rants and receive supportive community comments';

// API Constants
export const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3001/api';
export const API_TIMEOUT = 30000; // 30 seconds

// Reaction Types
export const REACTION_TYPES = {
  supportive: { emoji: '❤️', label: 'Supportive', color: 'text-red-500' },
  helpful: { emoji: '💡', label: 'Helpful', color: 'text-yellow-500' },
  funny: { emoji: '😂', label: 'Funny', color: 'text-blue-500' },
  inspiring: { emoji: '✨', label: 'Inspiring', color: 'text-purple-500' },
};

// Character Limits
export const CHAR_LIMITS = {
  RANT: 300,
  COMMENT: 1000,
  DISPLAY_NAME: 100,
  BIO: 500,
  USERNAME: 50,
  EMAIL: 255,
};

// Pagination
export const DEFAULT_PAGE_SIZE = 20;
export const MAX_PAGE_SIZE = 100;

// Local Storage Keys
export const STORAGE_KEYS = {
  TOKEN: 'gorant_token',
  REFRESH_TOKEN: 'gorant_refresh_token',
  USER: 'gorant_user',
  THEME: 'gorant_theme',
  PREFERENCES: 'gorant_preferences',
};

// Route Paths
export const ROUTES = {
  HOME: '/',
  LOGIN: '/login',
  REGISTER: '/register',
  RANT: (id: number) => `/rant/${id}`,
  PROFILE: (username: string) => `/profile/${username}`,
  PROFILE_EDIT: '/profile/edit',
  DAILY: '/daily',
  SEARCH: '/search',
  SETTINGS: '/settings',
  NOT_FOUND: '/404',
};

// Error Messages
export const ERROR_MESSAGES = {
  NETWORK_ERROR: 'Network error. Please check your connection.',
  AUTH_ERROR: 'Authentication failed. Please log in again.',
  NOT_FOUND: 'The requested resource was not found.',
  SERVER_ERROR: 'Server error. Please try again later.',
  VALIDATION_ERROR: 'Please check your input and try again.',
  UNAUTHORIZED: 'You do not have permission to perform this action.',
};

// Success Messages
export const SUCCESS_MESSAGES = {
  RANT_CREATED: 'Your rant has been posted!',
  RANT_UPDATED: 'Your rant has been updated.',
  RANT_DELETED: 'Your rant has been deleted.',
  COMMENT_CREATED: 'Your comment has been posted!',
  COMMENT_UPDATED: 'Your comment has been updated.',
  COMMENT_DELETED: 'Your comment has been deleted.',
  PROFILE_UPDATED: 'Your profile has been updated.',
  LOGIN_SUCCESS: 'Welcome back!',
  LOGOUT_SUCCESS: 'You have been logged out.',
};
