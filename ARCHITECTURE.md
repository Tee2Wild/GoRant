# GoRant Architecture Design

## 1. Folder Structure

```
GoRant/
├── frontend/                          # Next.js + React app
│   ├── public/
│   │   ├── favicon.ico
│   │   └── images/
│   ├── src/
│   │   ├── pages/
│   │   │   ├── _app.tsx              # Next.js app wrapper
│   │   │   ├── _document.tsx         # HTML document
│   │   │   ├── index.tsx             # Home page (feed)
│   │   │   ├── login.tsx             # Login page
│   │   │   ├── register.tsx          # Registration page
│   │   │   ├── profile/
│   │   │   │   └── [username].tsx    # User profile page
│   │   │   ├── rant/
│   │   │   │   └── [id].tsx          # Single rant detail page
│   │   │   ├── daily/
│   │   │   │   └── index.tsx         # Rant of the Day page
│   │   │   ├── api/                  # API routes (for backend integration)
│   │   │   │   ├── auth/
│   │   │   │   │   ├── login.ts
│   │   │   │   │   ├── register.ts
│   │   │   │   │   └── logout.ts
│   │   │   │   ├── rants.ts
│   │   │   │   ├── comments.ts
│   │   │   │   └── reactions.ts
│   │   │   └── 404.tsx
│   │   │
│   │   ├── components/
│   │   │   ├── Auth/
│   │   │   │   ├── LoginForm.tsx
│   │   │   │   ├── RegisterForm.tsx
│   │   │   │   └── AuthGuard.tsx
│   │   │   ├── Rant/
│   │   │   │   ├── RantCard.tsx
│   │   │   │   ├── RantForm.tsx
│   │   │   │   ├── RantFeed.tsx
│   │   │   │   └── RantDetail.tsx
│   │   │   ├── Comment/
│   │   │   │   ├── CommentCard.tsx
│   │   │   │   ├── CommentForm.tsx
│   │   │   │   └── CommentThread.tsx
│   │   │   ├── Common/
│   │   │   │   ├── Header.tsx
│   │   │   │   ├── Footer.tsx
│   │   │   │   ├── Navbar.tsx
│   │   │   │   ├── LoadingSpinner.tsx
│   │   │   │   └── ErrorBoundary.tsx
│   │   │   ├── Profile/
│   │   │   │   ├── ProfileHeader.tsx
│   │   │   │   ├── ProfileStats.tsx
│   │   │   │   └── UserRants.tsx
│   │   │   └── Reactions/
│   │   │       └── ReactionButtons.tsx
│   │   │
│   │   ├── services/
│   │   │   ├── api.ts               # Axios/fetch client for backend
│   │   │   ├── auth.ts              # Auth service
│   │   │   ├── rants.ts             # Rants service
│   │   │   ├── comments.ts          # Comments service
│   │   │   └── reactions.ts         # Reactions service
│   │   │
│   │   ├── context/
│   │   │   ├── AuthContext.tsx      # Auth state management
│   │   │   ├── UserContext.tsx      # User data state
│   │   │   └── ThemeContext.tsx     # Theme state (light/dark)
│   │   │
│   │   ├── hooks/
│   │   │   ├── useAuth.ts
│   │   │   ├── useRants.ts
│   │   │   └── useFetch.ts
│   │   │
│   │   ├── styles/
│   │   │   ├── globals.css
│   │   │   └── variables.css
│   │   │
│   │   └── utils/
│   │       ├── validation.ts
│   │       ├── formatting.ts
│   │       └── constants.ts
│   │
│   ├── .env.local                   # Environment variables
│   ├── next.config.js
│   ├── tailwind.config.js
│   ├── tsconfig.json
│   ├── package.json
│   └── README.md
│
├── backend/                          # Node.js + Express server
│   ├── src/
│   │   ├── index.ts                 # Server entry point
│   │   │
│   │   ├── config/
│   │   │   ├── database.ts          # PostgreSQL connection
│   │   │   ├── env.ts               # Environment variables
│   │   │   └── cors.ts              # CORS configuration
│   │   │
│   │   ├── models/
│   │   │   ├── User.ts
│   │   │   ├── Rant.ts
│   │   │   ├── Comment.ts
│   │   │   ├── Reaction.ts
│   │   │   └── RantOfTheDay.ts
│   │   │
│   │   ├── routes/
│   │   │   ├── auth.ts              # Auth routes (register, login, logout)
│   │   │   ├── users.ts             # User routes (profile, stats)
│   │   │   ├── rants.ts             # Rant CRUD routes
│   │   │   ├── comments.ts          # Comment CRUD routes
│   │   │   ├── reactions.ts         # Reaction routes
│   │   │   └── daily.ts             # Rant of the Day routes
│   │   │
│   │   ├── controllers/
│   │   │   ├── authController.ts
│   │   │   ├── rantController.ts
│   │   │   ├── commentController.ts
│   │   │   ├── reactionController.ts
│   │   │   ├── userController.ts
│   │   │   └── dailyController.ts
│   │   │
│   │   ├── middleware/
│   │   │   ├── auth.ts              # JWT verification
│   │   │   ├── errorHandler.ts
│   │   │   ├── validation.ts
│   │   │   └── rateLimiting.ts
│   │   │
│   │   ├── services/
│   │   │   ├── authService.ts
│   │   │   ├── rantService.ts
│   │   │   ├── commentService.ts
│   │   │   ├── reactionService.ts
│   │   │   ├── userService.ts
│   │   │   └── dailyService.ts
│   │   │
│   │   ├── utils/
│   │   │   ├── bcrypt.ts            # Password hashing
│   │   │   ├── jwt.ts               # JWT token generation
│   │   │   ├── validation.ts
│   │   │   └── errors.ts
│   │   │
│   │   └── types/
│   │       └── index.ts             # TypeScript interfaces
│   │
│   ├── migrations/                  # Database migrations
│   │   ├── 001_create_users.sql
│   │   ├── 002_create_rants.sql
│   │   ├── 003_create_comments.sql
│   │   ├── 004_create_reactions.sql
│   │   └── 005_create_rant_of_day.sql
│   │
│   ├── seeds/                       # Database seeds for testing
│   │   └── seed.sql
│   │
│   ├── .env                         # Environment variables
│   ├── tsconfig.json
│   ├── package.json
│   └── README.md
│
├── docker-compose.yml               # PostgreSQL docker container
├── .gitignore
└── README.md                        # Project root README
```

---

## 2. Database Schema

### Entity Relationship Diagram

```
Users (1) ──────────────── (Many) Rants
  |                           |
  |                           |
  ├─────────────── (Many) Comments
  │
  │
  └─────────────── (Many) Reactions
```

### Tables

#### `users` table
```sql
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(100),
  bio TEXT,
  avatar_url VARCHAR(500),
  is_anonymous BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP NULL
);
```

#### `rants` table
```sql
CREATE TABLE rants (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content VARCHAR(300) NOT NULL,
  is_anonymous BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_rant_of_day BOOLEAN DEFAULT FALSE,
  rant_of_day_date DATE NULL,
  comment_count INTEGER DEFAULT 0,
  reaction_count INTEGER DEFAULT 0,
  deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_rants_user_id ON rants(user_id);
CREATE INDEX idx_rants_created_at ON rants(created_at DESC);
CREATE INDEX idx_rants_is_rant_of_day ON rants(is_rant_of_day);
```

#### `comments` table
```sql
CREATE TABLE comments (
  id SERIAL PRIMARY KEY,
  rant_id INTEGER NOT NULL REFERENCES rants(id) ON DELETE CASCADE,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_anonymous BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  reaction_count INTEGER DEFAULT 0,
  deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_comments_rant_id ON comments(rant_id);
CREATE INDEX idx_comments_user_id ON comments(user_id);
CREATE INDEX idx_comments_created_at ON comments(created_at DESC);
```

#### `reactions` table
```sql
CREATE TABLE reactions (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  rant_id INTEGER REFERENCES rants(id) ON DELETE CASCADE,
  comment_id INTEGER REFERENCES comments(id) ON DELETE CASCADE,
  reaction_type VARCHAR(20) NOT NULL, -- 'supportive', 'helpful', 'funny', 'inspiring'
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id, rant_id, reaction_type),
  UNIQUE(user_id, comment_id, reaction_type)
);

CREATE INDEX idx_reactions_rant_id ON reactions(rant_id);
CREATE INDEX idx_reactions_comment_id ON reactions(comment_id);
CREATE INDEX idx_reactions_user_id ON reactions(user_id);
```

#### `rant_of_the_day` table
```sql
CREATE TABLE rant_of_the_day (
  id SERIAL PRIMARY KEY,
  rant_id INTEGER NOT NULL REFERENCES rants(id) ON DELETE CASCADE,
  date_selected DATE UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_rant_of_day_date ON rant_of_the_day(date_selected DESC);
```

---

## 3. API Routes

### Authentication Routes
```
POST   /api/auth/register          - Register new user
POST   /api/auth/login             - Login user (returns JWT)
POST   /api/auth/logout            - Logout user
POST   /api/auth/refresh           - Refresh JWT token
GET    /api/auth/me                - Get current user profile
```

### User Routes
```
GET    /api/users/:id              - Get user profile
GET    /api/users/:username        - Get user by username
PUT    /api/users/:id              - Update user profile
GET    /api/users/:id/rants        - Get user's rants
GET    /api/users/:id/stats        - Get user statistics
DELETE /api/users/:id              - Delete user account
```

### Rant Routes
```
GET    /api/rants                  - Get rant feed (paginated)
GET    /api/rants/:id              - Get single rant with comments
POST   /api/rants                  - Create new rant
PUT    /api/rants/:id              - Update rant
DELETE /api/rants/:id              - Delete rant
GET    /api/rants/search?q=query   - Search rants
```

### Comment Routes
```
GET    /api/comments/:rantId       - Get all comments for a rant
POST   /api/comments               - Create comment on a rant
PUT    /api/comments/:id           - Update comment
DELETE /api/comments/:id           - Delete comment
```

### Reaction Routes
```
POST   /api/reactions              - Add reaction to rant/comment
DELETE /api/reactions/:id          - Remove reaction
GET    /api/reactions/rant/:rantId - Get reaction summary for rant
```

### Rant of the Day Routes
```
GET    /api/daily                  - Get current rant of the day
GET    /api/daily/history          - Get past rants of the day
POST   /api/daily                  - Select rant of the day (admin only)
```

---

## 4. Components List

### Authentication Components
- `LoginForm` - Login form with email/password
- `RegisterForm` - Registration form with validation
- `AuthGuard` - HOC to protect routes
- `LogoutButton` - Logout functionality

### Rant Components
- `RantCard` - Display single rant (feed view)
- `RantForm` - Create/edit rant with character counter
- `RantFeed` - Feed of rants with pagination/infinite scroll
- `RantDetail` - Full rant view with all comments
- `DeleteRantButton` - Delete rant action

### Comment Components
- `CommentCard` - Single comment display
- `CommentForm` - Add comment to rant
- `CommentThread` - Thread of comments for a rant
- `DeleteCommentButton` - Delete comment action

### Reaction Components
- `ReactionButtons` - Reaction emoji/button group
- `ReactionCounter` - Show reaction counts

### User Profile Components
- `ProfileHeader` - User name, bio, avatar
- `ProfileStats` - User statistics (rants count, etc.)
- `UserRants` - List of user's rants
- `EditProfileForm` - Edit user information

### Navigation/Layout Components
- `Navbar` - Top navigation bar
- `Sidebar` - Side menu for navigation
- `Header` - Page header
- `Footer` - Page footer
- `LoadingSpinner` - Loading state indicator
- `ErrorBoundary` - Error handling wrapper

### Common Components
- `Button` - Reusable button
- `Input` - Reusable input field
- `Modal` - Modal dialog
- `Toast` - Notification toasts
- `Badge` - Tag/status badges
- `Avatar` - User avatar display
- `Empty` - Empty state display

---

## 5. How Everything Connects

### Data Flow Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    FRONTEND (Next.js + React)               │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  Pages (UI) ──→ Components ──→ Services ──→ API Client      │
│                                                               │
│  Context/Hooks (State Management)                           │
│         ↓                                                     │
│  React Query / SWR (Caching & Data Fetching)               │
│                                                               │
└─────────────────────────────────────┬───────────────────────┘
                                      │
                      ┌───────────────┼────────────────┐
                      │                                │
                   HTTPS                            WSS (WebSocket
                   REST API                         for real-time)
                      │                                │
┌─────────────────────┴────────────────────────────────┴───────┐
│                  BACKEND (Node.js + Express)                  │
├──────────────────────────────────────────────────────────────┤
│                                                                │
│  Routes ──→ Middleware ──→ Controllers ──→ Services ──→ DB  │
│             (Auth, Validation, Error Handling)                │
│                                                                │
│  ┌─────────────────────────────────────────────────────┐    │
│  │ Authentication (JWT)                                │    │
│  │ - Token generation & verification                  │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                                │
│  ┌─────────────────────────────────────────────────────┐    │
│  │ Business Logic (Services)                           │    │
│  │ - Rant creation, comments, reactions               │    │
│  │ - User management                                   │    │
│  │ - Daily rant selection algorithm                   │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                                │
└────────────────────────────┬─────────────────────────────────┘
                             │
┌────────────────────────────┴─────────────────────────────────┐
│           DATABASE (PostgreSQL)                              │
├──────────────────────────────────────────────────────────────┤
│                                                                │
│  • Users table (accounts, auth data)                         │
│  • Rants table (user posts, metadata)                        │
│  • Comments table (replies to rants)                         │
│  • Reactions table (likes/reactions)                         │
│  • RantOfDay table (daily feature)                           │
│                                                                │
└──────────────────────────────────────────────────────────────┘
```

### Authentication Flow

```
User → Login/Register Form
         ↓
    Sends Credentials (HTTPS)
         ↓
    Backend Auth Controller
         ↓
    Validate & Hash Password
         ↓
    Generate JWT Token
         ↓
    Send Token to Frontend
         ↓
    Store in Secure HTTP-Only Cookie
         ↓
    Include in All Subsequent Requests
         ↓
    Backend Verifies Token via Middleware
```

### Rant Creation Flow

```
User → RantForm Component (Tailwind Styled)
         ↓
    Validates Length (≤300 chars)
         ↓
    Submits with AuthContext token
         ↓
    API Service → POST /api/rants
         ↓
    Backend Auth Middleware (Verify JWT)
         ↓
    RantController → RantService
         ↓
    Save to PostgreSQL
         ↓
    Invalidate React Query Cache
         ↓
    RantFeed Re-fetches & Updates
         ↓
    User Sees New Rant Immediately
```

### Comment & Reaction Flow

```
User Views Rant Detail
    ↓
CommentThread Component Loads
    ↓
Fetches Comments via API
    ↓
Displays CommentCards
    ↓
User Clicks ReactionButton
    ↓
POST /api/reactions
    ↓
Updates Reaction Count
    ↓
ReactionButtons Component Updates
```

### Rant of the Day Selection

```
Cron Job (Backend) at Midnight UTC
    ↓
Get All Rants from Past 24 Hours
    ↓
Calculate Score Based On:
    • Comment Count
    • Reaction Count
    • Freshness (not older posts)
    • Community Support Sentiment
    ↓
Select Winner
    ↓
Update rant_of_the_day table
    ↓
Frontend DailyRant Component
    ↓
GET /api/daily
    ↓
Displays Featured Rant Prominently
```

### State Management

**Context API** (Used for):
- Authentication state (logged in, current user)
- User preferences
- Theme selection

**React Query/SWR** (Used for):
- Caching API responses
- Automatic refetching
- Pagination
- Search results

**Component State** (useState):
- Form inputs
- UI toggles (modals, dropdowns)
- Loading states

### Deployment Architecture

```
┌─────────────────┐
│  GitHub Repo    │
└────────┬────────┘
         │
    ┌────┴─────┬────────────┐
    │           │            │
    ↓           ↓            ↓
 [Frontend]  [Backend]  [Database]
    │           │            │
    ↓           ↓            ↓
 Vercel     (Railway/   (Railway/
            Heroku)     AWS RDS)
    │           │            │
    └─────┬─────┴─────┬──────┘
          │           │
    Deployed with CI/CD Pipeline
    (GitHub Actions)
```

---

## Key Design Decisions

1. **JWT Authentication**: Stateless, scalable, suitable for REST APIs
2. **PostgreSQL**: Relational database for structured data with ACID compliance
3. **Next.js API Routes**: Can handle lightweight API logic or proxy to backend
4. **Separation of Concerns**: Frontend/Backend separation for scalability
5. **TypeScript**: Type safety across the full stack
6. **Tailwind CSS**: Utility-first CSS for rapid styling
7. **Anonymous Posting**: Separate `is_anonymous` flag preserves user privacy
8. **Character Limit**: 300 chars enforced at frontend and backend
9. **Soft Deletes**: `deleted_at` timestamp allows data recovery
10. **Indexing**: Strategic indexes on frequently queried columns for performance

---

## Getting Started

1. Set up PostgreSQL database
2. Configure environment variables
3. Run database migrations
4. Start backend server (Node.js)
5. Start frontend dev server (Next.js)
6. Deploy to Vercel (frontend) and Railway/Heroku (backend)
