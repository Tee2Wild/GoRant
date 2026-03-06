# GoRant - Visual Reference & Implementation Checklist

Complete visual guide and interactive checklist for implementing GoRant.

---

## 📊 System Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         USERS                                   │
│                    (Web Browser)                                │
└─────────────────────────────┬───────────────────────────────────┘
                              │
                    HTTPS (Port 443)
                              │
        ┌─────────────────────┴──────────────────────┐
        │                                            │
        ↓                                            ↓
┌──────────────────┐                        ┌──────────────────┐
│   FRONTEND       │                        │    BACKEND       │
│   (Vercel)       │◄─────HTTP(S) API────►  │   (Railway)      │
│                  │     REST/JSON          │                  │
│  • Next.js       │     (Port 3001)        │  • Express       │
│  • React         │                        │  • Node.js       │
│  • Tailwind CSS  │                        │  • TypeScript    │
│  • React Query   │                        │  • JWT Auth      │
│                  │                        │  • Validation    │
│ Domain:          │                        │ Domain:          │
│ gorant.vercel    │                        │ api.gorant.com   │
│ .app             │                        │                  │
└──────────────────┘                        └────────┬─────────┘
                                                     │
                                            SQL (Port 5432)
                                                     │
                                                     ↓
                                            ┌──────────────────┐
                                            │    DATABASE      │
                                            │   (Railway PG)   │
                                            │                  │
                                            │  • PostgreSQL    │
                                            │  • 5 Tables      │
                                            │  • Indexes       │
                                            │  • Backups       │
                                            │                  │
                                            │ Backup: Daily    │
                                            │ Version: 15      │
                                            └──────────────────┘
```

---

## 🔄 User Journey Flow

```
VISITOR
  │
  ├─ First time?
  │  ├─ Click "Sign Up"
  │  │  ├─ Enter username, email, password
  │  │  ├─ POST /api/auth/register
  │  │  └─ ✅ Account created, logged in
  │  │
  │  └─ Redirected to Home
  │
  └─ Returning user?
     ├─ Click "Login"
     │  ├─ Enter email, password
     │  ├─ POST /api/auth/login
     │  ├─ ✅ Receive JWT token
     │  ├─ Save token (localStorage/cookie)
     │  └─ Redirected to Home
     │
     └─ HOME PAGE
        ├─ GET /api/rants (feed)
        │  └─ Display rants with pagination
        │
        ├─ Create Rant
        │  ├─ Click "What's on your mind?"
        │  ├─ Type rant (max 300 chars)
        │  ├─ Toggle anonymous (optional)
        │  ├─ POST /api/rants
        │  └─ ✅ Rant posted (appears at top)
        │
        ├─ View Rant Detail
        │  ├─ Click on rant
        │  ├─ GET /api/rants/:id
        │  ├─ GET /api/comments?rant_id=:id
        │  │  └─ Display all comments
        │  │
        │  └─ Interact
        │     ├─ Add Reaction
        │     │  ├─ Click emoji (supportive, helpful, funny, inspiring)
        │     │  └─ POST /api/reactions
        │     │
        │     └─ Add Comment
        │        ├─ Type comment
        │        ├─ POST /api/comments
        │        └─ Display new comment
        │
        ├─ Visit Profile
        │  ├─ Click username or "Profile"
        │  ├─ GET /api/users/:id
        │  ├─ GET /api/users/:id/stats
        │  ├─ GET /api/users/:id/rants
        │  │  └─ Display profile info & rants
        │  │
        │  └─ Edit Profile (if own profile)
        │     ├─ Click "Edit Profile"
        │     ├─ Update display name, bio, avatar
        │     ├─ PUT /api/users/:id
        │     └─ ✅ Profile updated
        │
        ├─ View Rant of the Day
        │  ├─ Click "Daily Rant"
        │  ├─ GET /api/daily
        │  │  └─ Display featured rant
        │  │
        │  └─ GET /api/daily/history
        │     └─ Display past 7 days of rants
        │
        ├─ Search Rants
        │  ├─ Click search bar
        │  ├─ Enter search term
        │  ├─ GET /api/rants/search?q=term
        │  └─ Display search results
        │
        └─ Logout
           ├─ Click "Logout"
           ├─ POST /api/auth/logout
           └─ Redirect to login page
```

---

## 🏗️ Component Dependency Tree

```
<App>
├── <AuthProvider>
│   └── <ThemeProvider>
│       └── <MainLayout>
│           ├── <Navbar>
│           │   ├── <Logo>
│           │   ├── <NavLinks>
│           │   │   ├── <Link to="/">Home</Link>
│           │   │   ├── <Link to="/daily">Daily</Link>
│           │   │   ├── <Link to="/profile">Profile</Link>
│           │   │   └── <Link to="/search">Search</Link>
│           │   └── <UserMenu>
│           │       ├── <Button onClick={handleLogout}>Logout</Button>
│           │       └── <ThemeToggle>
│           │
│           ├── <Sidebar>
│           │   ├── <NavLink icon="home">Home</NavLink>
│           │   ├── <NavLink icon="star">Daily Rant</NavLink>
│           │   ├── <NavLink icon="user">Profile</NavLink>
│           │   ├── <NavLink icon="search">Search</NavLink>
│           │   └── <NavLink icon="info">About</NavLink>
│           │
│           ├── <Content>
│           │   ├── <HomePage>
│           │   │   ├── <RantForm>
│           │   │   │   ├── <TextArea/>
│           │   │   │   ├── <CharacterCounter/>
│           │   │   │   ├── <Checkbox>Anonymous</Checkbox>
│           │   │   │   └── <Button type="submit">Post Rant</Button>
│           │   │   │
│           │   │   └── <RantFeed>
│           │   │       ├── <RantCard>
│           │   │       │   ├── <Avatar src={user.avatar} />
│           │   │       │   ├── <Text>{user.display_name}</Text>
│           │   │       │   ├── <Text>{rant.content}</Text>
│           │   │       │   ├── <Timestamp>{rant.created_at}</Timestamp>
│           │   │       │   ├── <ReactionButtons>
│           │   │       │   │   ├── <Button emoji="❤️">Supportive</Button>
│           │   │       │   │   ├── <Button emoji="💡">Helpful</Button>
│           │   │       │   │   ├── <Button emoji="😂">Funny</Button>
│           │   │       │   │   └── <Button emoji="✨">Inspiring</Button>
│           │   │       │   └── <Button>Comments ({rant.comment_count})</Button>
│           │   │       ├── <RantCard>...</RantCard>
│           │   │       └── <Pagination>
│           │   │
│           │   ├── <RantDetailPage>
│           │   │   ├── <RantCard>...</RantCard>
│           │   │   └── <CommentThread>
│           │   │       ├── <CommentForm>
│           │   │       │   ├── <TextArea/>
│           │   │       │   ├── <Checkbox>Anonymous</Checkbox>
│           │   │       │   └── <Button>Post Comment</Button>
│           │   │       ├── <CommentCard>
│           │   │       │   ├── <Avatar/>
│           │   │       │   ├── <Text>{comment.content}</Text>
│           │   │       │   └── <ReactionButtons/>
│           │   │       └── <CommentCard>...</CommentCard>
│           │   │
│           │   ├── <ProfilePage>
│           │   │   ├── <ProfileHeader>
│           │   │   │   ├── <Avatar size="lg"/>
│           │   │   │   ├── <Text>{user.display_name}</Text>
│           │   │   │   ├── <Text>@{user.username}</Text>
│           │   │   │   ├── <Text>{user.bio}</Text>
│           │   │   │   └── <Button>Edit Profile</Button>
│           │   │   ├── <ProfileStats>
│           │   │   │   ├── <Stat label="Rants" value={stats.rant_count}/>
│           │   │   │   ├── <Stat label="Comments" value={stats.comment_count}/>
│           │   │   │   └── <Stat label="Reactions" value={stats.reaction_count}/>
│           │   │   └── <UserRants>
│           │   │       ├── <RantCard>...</RantCard>
│           │   │       └── <RantCard>...</RantCard>
│           │   │
│           │   ├── <DailyPage>
│           │   │   ├── <DailyHeader>
│           │   │   │   ├── <Text>Today's Rant</Text>
│           │   │   │   └── <Date>{date}</Date>
│           │   │   ├── <FeaturedRant>
│           │   │   │   ├── <LargeRantCard>
│           │   │   │   │   ├── <Avatar/>
│           │   │   │   │   ├── <Text>{rant.content}</Text>
│           │   │   │   │   ├── <Badge>⭐ Rant of the Day</Badge>
│           │   │   │   │   └── <ReactionButtons/>
│           │   │   │   └── <CommentThread>...</CommentThread>
│           │   │   └── <DailyHistory>
│           │   │       ├── <RantCard>...</RantCard>
│           │   │       └── <RantCard>...</RantCard>
│           │   │
│           │   └── <SearchPage>
│           │       ├── <SearchInput/>
│           │       └── <SearchResults>
│           │           ├── <RantCard>...</RantCard>
│           │           └── <RantCard>...</RantCard>
│           │
│           └── <Footer>
│               ├── <Link>About</Link>
│               ├── <Link>Privacy</Link>
│               └── <Link>Contact</Link>
│
├── <Modal>
│   ├── <LoginForm>
│   ├── <RegisterForm>
│   └── <EditProfileForm>
│
└── <Toast>
    ├── <NotificationMessage/>
    └── <CloseButton/>
```

---

## 🗄️ Database Relationships

```
┌─────────────┐
│   Users     │
├─────────────┤
│ id (PK)     │
│ username    │──┐
│ email       │  │
│ password    │  │
│ bio         │  │
│ avatar_url  │  │
│ created_at  │  │
└─────────────┘  │
                 │
                 │ (1 to Many)
                 │
                 ▼
┌─────────────────────┐       ┌─────────────────┐
│  Rants              │       │  Comments       │
├─────────────────────┤       ├─────────────────┤
│ id (PK)             │───────│ id (PK)         │
│ user_id (FK)   ────┤       │ rant_id (FK) ──┤
│ content             │       │ user_id (FK) ──┼─┐
│ is_anonymous        │       │ content         │ │
│ created_at          │       │ created_at      │ │
│ rant_of_day_date    │       └─────────────────┘ │
└────────┬────────────┘                           │
         │                                        │
         │                 ┌──────────────────────┘
         │                 │
         │ (1 to Many)     │
         │                 │
         ▼                 ▼
┌──────────────────────────────────┐
│       Reactions                  │
├──────────────────────────────────┤
│ id (PK)                          │
│ user_id (FK)  ──────────────┐   │
│ rant_id (FK)  (optional)    │   │
│ comment_id (FK) (optional)  │   │
│ reaction_type (enum)        │   │
│ created_at                  │   │
└──────────────────────────────────┘
                              ▲
                              │
                    ┌─────────┘
                    │ (Many to 1)
                    │
                    └── Users (user_id)

┌──────────────────────┐
│ RantOfDay            │
├──────────────────────┤
│ id (PK)              │
│ rant_id (FK)    ────┼─────► Rants (id)
│ date_selected        │
│ created_at           │
└──────────────────────┘
```

---

## 📋 Implementation Checklist

### Phase 1: Setup (Week 1)

- [ ] Create GitHub repository
- [ ] Initialize Next.js frontend
  - [ ] Setup TypeScript
  - [ ] Install Tailwind CSS
  - [ ] Install React Query
  - [ ] Create folder structure
- [ ] Initialize Express backend
  - [ ] Setup TypeScript
  - [ ] Install dependencies (pg, bcrypt, jwt, etc.)
  - [ ] Create folder structure
- [ ] Setup PostgreSQL database
  - [ ] Docker PostgreSQL container
  - [ ] Create database
- [ ] Create environment files
  - [ ] .env (backend)
  - [ ] .env.local (frontend)

### Phase 2: Database (Week 1)

- [ ] Create migrations
  - [ ] 001_users.sql
  - [ ] 002_rants.sql
  - [ ] 003_comments.sql
  - [ ] 004_reactions.sql
  - [ ] 005_rant_of_day.sql
- [ ] Run migrations
- [ ] Create seed data (optional)
- [ ] Test database connectivity

### Phase 3: Backend - Auth (Week 1-2)

- [ ] Auth Routes
  - [ ] POST /api/auth/register
  - [ ] POST /api/auth/login
  - [ ] POST /api/auth/logout
  - [ ] GET /api/auth/me
  - [ ] POST /api/auth/refresh
- [ ] Auth Controller
  - [ ] Register logic
  - [ ] Login logic
  - [ ] Token generation
- [ ] Auth Service
  - [ ] Password validation
  - [ ] User creation
  - [ ] Credential verification
- [ ] Auth Middleware
  - [ ] JWT verification
  - [ ] Request authentication
- [ ] User Model
  - [ ] findByEmail()
  - [ ] findByUsername()
  - [ ] create()

### Phase 4: Backend - Core Features (Week 2-3)

- [ ] Rant Routes & Controller
  - [ ] GET /api/rants
  - [ ] POST /api/rants
  - [ ] GET /api/rants/:id
  - [ ] PUT /api/rants/:id
  - [ ] DELETE /api/rants/:id
  - [ ] GET /api/rants/search
- [ ] Comment Routes & Controller
  - [ ] GET /api/comments?rant_id=
  - [ ] POST /api/comments
  - [ ] PUT /api/comments/:id
  - [ ] DELETE /api/comments/:id
- [ ] Reaction Routes & Controller
  - [ ] POST /api/reactions
  - [ ] DELETE /api/reactions/:id
  - [ ] GET /api/reactions/summary
- [ ] User Routes & Controller
  - [ ] GET /api/users/:id
  - [ ] PUT /api/users/:id
  - [ ] GET /api/users/:id/rants
  - [ ] GET /api/users/:id/stats
  - [ ] DELETE /api/users/:id

### Phase 5: Backend - Daily Feature (Week 3)

- [ ] Daily Routes & Controller
  - [ ] GET /api/daily
  - [ ] GET /api/daily/history
  - [ ] POST /api/daily (admin)
- [ ] Cron Job
  - [ ] node-cron setup
  - [ ] Daily selection logic
  - [ ] Score calculation algorithm
- [ ] RantOfDay Model
  - [ ] Database operations

### Phase 6: Frontend - Auth (Week 2)

- [ ] Pages
  - [ ] pages/login.tsx
  - [ ] pages/register.tsx
- [ ] Components
  - [ ] LoginForm
  - [ ] RegisterForm
  - [ ] AuthGuard (HOC)
- [ ] Context
  - [ ] AuthContext
  - [ ] AuthProvider
- [ ] Hooks
  - [ ] useAuth()
- [ ] Services
  - [ ] authService

### Phase 7: Frontend - Home & Feed (Week 2-3)

- [ ] Pages
  - [ ] pages/index.tsx (home/feed)
- [ ] Components
  - [ ] RantForm
  - [ ] RantCard
  - [ ] RantFeed
  - [ ] Pagination
- [ ] Services
  - [ ] rantsService
- [ ] Setup React Query

### Phase 8: Frontend - Rant Detail (Week 3)

- [ ] Pages
  - [ ] pages/rant/[id].tsx
- [ ] Components
  - [ ] RantDetail
  - [ ] CommentForm
  - [ ] CommentCard
  - [ ] CommentThread
  - [ ] ReactionButtons
- [ ] Services
  - [ ] commentService
  - [ ] reactionService

### Phase 9: Frontend - Profiles (Week 3-4)

- [ ] Pages
  - [ ] pages/profile/[username].tsx
- [ ] Components
  - [ ] ProfileHeader
  - [ ] ProfileStats
  - [ ] UserRants
  - [ ] EditProfileForm
- [ ] Services
  - [ ] userService

### Phase 10: Frontend - Daily Feature (Week 4)

- [ ] Pages
  - [ ] pages/daily/index.tsx
- [ ] Components
  - [ ] FeaturedRant
  - [ ] DailyHistory
- [ ] Setup caching strategy

### Phase 11: Frontend - Remaining (Week 4)

- [ ] Pages
  - [ ] pages/search.tsx
  - [ ] 404 & error pages
- [ ] Components
  - [ ] Navbar
  - [ ] Sidebar
  - [ ] Footer
  - [ ] Modal components
  - [ ] Toast notifications
  - [ ] Loading spinners
  - [ ] Error boundaries
- [ ] Styles
  - [ ] Global styles
  - [ ] Tailwind configuration
  - [ ] Theme support

### Phase 12: Testing (Week 5)

- [ ] Backend Tests
  - [ ] Auth service tests
  - [ ] Rant CRUD tests
  - [ ] Authorization tests
  - [ ] Route tests
- [ ] Frontend Tests
  - [ ] Component tests
  - [ ] Hook tests
  - [ ] Integration tests

### Phase 13: Optimization (Week 5)

- [ ] Performance
  - [ ] Code splitting
  - [ ] Image optimization
  - [ ] Database indexing
  - [ ] Caching strategy
- [ ] SEO
  - [ ] Meta tags
  - [ ] Open Graph
  - [ ] Structured data

### Phase 14: Deployment (Week 6)

- [ ] Backend
  - [ ] Create Railway account
  - [ ] Connect GitHub
  - [ ] Setup environment variables
  - [ ] Configure database
  - [ ] Deploy
- [ ] Frontend
  - [ ] Create Vercel account
  - [ ] Connect GitHub
  - [ ] Setup environment variables
  - [ ] Deploy
  - [ ] Configure domain
- [ ] Database
  - [ ] Setup backups
  - [ ] Monitor performance
  - [ ] Document recovery procedures

---

## 🎯 Testing Checklist

### Manual Testing

**Authentication Flow**
- [ ] Register new account
- [ ] Login with valid credentials
- [ ] Login with invalid credentials (error shown)
- [ ] Logout and verify redirect
- [ ] Persist login across page refresh

**Rant Management**
- [ ] Create rant with text
- [ ] Create rant with max length (300 chars)
- [ ] Try rant > 300 chars (error shown)
- [ ] Edit own rant
- [ ] Delete own rant
- [ ] Cannot edit/delete others' rants
- [ ] Anonymous rant posting
- [ ] Rant appears in feed immediately

**Comments**
- [ ] View comments on rant
- [ ] Add comment to rant
- [ ] Edit own comment
- [ ] Delete own comment
- [ ] Cannot edit/delete others' comments
- [ ] Comments count updates

**Reactions**
- [ ] Add reaction to rant
- [ ] Add multiple reaction types
- [ ] Remove reaction
- [ ] Reaction count updates
- [ ] Add reaction to comment

**Profiles**
- [ ] View own profile
- [ ] View other user profiles
- [ ] Edit profile (name, bio, avatar)
- [ ] Profile stats accurate
- [ ] User rants displayed

**Daily Feature**
- [ ] Current rant of the day displays
- [ ] History shows past 7 days
- [ ] Clicking rant goes to detail page

**Search**
- [ ] Search finds rants by keyword
- [ ] Search results paginate
- [ ] Empty search handled gracefully

**Responsive Design**
- [ ] Mobile (375px width)
- [ ] Tablet (768px width)
- [ ] Desktop (1920px width)
- [ ] Touch interactions work

---

## 🚀 Performance Checklist

### Frontend Performance
- [ ] Lighthouse score > 90
- [ ] Time to Interactive < 3s
- [ ] First Contentful Paint < 1s
- [ ] Bundle size < 100KB (gzipped)
- [ ] Images optimized
- [ ] Code splitting implemented
- [ ] Lazy loading for modals/heavy components

### Backend Performance
- [ ] API response time < 200ms
- [ ] Database queries < 50ms
- [ ] Connection pooling configured
- [ ] Indexes created for frequently queried columns
- [ ] Rate limiting configured
- [ ] Pagination working

### Database Performance
- [ ] Queries optimized
- [ ] Indexes on:
  - [ ] users.email
  - [ ] users.username
  - [ ] rants.user_id
  - [ ] rants.created_at
  - [ ] comments.rant_id
  - [ ] reactions.user_id
- [ ] Soft deletes not slowing queries
- [ ] Archive old data (if needed)

---

## 🔐 Security Checklist

- [ ] Passwords hashed with bcrypt
- [ ] JWT tokens signed with strong secret
- [ ] CORS configured correctly
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS protection (React auto-escapes)
- [ ] CSRF token (if applicable)
- [ ] Rate limiting enabled
- [ ] Input validation on all endpoints
- [ ] Helmet.js enabled for headers
- [ ] HTTPS enforced in production
- [ ] Environment variables not in code
- [ ] Secrets stored securely
- [ ] Error messages don't leak information

---

## 📈 Monitoring & Logging

- [ ] Backend logs all requests
- [ ] Error logging to Sentry
- [ ] Database query logging
- [ ] Performance metrics tracked
- [ ] Health check endpoint
- [ ] Uptime monitoring
- [ ] Database backups tested
- [ ] Recovery procedures documented

---

## 🎓 Documentation

- [ ] README.md complete
- [ ] Setup instructions clear
- [ ] API endpoints documented
- [ ] Component documentation
- [ ] Database schema documented
- [ ] Deployment guide written
- [ ] Troubleshooting guide created
- [ ] Contributing guidelines

---

**Use this checklist to track progress during implementation!**
