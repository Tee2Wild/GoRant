# GoRant - Architecture Summary & Reference

Quick reference guide for the complete GoRant architecture with visual diagrams and summaries.

---

## Architecture Layers

```
┌────────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                          │
│                   (Next.js + React Pages)                      │
│  • Home/Feed Page       • Profile Pages                        │
│  • Auth Pages           • Daily Rant Page                      │
│  • Rant Detail Page     • Search Page                          │
└────────────────────────────────────────────────────────────────┘
                              ↑
                      HTTP(S) REST API
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                    APPLICATION LAYER                           │
│                  (React Components + Hooks)                    │
│  • Auth Components      • Rant Components                      │
│  • Comment Components   • Profile Components                   │
│  • Reaction Components  • Navigation Components               │
└────────────────────────────────────────────────────────────────┘
                              ↑
                              │
┌────────────────────────────────────────────────────────────────┐
│                    STATE MANAGEMENT                            │
│  • Context API (Auth, Theme)                                  │
│  • React Query (Data Caching)                                 │
│  • Component State (Local UI)                                 │
└────────────────────────────────────────────────────────────────┘
                              ↑
                              │
┌────────────────────────────────────────────────────────────────┐
│                    SERVICES LAYER (Frontend)                   │
│              (API Calls, Business Logic)                       │
│  • authService          • rantService                          │
│  • commentService       • reactionService                      │
│  • userService          • apiClient                            │
└────────────────────────────────────────────────────────────────┘
                              ↑
                      HTTP(S) REST API
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                    API LAYER (Backend)                         │
│            (Express Routes + Middleware)                       │
│  • /api/auth/...        • /api/rants/...                      │
│  • /api/users/...       • /api/comments/...                   │
│  • /api/reactions/...   • /api/daily/...                      │
└────────────────────────────────────────────────────────────────┘
                              ↑
                              │
┌────────────────────────────────────────────────────────────────┐
│                    BUSINESS LOGIC LAYER                        │
│            (Express Controllers + Services)                    │
│  • Auth Logic           • Rant Logic                           │
│  • Comment Logic        • Reaction Logic                       │
│  • User Logic           • Daily Selection Logic                │
└────────────────────────────────────────────────────────────────┘
                              ↑
                              │
┌────────────────────────────────────────────────────────────────┐
│                    DATA ACCESS LAYER                           │
│          (Models - Database Queries)                           │
│  • User Model           • Rant Model                           │
│  • Comment Model        • Reaction Model                       │
│  • RantOfDay Model                                            │
└────────────────────────────────────────────────────────────────┘
                              ↑
                              │
┌────────────────────────────────────────────────────────────────┐
│                    PERSISTENCE LAYER                           │
│                   (PostgreSQL Database)                        │
│  • users table          • rants table                          │
│  • comments table       • reactions table                      │
│  • rant_of_the_day table                                      │
└────────────────────────────────────────────────────────────────┘
```

---

## Database Tables & Relationships

| Table | Purpose | Key Columns | Relationships |
|-------|---------|------------|-----------------|
| `users` | User accounts | id, username, email, password_hash, bio, avatar_url | (1) to (M) rants, comments, reactions |
| `rants` | Rant posts | id, user_id, content, is_anonymous, created_at | (M) to (1) users; (1) to (M) comments; (1) to (M) reactions |
| `comments` | Replies to rants | id, rant_id, user_id, content, is_anonymous | (M) to (1) rants, users; (1) to (M) reactions |
| `reactions` | Likes/reactions | id, user_id, rant_id, comment_id, reaction_type | (M) to (1) users, rants, comments |
| `rant_of_the_day` | Daily featured rant | id, rant_id, date_selected | (M) to (1) rants |

---

## API Endpoints Summary

### Authentication (5 endpoints)
| Method | Endpoint | Auth | Purpose |
|--------|----------|------|---------|
| POST | `/api/auth/register` | ❌ | Register new user |
| POST | `/api/auth/login` | ❌ | Login user |
| POST | `/api/auth/logout` | ✅ | Logout user |
| GET | `/api/auth/me` | ✅ | Get current user |
| POST | `/api/auth/refresh` | ❌ | Refresh JWT token |

### Rants (6 endpoints)
| Method | Endpoint | Auth | Purpose |
|--------|----------|------|---------|
| GET | `/api/rants` | ❌ | Get rant feed (paginated) |
| POST | `/api/rants` | ✅ | Create new rant |
| GET | `/api/rants/:id` | ❌ | Get single rant |
| PUT | `/api/rants/:id` | ✅ | Update rant |
| DELETE | `/api/rants/:id` | ✅ | Delete rant |
| GET | `/api/rants/search?q=` | ❌ | Search rants |

### Comments (4 endpoints)
| Method | Endpoint | Auth | Purpose |
|--------|----------|------|---------|
| GET | `/api/comments?rant_id=` | ❌ | Get comments for rant |
| POST | `/api/comments` | ✅ | Create comment |
| PUT | `/api/comments/:id` | ✅ | Update comment |
| DELETE | `/api/comments/:id` | ✅ | Delete comment |

### Reactions (3 endpoints)
| Method | Endpoint | Auth | Purpose |
|--------|----------|------|---------|
| POST | `/api/reactions` | ✅ | Add reaction |
| DELETE | `/api/reactions/:id` | ✅ | Remove reaction |
| GET | `/api/reactions/summary` | ❌ | Get reaction summary |

### Users (5 endpoints)
| Method | Endpoint | Auth | Purpose |
|--------|----------|------|---------|
| GET | `/api/users/:id` | ❌ | Get user profile |
| PUT | `/api/users/:id` | ✅ | Update profile |
| GET | `/api/users/:id/rants` | ❌ | Get user's rants |
| GET | `/api/users/:id/stats` | ❌ | Get user statistics |
| DELETE | `/api/users/:id` | ✅ | Delete account |

### Daily Feature (3 endpoints)
| Method | Endpoint | Auth | Purpose |
|--------|----------|------|---------|
| GET | `/api/daily` | ❌ | Get current rant of the day |
| GET | `/api/daily/history` | ❌ | Get past rants of the day |
| POST | `/api/daily` | 🔐 | Select rant of day (admin) |

**Auth Legend**: ❌ = Public | ✅ = Required | 🔐 = Admin Only

---

## Component Hierarchy

```
<App>
  <AuthProvider>
    <ThemeProvider>
      <MainLayout>
        │
        ├── <Navbar>
        │   ├── <Logo>
        │   ├── <NavLinks>
        │   └── <UserMenu>
        │
        ├── <Sidebar>
        │   ├── <NavLink> (Home)
        │   ├── <NavLink> (Daily Rant)
        │   ├── <NavLink> (Profile) [if logged in]
        │   └── <NavLink> (Search)
        │
        ├── <Content>
        │   ├── <RantFeed> [Home page]
        │   │   ├── <RantForm>
        │   │   ├── <RantCard>
        │   │   ├── <RantCard>
        │   │   └── <Pagination>
        │   │
        │   ├── <RantDetail> [Rant detail page]
        │   │   ├── <RantCard>
        │   │   ├── <ReactionButtons>
        │   │   └── <CommentThread>
        │   │       ├── <CommentForm>
        │   │       ├── <CommentCard>
        │   │       └── <CommentCard>
        │   │
        │   ├── <ProfilePage> [Profile page]
        │   │   ├── <ProfileHeader>
        │   │   ├── <ProfileStats>
        │   │   └── <UserRants>
        │   │       ├── <RantCard>
        │   │       └── <RantCard>
        │   │
        │   └── <DailyPage> [Daily rant page]
        │       ├── <FeaturedRant>
        │       └── <DailyHistory>
        │
        ├── <Footer>
        │
        └── <Modal> [Various modals]
            ├── <LoginForm>
            ├── <RegisterForm>
            └── <EditProfileForm>
```

---

## Data Flow Diagram - Rant Creation

```
┌─────────────────┐
│   User Input    │
│  (RantForm)     │
└────────┬────────┘
         │ onChange
         ↓
┌──────────────────────────┐
│ Component State Updates  │
│ (content, isAnonymous)   │
└────────┬─────────────────┘
         │
         │ Validation
         ↓
┌──────────────────────────┐
│ Frontend Validation      │
│ (length ≤ 300 chars)     │
└────────┬─────────────────┘
         │ onClick (Submit)
         ↓
┌──────────────────────────┐
│ API Service Call         │
│ (rantsService.create)    │
└────────┬─────────────────┘
         │ POST /api/rants
         │ { content, is_anonymous, token }
         ↓
┌──────────────────────────┐
│ Express Routes           │
│ (/api/rants)             │
└────────┬─────────────────┘
         │ Next
         ↓
┌──────────────────────────┐
│ Auth Middleware          │
│ (Verify JWT)             │
└────────┬─────────────────┘
         │ Next
         ↓
┌──────────────────────────┐
│ Validation Middleware    │
│ (Check content length)   │
└────────┬─────────────────┘
         │ Next
         ↓
┌──────────────────────────┐
│ RantController           │
│ (Create action)          │
└────────┬─────────────────┘
         │ Calls
         ↓
┌──────────────────────────┐
│ RantService              │
│ (Business logic)         │
└────────┬─────────────────┘
         │ Calls
         ↓
┌──────────────────────────┐
│ Rant Model               │
│ (Database insert)        │
└────────┬─────────────────┘
         │ Executes
         ↓
┌──────────────────────────┐
│ PostgreSQL               │
│ (INSERT INTO rants)      │
└────────┬─────────────────┘
         │ Returns
         ↓
┌──────────────────────────┐
│ New Rant Object          │
│ (id, user_id, content)   │
└────────┬─────────────────┘
         │ Response
         ↓
┌──────────────────────────┐
│ Frontend (201 Created)   │
│ (Rant added to state)    │
└────────┬─────────────────┘
         │ Invalidate Cache
         ↓
┌──────────────────────────┐
│ React Query              │
│ (Refetch rant feed)      │
└────────┬─────────────────┘
         │ Update
         ↓
┌──────────────────────────┐
│ RantFeed Re-renders      │
│ (New rant visible)       │
└──────────────────────────┘
```

---

## State Management Strategy

### AuthContext (Global)
```
├── user: User | null          # Current logged-in user
├── token: string | null       # JWT access token
├── isLoading: boolean         # Auth check loading
├── login: Function            # Login handler
├── register: Function         # Register handler
├── logout: Function           # Logout handler
└── updateUser: Function       # Update user data
```

### React Query Cache Keys
```
├── ['rants']                  # Rant feed
├── ['rants', page]            # Rant feed page X
├── ['rants', id]              # Single rant
├── ['rants', userId]          # User's rants
├── ['comments', rantId]       # Comments for rant
├── ['users', userId]          # User profile
├── ['daily']                  # Today's rant
└── ['daily', 'history']       # Daily history
```

### Component State (Local)
```
<RantForm>
├── content: string            # Form input
└── isSubmitting: boolean      # Submission state

<LoginForm>
├── email: string              # Form input
├── password: string           # Form input
└── errors: Record<string, string>
```

---

## Deployment Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                        GitHub Repository                          │
│                                                                   │
│  /frontend/              /backend/              /docs/            │
│  (Next.js app)          (Express server)       (This repo)        │
└───────┬──────────────────────┬──────────────────────┬──────┬──────┘
        │                      │                      │      │
        │ git push             │ git push             │      │
        ↓                      ↓                      │      │
┌─────────────────┐   ┌──────────────────┐          │      │
│  Vercel CI/CD   │   │ Railway CI/CD     │          │      │
│  (auto-deploy)  │   │ (auto-deploy)     │          │      │
└────────┬────────┘   └────────┬─────────┘          │      │
         │                     │                     │      │
         │ Build & Deploy      │ Build & Deploy      │      │
         ↓                     ↓                     │      │
┌──────────────────┐   ┌──────────────────┐       │      │
│ Vercel Servers   │   │ Railway Servers   │       │      │
│                  │   │                  │       │      │
│ Domain:          │   │ Domain:          │       │      │
│ gorant.vercel.app│   │ api.gorant.com   │       │      │
│                  │   │                  │       │      │
│ Frontend App     │   │ Backend API      │       │      │
│ • Pages          │   │ • Routes         │       │      │
│ • Components     │   │ • Controllers    │       │      │
│ • Services       │   │ • Services       │       │      │
│ • Styles         │   │ • Models         │       │      │
└────────┬─────────┘   └────────┬────────┘       │      │
         │                      │                │      │
         └──────────┬──────────┘                │      │
                    │                           │      │
                    ↓                           │      │
              HTTP/HTTPS                       │      │
              API Calls                        │      │
                    │                           │      │
                    ├────────────────────────┬──┘      │
                    │                        │         │
                    ↓                        ↓         │
            ┌──────────────────┐    ┌──────────────┐  │
            │  PostgreSQL      │    │   Docs Site  │  │
            │  (Railway)       │    │   (GitHub)   │  │
            │                  │    │              │  │
            │ ✓ Daily Backups  │    │ • Architecture│  │
            │ ✓ Replication    │    │ • Setup      │  │
            │ ✓ High Availability│  │ • API Spec   │  │
            └──────────────────┘    └──────────────┘  │
                                                       │
         ┌─────────────────────────────────────────────┘
         │
         └── Users Access at: https://gorant.com
```

---

## Tech Stack Matrix

| Layer | Technology | Purpose | Alternative |
|-------|-----------|---------|-------------|
| Frontend Framework | Next.js 14 | Full-stack React | Vite + React |
| Styling | Tailwind CSS | Utility CSS | Bootstrap, Material UI |
| State Mgmt | React Query + Context | Data & UI state | Redux, Zustand |
| HTTP Client | Axios | API calls | Fetch API |
| Type Safety | TypeScript | Type checking | JavaScript |
| Backend Framework | Express.js | REST API | Fastify, NestJS |
| Database | PostgreSQL | Relational DB | MySQL, MongoDB |
| ORM/Query | pg (native) | Database queries | Prisma, TypeORM |
| Authentication | JWT | Stateless auth | Sessions, OAuth |
| Password Security | bcrypt | Hashing | Argon2 |
| Scheduled Tasks | node-cron | Daily jobs | Agenda, Bull |
| Rate Limiting | express-rate-limit | API protection | Redis-based |
| Deployment | Vercel + Railway | Hosting | Heroku, DigitalOcean |
| CI/CD | GitHub Actions | Automation | CircleCI, Jenkins |
| Monitoring | Sentry | Error tracking | DataDog, New Relic |

---

## Security Features

| Feature | Implementation | Benefit |
|---------|----------------|---------|
| Password Hashing | bcrypt (10 rounds) | Secure password storage |
| JWT Auth | Signed tokens | Stateless authentication |
| CORS | Whitelist origins | Prevent unauthorized requests |
| Helmet.js | Security headers | HTTP header protection |
| Rate Limiting | 30 req/min write | DDoS & brute force protection |
| Input Validation | Middleware validation | Prevent SQL injection |
| HTTPS | TLS encryption | Data in transit encryption |
| Soft Deletes | deleted_at field | Data recovery capability |
| Environment Variables | .env files | Secret key protection |
| SQL Parameterization | Parameterized queries | SQL injection prevention |

---

## Performance Metrics

### Frontend
- **Time to Interactive**: < 3 seconds
- **First Contentful Paint**: < 1 second
- **Bundle Size**: < 100KB (gzipped)
- **API Calls**: Cached with React Query
- **Images**: Optimized with Next.js Image

### Backend
- **API Response Time**: < 200ms
- **Database Query Time**: < 50ms (with indexes)
- **Max Concurrent Connections**: 20
- **Request Timeout**: 30 seconds
- **Database Connection Pool**: 10 connections

---

## File Structure Reference

```
TOTAL FILES: ~85+ files (estimated)

Frontend Components:
├── Pages: 5 (home, login, register, profile, rant detail, daily)
├── Components: 20+ (Atoms, Molecules, Organisms)
├── Services: 6 (auth, rants, comments, reactions, users, api)
├── Contexts: 3 (Auth, User, Theme)
├── Hooks: 5+ (useAuth, useRants, useFetch, useLocalStorage, usePagination)
├── Styles: 2 (globals, variables)
├── Utils: 3 (validation, formatting, constants)
└── Config: 2 (tailwind, tsconfig)

Backend Code:
├── Routes: 6 (auth, users, rants, comments, reactions, daily)
├── Controllers: 6 (auth, user, rant, comment, reaction, daily)
├── Services: 6 (auth, user, rant, comment, reaction, daily)
├── Models: 5 (User, Rant, Comment, Reaction, RantOfDay)
├── Middleware: 5 (auth, errorHandler, validation, rateLimiting, logger)
├── Config: 3 (database, env, cors)
├── Utils: 3 (jwt, errors, bcrypt)
├── Types: 1 (interfaces)
├── Migrations: 5 (users, rants, comments, reactions, daily)
└── Jobs: 1 (dailyRantSelection)

Documentation:
├── ARCHITECTURE.md (this file structure + diagrams)
├── DATABASE.md (migrations + schema)
├── API_SPECIFICATION.md (endpoints + examples)
├── FRONTEND_ARCHITECTURE.md (components + state)
├── BACKEND_ARCHITECTURE.md (controllers + services)
├── QUICKSTART.md (setup + deployment)
└── CONTRIBUTING.md (guidelines)
```

---

## Feature Dependency Graph

```
Authentication
    ↓
User Management
    ↓
    ├─→ Rant Management
    │       ↓
    │       ├─→ Commenting
    │       │       ↓
    │       │   Reactions
    │       │       ↓
    │       │   User Stats
    │       │
    │       └─→ Search
    │
    ├─→ Profile Pages
    │       ↓
    │       └─→ User Stats
    │
    └─→ Reactions
            ↓
            └─→ Rant Scoring
                    ↓
                    └─→ Rant of the Day

Optional/Future:
├── Notifications
├── Messaging
├── Followers
├── Trending
└── Moderation
```

---

## Deployment Checklist

### Before Deployment
- [ ] All tests passing
- [ ] No console errors in production build
- [ ] Environment variables configured
- [ ] Database migrations tested
- [ ] API endpoints tested
- [ ] CORS configured correctly
- [ ] Security headers configured
- [ ] Rate limiting configured
- [ ] Error logging configured
- [ ] Monitoring/Sentry configured

### Deployment Steps
- [ ] Backend deployed to Railway
- [ ] Database setup on Railway
- [ ] Frontend deployed to Vercel
- [ ] Domain configured
- [ ] SSL/HTTPS enabled
- [ ] Monitoring enabled
- [ ] Backups configured
- [ ] Health checks verified
- [ ] Smoke tests passed

### Post-Deployment
- [ ] Monitor error logs
- [ ] Check performance metrics
- [ ] Verify all features working
- [ ] Test on multiple devices
- [ ] Load testing (optional)
- [ ] Create runbook for common issues

---

## Common Issues & Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| CORS Error | Wrong origin in backend | Update CORS_ORIGIN env var |
| 401 Unauthorized | Token expired/missing | Re-login or refresh token |
| 404 Not Found | Endpoint doesn't exist | Check API route spelling |
| 500 Server Error | Backend error | Check backend logs |
| Database Connection Failed | PostgreSQL not running | Start Docker container |
| Build Failed | TypeScript error | Fix type errors in code |
| Slow Loading | Missing indexes | Add indexes to frequently queried columns |
| Memory Leak | Improper cleanup | Use useEffect cleanup functions |

---

**This architecture is production-ready and scalable.**
