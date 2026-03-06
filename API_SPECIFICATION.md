# API Specification - GoRant

Complete REST API specification for the GoRant backend.

---

## Base URL

```
Development:  http://localhost:3001/api
Production:   https://api.gorant.com/api
```

---

## Authentication

### JWT Token
- Sent as `Authorization: Bearer <token>` in header
- Token expires after 7 days
- Refresh token can be used to get new access token

### Response Status Codes
- `200` - OK
- `201` - Created
- `400` - Bad Request
- `401` - Unauthorized
- `403` - Forbidden
- `404` - Not Found
- `409` - Conflict (e.g., username taken)
- `422` - Unprocessable Entity (validation error)
- `500` - Server Error

---

## Authentication Endpoints

### POST /auth/register
Register a new user account.

**Request Body:**
```json
{
  "username": "john_doe",
  "email": "john@example.com",
  "password": "SecurePassword123!",
  "display_name": "John Doe"
}
```

**Response 201:**
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "display_name": "John Doe",
    "token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

**Validation Rules:**
- `username`: 3-50 chars, alphanumeric + underscore, unique
- `email`: Valid email format, unique
- `password`: Minimum 8 chars, uppercase, lowercase, number, special char
- `display_name`: Optional, max 100 chars

---

### POST /auth/login
User login.

**Request Body:**
```json
{
  "email": "john@example.com",
  "password": "SecurePassword123!"
}
```

**Response 200:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "display_name": "John Doe",
    "avatar_url": "https://...",
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

---

### POST /auth/logout
Logout current user. Requires authentication.

**Response 200:**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

### POST /auth/refresh
Refresh JWT token.

**Request Body:**
```json
{
  "refreshToken": "eyJhbGciOiJIUzI1NiIs..."
}
```

**Response 200:**
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

---

### GET /auth/me
Get current authenticated user profile. Requires authentication.

**Response 200:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "display_name": "John Doe",
    "bio": "Software engineer",
    "avatar_url": "https://...",
    "created_at": "2024-01-15T10:30:00Z"
  }
}
```

---

## User Endpoints

### GET /users/:id
Get user profile by ID.

**Response 200:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "username": "john_doe",
    "display_name": "John Doe",
    "bio": "Software engineer",
    "avatar_url": "https://...",
    "created_at": "2024-01-15T10:30:00Z",
    "stats": {
      "rant_count": 15,
      "comment_count": 42,
      "reaction_count": 89
    }
  }
}
```

---

### GET /users?username=john_doe
Get user by username.

**Response 200:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "username": "john_doe",
    "display_name": "John Doe",
    "bio": "Software engineer",
    "avatar_url": "https://...",
    "stats": {
      "rant_count": 15,
      "comment_count": 42,
      "reaction_count": 89
    }
  }
}
```

---

### PUT /users/:id
Update user profile. Requires authentication (can only update own profile).

**Request Body:**
```json
{
  "display_name": "John Developer",
  "bio": "Full-stack developer",
  "avatar_url": "https://..."
}
```

**Response 200:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "username": "john_doe",
    "display_name": "John Developer",
    "bio": "Full-stack developer",
    "avatar_url": "https://..."
  }
}
```

---

### GET /users/:id/rants
Get all rants by a user.

**Query Parameters:**
- `page`: Page number (default: 1)
- `limit`: Items per page (default: 20, max: 100)

**Response 200:**
```json
{
  "success": true,
  "data": {
    "rants": [
      {
        "id": 42,
        "content": "Just finished a 10-hour debugging session...",
        "is_anonymous": false,
        "created_at": "2024-01-20T14:30:00Z",
        "comment_count": 5,
        "reaction_count": 12
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 15,
      "pages": 1
    }
  }
}
```

---

### GET /users/:id/stats
Get user statistics.

**Response 200:**
```json
{
  "success": true,
  "data": {
    "rant_count": 15,
    "comment_count": 42,
    "reaction_count": 89,
    "joined_date": "2024-01-15T10:30:00Z",
    "most_recent_rant": "2024-01-20T14:30:00Z"
  }
}
```

---

### DELETE /users/:id
Delete user account. Requires authentication.

**Response 200:**
```json
{
  "success": true,
  "message": "Account deleted successfully"
}
```

---

## Rant Endpoints

### GET /rants
Get feed of rants (paginated).

**Query Parameters:**
- `page`: Page number (default: 1)
- `limit`: Items per page (default: 20, max: 100)
- `sort`: Sort order - 'recent', 'trending' (default: 'recent')
- `search`: Search term (optional)

**Response 200:**
```json
{
  "success": true,
  "data": {
    "rants": [
      {
        "id": 42,
        "user_id": 1,
        "user": {
          "id": 1,
          "username": "john_doe",
          "display_name": "John Doe",
          "avatar_url": "https://..."
        },
        "content": "Just finished a 10-hour debugging session. Found a missing semicolon. FML.",
        "is_anonymous": false,
        "created_at": "2024-01-20T14:30:00Z",
        "updated_at": "2024-01-20T14:30:00Z",
        "comment_count": 5,
        "reaction_count": 12,
        "reactions": {
          "supportive": 7,
          "helpful": 3,
          "funny": 2,
          "inspiring": 0
        },
        "user_reaction": "supportive"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 543,
      "pages": 28
    }
  }
}
```

---

### GET /rants/:id
Get single rant with comments.

**Query Parameters:**
- `include_comments`: Boolean (default: true)
- `comment_limit`: Number of comments to include (default: 10)

**Response 200:**
```json
{
  "success": true,
  "data": {
    "id": 42,
    "user_id": 1,
    "user": {
      "id": 1,
      "username": "john_doe",
      "display_name": "John Doe",
      "avatar_url": "https://..."
    },
    "content": "Just finished a 10-hour debugging session. Found a missing semicolon. FML.",
    "is_anonymous": false,
    "created_at": "2024-01-20T14:30:00Z",
    "comment_count": 5,
    "reaction_count": 12,
    "reactions": {
      "supportive": 7,
      "helpful": 3,
      "funny": 2,
      "inspiring": 0
    },
    "comments": [
      {
        "id": 100,
        "user_id": 2,
        "user": {
          "id": 2,
          "username": "jane_smith",
          "display_name": "Jane Smith",
          "avatar_url": "https://..."
        },
        "content": "I feel you! The classic missing semicolon hunt.",
        "is_anonymous": false,
        "created_at": "2024-01-20T15:00:00Z",
        "reaction_count": 3,
        "reactions": {
          "supportive": 2,
          "funny": 1
        }
      }
    ]
  }
}
```

---

### POST /rants
Create a new rant. Requires authentication.

**Request Body:**
```json
{
  "content": "Just finished a 10-hour debugging session. Found a missing semicolon. FML.",
  "is_anonymous": false
}
```

**Validation:**
- `content`: Required, max 300 characters
- `is_anonymous`: Boolean, optional (default: false)

**Response 201:**
```json
{
  "success": true,
  "message": "Rant created successfully",
  "data": {
    "id": 42,
    "user_id": 1,
    "content": "Just finished a 10-hour debugging session. Found a missing semicolon. FML.",
    "is_anonymous": false,
    "created_at": "2024-01-20T14:30:00Z",
    "comment_count": 0,
    "reaction_count": 0
  }
}
```

---

### PUT /rants/:id
Update a rant. Requires authentication (can only update own rant).

**Request Body:**
```json
{
  "content": "Updated rant content..."
}
```

**Response 200:**
```json
{
  "success": true,
  "message": "Rant updated successfully",
  "data": {
    "id": 42,
    "content": "Updated rant content...",
    "updated_at": "2024-01-20T14:45:00Z"
  }
}
```

---

### DELETE /rants/:id
Delete a rant. Requires authentication (can only delete own rant or be admin).

**Response 200:**
```json
{
  "success": true,
  "message": "Rant deleted successfully"
}
```

---

### GET /rants/search?q=query
Search rants by content.

**Query Parameters:**
- `q`: Search query (required, min 2 chars)
- `page`: Page number (default: 1)
- `limit`: Items per page (default: 20)

**Response 200:**
```json
{
  "success": true,
  "data": {
    "rants": [...],
    "pagination": {...}
  }
}
```

---

## Comment Endpoints

### GET /comments?rant_id=42
Get all comments for a rant.

**Query Parameters:**
- `rant_id`: Rant ID (required)
- `page`: Page number (default: 1)
- `limit`: Items per page (default: 20)
- `sort`: 'recent' or 'top_reactions' (default: 'recent')

**Response 200:**
```json
{
  "success": true,
  "data": {
    "comments": [
      {
        "id": 100,
        "rant_id": 42,
        "user_id": 2,
        "user": {
          "id": 2,
          "username": "jane_smith",
          "display_name": "Jane Smith",
          "avatar_url": "https://..."
        },
        "content": "I feel you! The classic missing semicolon hunt.",
        "is_anonymous": false,
        "created_at": "2024-01-20T15:00:00Z",
        "reaction_count": 3,
        "reactions": {
          "supportive": 2,
          "funny": 1
        }
      }
    ],
    "pagination": {...}
  }
}
```

---

### POST /comments
Create a comment on a rant. Requires authentication.

**Request Body:**
```json
{
  "rant_id": 42,
  "content": "I feel you! The classic missing semicolon hunt.",
  "is_anonymous": false
}
```

**Validation:**
- `rant_id`: Required, must be valid rant
- `content`: Required, max 1000 characters
- `is_anonymous`: Boolean, optional

**Response 201:**
```json
{
  "success": true,
  "message": "Comment created successfully",
  "data": {
    "id": 100,
    "rant_id": 42,
    "user_id": 2,
    "content": "I feel you! The classic missing semicolon hunt.",
    "is_anonymous": false,
    "created_at": "2024-01-20T15:00:00Z",
    "reaction_count": 0
  }
}
```

---

### PUT /comments/:id
Update a comment. Requires authentication (can only update own comment).

**Request Body:**
```json
{
  "content": "Updated comment content..."
}
```

**Response 200:**
```json
{
  "success": true,
  "message": "Comment updated successfully",
  "data": {
    "id": 100,
    "content": "Updated comment content...",
    "updated_at": "2024-01-20T15:15:00Z"
  }
}
```

---

### DELETE /comments/:id
Delete a comment. Requires authentication.

**Response 200:**
```json
{
  "success": true,
  "message": "Comment deleted successfully"
}
```

---

## Reaction Endpoints

### POST /reactions
Add a reaction to a rant or comment. Requires authentication.

**Request Body:**
```json
{
  "rant_id": 42,
  "reaction_type": "supportive"
}
```
Or:
```json
{
  "comment_id": 100,
  "reaction_type": "funny"
}
```

**Valid Reaction Types:**
- `supportive` - ❤️ You've got this!
- `helpful` - 💡 This helps me
- `funny` - 😂 Made me laugh
- `inspiring` - ✨ This inspires me

**Response 201:**
```json
{
  "success": true,
  "message": "Reaction added successfully",
  "data": {
    "id": 200,
    "user_id": 1,
    "rant_id": 42,
    "reaction_type": "supportive",
    "created_at": "2024-01-20T15:30:00Z"
  }
}
```

---

### DELETE /reactions/:id
Remove a reaction. Requires authentication.

**Response 200:**
```json
{
  "success": true,
  "message": "Reaction removed successfully"
}
```

---

### GET /reactions/summary?rant_id=42
Get reaction summary for a rant.

**Query Parameters:**
- `rant_id`: Rant ID (required)

OR

- `comment_id`: Comment ID (required)

**Response 200:**
```json
{
  "success": true,
  "data": {
    "supportive": 7,
    "helpful": 3,
    "funny": 2,
    "inspiring": 0,
    "total": 12,
    "user_reaction": "supportive"
  }
}
```

---

## Daily (Rant of the Day) Endpoints

### GET /daily
Get current rant of the day.

**Response 200:**
```json
{
  "success": true,
  "data": {
    "id": 42,
    "user": {
      "id": 1,
      "username": "john_doe",
      "display_name": "John Doe",
      "avatar_url": "https://..."
    },
    "content": "Just finished a 10-hour debugging session. Found a missing semicolon. FML.",
    "is_anonymous": false,
    "created_at": "2024-01-20T14:30:00Z",
    "date_selected": "2024-01-21",
    "comment_count": 42,
    "reaction_count": 187,
    "reactions": {
      "supportive": 120,
      "helpful": 40,
      "funny": 20,
      "inspiring": 7
    }
  }
}
```

---

### GET /daily/history
Get past rants of the day.

**Query Parameters:**
- `limit`: Number of days (default: 7, max: 30)

**Response 200:**
```json
{
  "success": true,
  "data": [
    {
      "id": 42,
      "user": {...},
      "content": "...",
      "date_selected": "2024-01-21",
      "reaction_count": 187
    },
    {
      "id": 41,
      "user": {...},
      "content": "...",
      "date_selected": "2024-01-20",
      "reaction_count": 156
    }
  ]
}
```

---

### POST /daily (Admin only)
Select rant of the day manually.

**Request Body:**
```json
{
  "rant_id": 42
}
```

**Response 201:**
```json
{
  "success": true,
  "message": "Rant of the day selected successfully",
  "data": {
    "id": 42,
    "date_selected": "2024-01-21"
  }
}
```

---

## Error Responses

### 400 Bad Request
```json
{
  "success": false,
  "error": "Bad Request",
  "message": "Username is required",
  "code": "VALIDATION_ERROR"
}
```

### 401 Unauthorized
```json
{
  "success": false,
  "error": "Unauthorized",
  "message": "Invalid or expired token",
  "code": "AUTH_ERROR"
}
```

### 404 Not Found
```json
{
  "success": false,
  "error": "Not Found",
  "message": "Rant not found",
  "code": "NOT_FOUND"
}
```

### 409 Conflict
```json
{
  "success": false,
  "error": "Conflict",
  "message": "Username already exists",
  "code": "CONFLICT"
}
```

### 422 Unprocessable Entity
```json
{
  "success": false,
  "error": "Unprocessable Entity",
  "message": "Content exceeds 300 character limit",
  "code": "VALIDATION_ERROR"
}
```

### 500 Server Error
```json
{
  "success": false,
  "error": "Internal Server Error",
  "message": "An unexpected error occurred",
  "code": "SERVER_ERROR"
}
```

---

## Rate Limiting

All endpoints are rate-limited:
- **Authentication endpoints**: 5 requests per hour
- **Write endpoints** (POST, PUT, DELETE): 30 requests per minute
- **Read endpoints** (GET): 100 requests per minute

Rate limit info is included in response headers:
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1705779600
```

---

## CORS Configuration

Allowed origins (configure in backend):
- `http://localhost:3000` (Development)
- `https://gorant.vercel.app` (Production)
- `https://www.gorant.com` (Production)

---

## Pagination

All list endpoints use cursor-based pagination:
- `page`: Current page (1-based)
- `limit`: Items per page (1-100, default 20)

Response format:
```json
{
  "success": true,
  "data": {
    "items": [...],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 543,
      "pages": 28
    }
  }
}
```
