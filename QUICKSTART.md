# GoRant - Quick Start & Implementation Guide

Complete guide to implementing and deploying the GoRant application.

---

## Overview

GoRant is a supportive social media platform where users share short rants and receive supportive community comments. The architecture uses:

- **Frontend**: Next.js + React + Tailwind CSS
- **Backend**: Node.js + Express + TypeScript
- **Database**: PostgreSQL
- **Deployment**: Vercel (frontend) + Railway/Heroku (backend)

---

## Project Setup

### 1. Initialize Frontend (Next.js)

```bash
# Create Next.js project
npx create-next-app@latest frontend --typescript --tailwind --app

cd frontend

# Install additional dependencies
npm install axios zustand react-query next-auth

# Create .env.local
cat > .env.local << 'EOF'
NEXT_PUBLIC_API_URL=http://localhost:3001/api
NEXT_PUBLIC_APP_URL=http://localhost:3000
EOF

# Start development server
npm run dev
# Available at http://localhost:3000
```

### 2. Initialize Backend (Node.js + Express)

```bash
# Create backend directory
mkdir backend && cd backend

# Initialize npm project
npm init -y

# Install dependencies
npm install express pg bcrypt jsonwebtoken cors helmet dotenv node-cron express-rate-limit

# Install dev dependencies
npm install --save-dev typescript @types/node @types/express @types/bcrypt ts-node

# Initialize TypeScript
npx tsc --init

# Create source directory structure
mkdir -p src/{config,models,routes,controllers,services,middleware,utils,types}

# Create .env file
cat > .env << 'EOF'
NODE_ENV=development
PORT=3001

DB_USER=postgres
DB_PASSWORD=postgres
DB_HOST=localhost
DB_PORT=5432
DB_NAME=gorant

JWT_SECRET=your-development-secret-key-change-in-production
JWT_EXPIRY=7d
REFRESH_TOKEN_EXPIRY=30d

CORS_ORIGIN=http://localhost:3000,http://localhost:3001
LOG_LEVEL=debug
EOF

# Start development server
npm run dev
# Available at http://localhost:3001
```

### 3. Set Up PostgreSQL Database

```bash
# Use Docker (recommended)
docker run --name gorant-db \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=gorant \
  -p 5432:5432 \
  -d postgres:15-alpine

# Or install PostgreSQL locally and create database
createdb -U postgres gorant

# Run migrations
cd backend
npm run migrate
```

---

## File Structure Summary

```
GoRant/
├── frontend/                      # Next.js + React + Tailwind
│   ├── src/
│   │   ├── pages/                # Pages & API routes
│   │   ├── components/           # React components
│   │   ├── services/             # API client services
│   │   ├── context/              # State management
│   │   ├── hooks/                # Custom React hooks
│   │   └── styles/               # Global & component styles
│   ├── public/                   # Static assets
│   ├── .env.local                # Environment variables
│   └── package.json
│
├── backend/                       # Node.js + Express + PostgreSQL
│   ├── src/
│   │   ├── index.ts              # Server entry point
│   │   ├── config/               # Configuration files
│   │   ├── models/               # Database models
│   │   ├── routes/               # API routes
│   │   ├── controllers/          # Request handlers
│   │   ├── services/             # Business logic
│   │   ├── middleware/           # Express middleware
│   │   ├── utils/                # Utility functions
│   │   └── types/                # TypeScript interfaces
│   ├── migrations/               # Database migrations
│   ├── seeds/                    # Sample data
│   ├── .env                      # Environment variables
│   └── package.json
│
└── docker-compose.yml            # Docker services configuration
```

---

## Development Workflow

### Start All Services

```bash
# Terminal 1: PostgreSQL
docker run --name gorant-db \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=gorant \
  -p 5432:5432 \
  postgres:15-alpine

# Terminal 2: Backend
cd backend
npm install
npm run dev

# Terminal 3: Frontend
cd frontend
npm install
npm run dev

# Application ready:
# Frontend: http://localhost:3000
# Backend: http://localhost:3001
# API Docs: http://localhost:3001/api/docs (if Swagger enabled)
```

### Database Migrations

```bash
cd backend

# Create tables
psql -U postgres -d gorant -f migrations/001_create_users.sql
psql -U postgres -d gorant -f migrations/002_create_rants.sql
psql -U postgres -d gorant -f migrations/003_create_comments.sql
psql -U postgres -d gorant -f migrations/004_create_reactions.sql
psql -U postgres -d gorant -f migrations/005_create_rant_of_day.sql

# Or use migration script
npm run migrate

# Seed sample data (optional)
npm run seed
```

---

## API Endpoints Reference

### Authentication
```
POST   /api/auth/register          Register user
POST   /api/auth/login             Login user
POST   /api/auth/logout            Logout user
GET    /api/auth/me                Get current user
```

### Rants
```
GET    /api/rants                  Get rant feed (paginated)
GET    /api/rants/:id              Get single rant with comments
POST   /api/rants                  Create new rant (auth required)
PUT    /api/rants/:id              Update rant (auth required)
DELETE /api/rants/:id              Delete rant (auth required)
GET    /api/rants/search?q=        Search rants
```

### Comments
```
GET    /api/comments?rant_id=      Get comments for a rant
POST   /api/comments               Create comment (auth required)
PUT    /api/comments/:id           Update comment (auth required)
DELETE /api/comments/:id           Delete comment (auth required)
```

### Reactions
```
POST   /api/reactions              Add reaction (auth required)
DELETE /api/reactions/:id          Remove reaction (auth required)
GET    /api/reactions/summary      Get reaction summary
```

### Users & Profiles
```
GET    /api/users/:id              Get user profile
GET    /api/users/:id/rants        Get user's rants
PUT    /api/users/:id              Update profile (auth required)
GET    /api/users/:id/stats        Get user statistics
```

### Daily Feature
```
GET    /api/daily                  Get current rant of the day
GET    /api/daily/history          Get past rants of the day
```

---

## Component Implementation Checklist

### Authentication Components
- [ ] LoginForm
- [ ] RegisterForm
- [ ] AuthGuard (protected routes)
- [ ] Logout button

### Rant Components
- [ ] RantCard (feed item)
- [ ] RantForm (create/edit)
- [ ] RantFeed (list with pagination)
- [ ] RantDetail (full view)

### Comment Components
- [ ] CommentCard
- [ ] CommentForm
- [ ] CommentThread

### Reaction Components
- [ ] ReactionButtons
- [ ] ReactionCounter

### Profile Components
- [ ] ProfileHeader
- [ ] ProfileStats
- [ ] UserRants
- [ ] EditProfileForm

### Navigation/Layout
- [ ] Navbar
- [ ] Sidebar
- [ ] Header
- [ ] Footer
- [ ] Layout wrapper

### Common Components
- [ ] Button
- [ ] Input
- [ ] Modal
- [ ] Toast notifications
- [ ] Loading spinner
- [ ] Error boundary

---

## Testing Strategy

### Frontend Testing

```bash
cd frontend

# Install testing dependencies
npm install --save-dev @testing-library/react @testing-library/jest-dom vitest

# Run tests
npm run test

# Test coverage
npm run test:coverage
```

**Test Priority**:
1. Authentication flows (login, register, logout)
2. Rant creation and display
3. Comments and reactions
4. Profile page
5. Navigation and routing

### Backend Testing

```bash
cd backend

# Install testing dependencies
npm install --save-dev jest @types/jest ts-jest supertest @types/supertest

# Run tests
npm run test

# Test coverage
npm run test:coverage
```

**Test Priority**:
1. Authentication service
2. Rant CRUD operations
3. Authorization checks
4. Database integrity
5. Error handling

---

## Deployment Guide

### Deploy Frontend to Vercel

```bash
# 1. Push to GitHub
git push origin main

# 2. Connect to Vercel
# Visit https://vercel.com/new
# Select your GitHub repository
# Configure environment variables:
#   NEXT_PUBLIC_API_URL = https://api.gorant.com/api

# 3. Deploy
# Vercel auto-deploys on push to main
```

**Environment Variables for Vercel:**
```
NEXT_PUBLIC_API_URL=https://api.gorant.com/api
NEXT_PUBLIC_APP_URL=https://gorant.vercel.app
```

### Deploy Backend to Railway

```bash
# 1. Create Railway account (https://railway.app)

# 2. Connect GitHub repository
# Select go-rant backend repository

# 3. Configure environment variables in Railway dashboard:
#   NODE_ENV=production
#   PORT=3001
#   DB_USER=postgres
#   DB_PASSWORD=(Railway-generated)
#   DB_HOST=(Railway PostgreSQL host)
#   DB_PORT=5432
#   DB_NAME=gorant
#   JWT_SECRET=(Generate secure random string)
#   CORS_ORIGIN=https://gorant.vercel.app
#   LOG_LEVEL=info

# 4. Railway auto-deploys on push to main
```

### Set Up PostgreSQL Database

**Option 1: Railway Database**
```
1. Add PostgreSQL plugin in Railway dashboard
2. Use auto-generated credentials
3. Run migrations: npm run migrate
```

**Option 2: Railway Database with Backup**
```bash
# Automatic daily backups enabled in Railway dashboard
# Restore from dashboard if needed
```

**Option 3: AWS RDS**
```
1. Create RDS PostgreSQL instance
2. Set security group rules
3. Update CONNECTION_URL environment variable
4. Run migrations
```

### Domain Configuration

```
Frontend domain: gorant.vercel.app
Backend domain: api.gorant.com

Update CORS in backend:
CORS_ORIGIN=https://gorant.vercel.app,https://www.gorant.com
```

---

## Performance Optimization

### Frontend Optimizations

```typescript
// 1. Code splitting with dynamic imports
import dynamic from 'next/dynamic';
const HeavyComponent = dynamic(() => import('@/components/Heavy'));

// 2. Image optimization
import Image from 'next/image';

// 3. React Query caching
const { data, isLoading } = useQuery(['rants'], fetchRants, {
  staleTime: 5 * 60 * 1000, // 5 minutes
  cacheTime: 10 * 60 * 1000, // 10 minutes
});

// 4. Memoization
export default memo(RantCard);

// 5. Infinite scroll instead of pagination
const { data, hasNextPage, fetchNextPage } = useInfiniteQuery([...]);
```

### Backend Optimizations

```typescript
// 1. Database indexing (done in migrations)
CREATE INDEX idx_rants_created_at ON rants(created_at DESC);

// 2. Query optimization
SELECT r.*, u.username, u.display_name
FROM rants r
JOIN users u ON r.user_id = u.id
WHERE r.deleted_at IS NULL
LIMIT 20 OFFSET 0;

// 3. Caching strategy
// - Cache Rant of the Day (daily)
// - Cache user profiles (1 hour)
// - No cache on real-time feeds

// 4. Rate limiting
// - 30 requests/minute for write operations
// - 100 requests/minute for read operations

// 5. Soft deletes
// Instead of DELETE, use UPDATE with deleted_at timestamp
```

---

## Monitoring & Logging

### Frontend Monitoring

```typescript
// Track errors in production
import * as Sentry from "@sentry/nextjs";

Sentry.init({
  dsn: "your-sentry-dsn",
  environment: process.env.NODE_ENV,
});

// Track analytics
import { Analytics } from '@vercel/analytics/react';
export default function App() {
  return (
    <>
      <YourApp />
      <Analytics />
    </>
  );
}
```

### Backend Monitoring

```typescript
// Log all requests
app.use((req, res, next) => {
  console.log(`${req.method} ${req.path}`);
  next();
});

// Error logging
app.use(Sentry.Handlers.errorHandler());

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK' });
});
```

---

## Security Checklist

- [ ] Use HTTPS in production
- [ ] Implement CORS properly
- [ ] Use environment variables for secrets
- [ ] Hash passwords with bcrypt
- [ ] Use JWT with secure expiration
- [ ] Validate all user inputs
- [ ] Implement rate limiting
- [ ] Use helmet for security headers
- [ ] Sanitize database queries (use parameterized queries)
- [ ] Keep dependencies updated
- [ ] Implement CSRF protection if needed
- [ ] Use HTTP-only cookies for tokens
- [ ] Implement proper authorization checks
- [ ] Log security events
- [ ] Use secrets management (AWS Secrets Manager, etc.)

---

## Troubleshooting

### Database Connection Issues

```bash
# Check PostgreSQL is running
docker ps | grep gorant-db

# Connect to database
psql -U postgres -h localhost -d gorant

# Check tables
\dt

# Reset database
dropdb -U postgres gorant
createdb -U postgres gorant
npm run migrate
```

### Frontend API Connection

```typescript
// Check backend is running
curl http://localhost:3001/health

// Check CORS configuration
// Error: "No 'Access-Control-Allow-Origin' header"
// Solution: Verify CORS_ORIGIN in backend .env

// Check API endpoint in frontend
// Error: "404 Not Found"
// Solution: Verify NEXT_PUBLIC_API_URL in frontend .env.local
```

### JWT Token Issues

```typescript
// "Invalid token" error
// Solution: Check JWT_SECRET is same in backend

// "Token expired"
// Solution: Implement refresh token mechanism

// "Unauthorized"
// Solution: Ensure token is sent in Authorization header: Bearer <token>
```

### Build Issues

```bash
# Frontend build error
cd frontend
npm run build

# Backend TypeScript error
cd backend
npm run build

# Clear cache and rebuild
rm -rf dist
npm run build
```

---

## Next Steps

### Phase 1: MVP (Week 1-2)
- [ ] Setup database and migrations
- [ ] Implement authentication (register, login)
- [ ] Create rant CRUD operations
- [ ] Build basic UI components
- [ ] Deploy frontend to Vercel
- [ ] Deploy backend to Railway

### Phase 2: Core Features (Week 3-4)
- [ ] Implement comments
- [ ] Implement reactions
- [ ] Add user profiles
- [ ] Build rant feed with pagination
- [ ] Add search functionality

### Phase 3: Rant of the Day (Week 5)
- [ ] Implement daily rant selection
- [ ] Build daily rant page
- [ ] Add cron job for selection
- [ ] Display rant history

### Phase 4: Polish & Optimization (Week 6)
- [ ] Performance optimization
- [ ] Error handling improvements
- [ ] Loading states
- [ ] Mobile responsiveness
- [ ] Testing (unit & E2E)

### Phase 5: Community Features (Future)
- [ ] Notifications
- [ ] Follow users
- [ ] Trending rants
- [ ] Rant categories/tags
- [ ] User rankings
- [ ] Moderation system

---

## Key Technologies & Libraries

### Frontend
- **Next.js**: Full-stack React framework
- **React**: UI library
- **Tailwind CSS**: Utility-first CSS
- **TypeScript**: Type safety
- **React Query**: Data fetching & caching
- **Axios**: HTTP client
- **Zustand or Context API**: State management

### Backend
- **Express.js**: Web framework
- **PostgreSQL**: Relational database
- **pg**: PostgreSQL client
- **bcrypt**: Password hashing
- **jsonwebtoken**: JWT authentication
- **TypeScript**: Type safety
- **cors**: Cross-origin resource sharing
- **helmet**: Security headers
- **node-cron**: Scheduled tasks

### DevOps & Deployment
- **Docker**: Containerization
- **Git/GitHub**: Version control
- **Vercel**: Frontend hosting
- **Railway**: Backend hosting
- **GitHub Actions**: CI/CD

---

## Resources

- [Next.js Documentation](https://nextjs.org/docs)
- [Express.js Guide](https://expressjs.com/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)
- [Tailwind CSS Documentation](https://tailwindcss.com/docs)
- [Railway Deploy Docs](https://docs.railway.app/)
- [Vercel Documentation](https://vercel.com/docs)

---

## Support & Contributing

For issues, questions, or contributions:
1. Create a GitHub issue
2. Fork and submit pull requests
3. Follow the existing code style
4. Add tests for new features
5. Update documentation

---

**Last Updated**: March 2026
**Version**: 1.0.0
