# GoRant - Supportive Social Media Platform

A full-stack social media application where users share short rants and receive supportive comments from a caring community.

## 🚀 Quick Links

**Architecture & Design:**
- [Complete Architecture Overview](ARCHITECTURE.md) - Full system design with diagrams
- [Architecture Summary & Reference](ARCHITECTURE_SUMMARY.md) - Quick reference tables and matrices
- [Frontend Architecture](FRONTEND_ARCHITECTURE.md) - React components, state management, hooks
- [Backend Architecture](BACKEND_ARCHITECTURE.md) - Express API, controllers, services, models
- [Database Schema & Migrations](DATABASE.md) - PostgreSQL tables and migrations
- [API Specification](API_SPECIFICATION.md) - Complete endpoint documentation
- [Quick Start Guide](QUICKSTART.md) - Setup, development, and deployment instructions

---

## 📋 Project Overview

### Concept
GoRant lets people post short rants about their lives and receive supportive comments from a caring community. Features include:

- **User Accounts** - Sign up, login, manage profiles
- **Anonymous Posting** - Post rants anonymously for privacy
- **Rant Posts** - Share 300-character rants
- **Comments & Reactions** - Supportive community engagement
- **Rant of the Day** - Daily featured rant selection
- **Supportive Community** - Foster positive interactions

### Tech Stack

**Frontend:**
- Next.js 14 + React
- TypeScript
- Tailwind CSS
- React Query + Context API
- Axios

**Backend:**
- Node.js + Express
- PostgreSQL
- JWT Authentication
- bcrypt Password Hashing

**Deployment:**
- Vercel (Frontend)
- Railway (Backend & Database)
- GitHub Actions (CI/CD)

---

## 🏗️ Architecture Overview

### Three-Tier Architecture

```
┌─────────────────────────────────────────┐
│     Frontend (Next.js + React)          │
│  • Pages, Components, State Management  │
└────────────────┬────────────────────────┘
                 │ REST API (JSON)
┌────────────────┴────────────────────────┐
│    Backend (Node.js + Express)          │
│ • Routes, Controllers, Services         │
└────────────────┬────────────────────────┘
                 │ SQL
┌────────────────┴────────────────────────┐
│    Database (PostgreSQL)                │
│  • 5 Tables, Normalized Schema          │
└─────────────────────────────────────────┘
```

### Key Statistics

- **API Endpoints**: 25+
- **Database Tables**: 5
- **React Components**: 20+
- **TypeScript Files**: 50+
- **Lines of Documentation**: 3000+

---

## 📁 Project Structure

```
GoRant/
├── frontend/                    # Next.js React application
│   ├── src/pages/              # Next.js pages
│   ├── src/components/         # React components
│   ├── src/services/           # API service layer
│   ├── src/context/            # Context providers
│   ├── src/hooks/              # Custom hooks
│   └── src/styles/             # Tailwind & global styles
│
├── backend/                     # Express Node.js server
│   ├── src/routes/             # API route definitions
│   ├── src/controllers/        # Request handlers
│   ├── src/services/           # Business logic
│   ├── src/models/             # Database queries
│   ├── src/middleware/         # Express middleware
│   ├── migrations/             # Database migrations
│   └── src/config/             # Configuration files
│
├── ARCHITECTURE.md             # Complete architecture guide
├── FRONTEND_ARCHITECTURE.md    # Frontend detailed guide
├── BACKEND_ARCHITECTURE.md     # Backend detailed guide
├── DATABASE.md                 # Database schema & migrations
├── API_SPECIFICATION.md        # API endpoint documentation
├── QUICKSTART.md              # Setup & deployment guide
└── ARCHITECTURE_SUMMARY.md     # Quick reference tables
```

---

## 🔑 Key Features

### 1. User Authentication
- **Registration** - Create new account with email validation
- **Login** - Secure JWT-based authentication
- **Profiles** - Customize profile with bio and avatar
- **Privacy** - Anonymous post option for user privacy

### 2. Rant Management
- **Create** - Post rants (max 300 characters)
- **Read** - Browse rant feed with pagination
- **Update** - Edit own rants
- **Delete** - Remove rants with soft deletes
- **Search** - Full-text search across rants

### 3. Community Interaction
- **Comments** - Add supportive comments to rants
- **Reactions** - React with supportive emojis
  - ❤️ Supportive
  - 💡 Helpful
  - 😂 Funny
  - ✨ Inspiring

### 4. Daily Feature
- **Rant of the Day** - Automatically selected daily
- **Selection Algorithm** - Based on engagement metrics
- **History** - View past rants of the day
- **Cron Job** - Automated selection at midnight

### 5. User Experience
- **Feed** - Chronological or trending rants
- **User Profiles** - View stats and rants
- **Responsive Design** - Mobile & desktop optimized
- **Dark Mode** - Theme toggle support

---

## 🗄️ Database Schema

### 5 Core Tables

```sql
Users (id, username, email, password_hash, bio, avatar_url)
  ↓ 1-to-Many
Rants (id, user_id, content, is_anonymous, created_at)
  ├─ 1-to-Many → Comments (id, rant_id, user_id, content)
  └─ 1-to-Many → Reactions (id, user_id, rant_id, comment_id, type)

RantOfDay (id, rant_id, date_selected)
```

### Key Features
- **Soft Deletes** - Preserve data with `deleted_at` timestamp
- **Timestamps** - Track creation and updates
- **Indexes** - Optimized queries on frequent columns
- **Constraints** - Foreign keys and unique constraints
- **Normalization** - 3NF database design

---

## 🔌 API Overview

### 25+ REST Endpoints

**Auth (5)**: Register, Login, Logout, Get Current User, Refresh Token

**Rants (6)**: Get Feed, Get One, Create, Update, Delete, Search

**Comments (4)**: Get Comments, Create, Update, Delete

**Reactions (3)**: Add, Remove, Get Summary

**Users (5)**: Get Profile, Update Profile, Get Rants, Get Stats, Delete

**Daily (2)**: Get Current, Get History

### Response Format
```json
{
  "success": true,
  "data": { /* response data */ },
  "pagination": { "page": 1, "limit": 20, "total": 100 }
}
```

### Error Format
```json
{
  "success": false,
  "error": "Error message",
  "code": "ERROR_CODE"
}
```

---

## 🧩 Components

### Frontend Components (20+)

**Authentication**:
- LoginForm, RegisterForm, AuthGuard, LogoutButton

**Rants**:
- RantCard, RantForm, RantFeed, RantDetail, DeleteRantButton

**Comments**:
- CommentCard, CommentForm, CommentThread

**Reactions**:
- ReactionButtons, ReactionCounter

**Profiles**:
- ProfileHeader, ProfileStats, UserRants, EditProfileForm

**Navigation**:
- Navbar, Sidebar, Header, Footer, NavLink

**Common**:
- Button, Input, Modal, Toast, Spinner, Avatar, Badge

---

## 🔐 Security Features

- **Password Hashing** - bcrypt with 10 salt rounds
- **JWT Authentication** - Secure token-based auth
- **CORS Protection** - Whitelist allowed origins
- **Rate Limiting** - 30 req/min for write operations
- **Input Validation** - Server-side validation on all endpoints
- **SQL Injection Prevention** - Parameterized queries
- **HTTPS/TLS** - Encrypted data in transit
- **Helmet.js** - Security HTTP header protection
- **Soft Deletes** - Data recovery capability

---

## 🚀 Getting Started

### Prerequisites
- Node.js 18+
- PostgreSQL 13+
- npm or yarn

### Quick Setup (5 minutes)

```bash
# Clone repository
git clone https://github.com/yourusername/gorant.git
cd gorant

# Frontend setup
cd frontend
npm install
cat > .env.local << 'EOF'
NEXT_PUBLIC_API_URL=http://localhost:3001/api
EOF
npm run dev

# Backend setup (new terminal)
cd backend
npm install
cat > .env << 'EOF'
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/gorant
JWT_SECRET=your-secret-key
EOF
npm run migrate
npm run dev

# Database setup (new terminal)
docker run --name gorant-db -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:15

# Visit http://localhost:3000
```

See [QUICKSTART.md](QUICKSTART.md) for detailed setup instructions.

---

## 📚 Documentation Files

| File | Purpose | Length |
|------|---------|--------|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Complete system architecture with all details | 600+ lines |
| [ARCHITECTURE_SUMMARY.md](ARCHITECTURE_SUMMARY.md) | Quick reference tables and diagrams | 400+ lines |
| [FRONTEND_ARCHITECTURE.md](FRONTEND_ARCHITECTURE.md) | React components, hooks, state management | 500+ lines |
| [BACKEND_ARCHITECTURE.md](BACKEND_ARCHITECTURE.md) | Express setup, controllers, services, models | 600+ lines |
| [DATABASE.md](DATABASE.md) | Schema, migrations, setup instructions | 200+ lines |
| [API_SPECIFICATION.md](API_SPECIFICATION.md) | Complete API endpoint documentation | 400+ lines |
| [QUICKSTART.md](QUICKSTART.md) | Setup, development, deployment guide | 400+ lines |

**Total Documentation**: 3000+ lines of comprehensive guides

---

## 🔄 Development Workflow

```bash
# 1. Feature Branch
git checkout -b feature/rant-search

# 2. Development
npm run dev          # Start dev servers

# 3. Testing
npm run test         # Run tests

# 4. Commit & Push
git commit -m "Add rant search"
git push origin feature/rant-search

# 5. Deploy
# Vercel & Railway auto-deploy from main branch
```

---

## 📊 Performance Targets

### Frontend
- **Time to Interactive**: < 3 seconds
- **First Contentful Paint**: < 1 second
- **Bundle Size**: < 100KB (gzipped)

### Backend
- **API Response Time**: < 200ms
- **Database Query Time**: < 50ms (with indexes)
- **Concurrent Users**: 1000+

---

## 🌐 Deployment

### Frontend (Vercel)
```bash
# Auto-deploys on push to main
# Domain: gorant.vercel.app
```

### Backend (Railway)
```bash
# Auto-deploys on push to main
# Domain: api.gorant.com
```

### Database (Railway PostgreSQL)
```bash
# PostgreSQL on Railway
# Automatic daily backups
# High availability
```

See [QUICKSTART.md](QUICKSTART.md) for detailed deployment instructions.

---

## 🛣️ Roadmap

### MVP (v1.0) - Current
- [x] User authentication
- [x] Rant CRUD
- [x] Comments
- [x] Reactions
- [x] Rant of the Day

### v1.1 (Planned)
- [ ] Notifications
- [ ] User following/followers
- [ ] Trending rants
- [ ] User leaderboard
- [ ] Advanced search

### v2.0 (Future)
- [ ] Direct messaging
- [ ] Rant categories/tags
- [ ] Rant collections
- [ ] User badges/achievements
- [ ] Content moderation
- [ ] Admin dashboard

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

See requirements in [ARCHITECTURE.md](ARCHITECTURE.md) for code standards.

---

## 📝 License

This project is licensed under the MIT License - see LICENSE file for details.

---

## 👥 Support

- **Questions?** Check the documentation files above
- **Issues?** See troubleshooting section in [QUICKSTART.md](QUICKSTART.md)
- **Bugs?** Create a GitHub issue
- **Ideas?** Start a discussion

---

## 🎯 Key Metrics

- **Code Quality**: TypeScript, ESLint, Prettier
- **Testing**: Unit & Integration tests
- **Security**: OWASP compliance
- **Performance**: Optimized database queries, caching
- **Scalability**: Stateless API, database replication ready
- **Monitoring**: Error tracking with Sentry, logs with Winston

---

**Status**: ✅ Production Ready

**Last Updated**: March 2026

**Version**: 1.0.0
GoRant is a Social Media Website, where you can vent about your life, to other people. If you don't want to be noticed, you can enable "Anonymous Mode" when posting a rant.
