# GoRant Backend API

The backend API for the GoRant social media platform, built with Node.js, Express, and PostgreSQL.

## Features

- **RESTful API** for rant and comment management
- **Anonymous posting** with consistent aliases within threads
- **Rant of the Day** algorithm for featured content
- **JWT authentication** with optional anonymous access
- **PostgreSQL database** with advanced features
- **TypeScript** for type safety
- **Comprehensive error handling** and logging

## Tech Stack

- **Runtime**: Node.js 18+
- **Framework**: Express.js
- **Database**: PostgreSQL 12+
- **Language**: TypeScript
- **Authentication**: JWT tokens
- **Security**: Helmet, CORS, input validation

## Quick Start

### Prerequisites

- Node.js 18 or higher
- PostgreSQL 12 or higher
- npm or yarn

### Installation

1. **Clone and navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Set up environment variables:**
   ```bash
   cp .env.example .env
   # Edit .env with your database credentials
   ```

4. **Set up the database:**
   - Create a PostgreSQL database named `gorant`
   - Run the database migrations from the `database/` directory
   - Run the seed data if needed

5. **Start the development server:**
   ```bash
   npm run dev
   ```

The API will be available at `http://localhost:3001`

## API Endpoints

### Rants

- `GET /api/rants` - Get all rants (paginated)
- `GET /api/rants/search?q=query` - Search rants
- `GET /api/rants/:id` - Get rant by ID
- `POST /api/rants` - Create a new rant
- `PUT /api/rants/:id` - Update rant (owner only)
- `DELETE /api/rants/:id` - Delete rant (owner only)

### Comments

- `GET /api/rants/:rantId/comments` - Get comments for a rant
- `POST /api/rants/:rantId/comments` - Create a comment
- `PUT /api/rants/:rantId/comments/:id` - Update comment (owner only)
- `DELETE /api/rants/:rantId/comments/:id` - Delete comment (owner only)

### Daily Features

- `GET /api/daily/rant-of-the-day` - Get today's featured rant
- `GET /api/daily/stats` - Get daily statistics

### Health Check

- `GET /health` - API health status

## Authentication

The API supports both authenticated and anonymous posting:

- **Authenticated requests**: Include `Authorization: Bearer <jwt-token>` header
- **Anonymous posting**: Omit the authorization header (for rants/comments)

For operations requiring ownership (update/delete), authentication is mandatory.

## Database Schema

The database includes the following main tables:

- `users` - User accounts
- `rants` - Rant posts with anonymous alias support
- `comments` - Comments with thread-consistent aliases
- `reactions` - User reactions (likes, etc.)
- `daily_rants` - Featured rants tracking

See the `database/` directory for complete schema and migration files.

## Development

### Available Scripts

- `npm run dev` - Start development server with hot reload
- `npm run build` - Build for production
- `npm start` - Start production server
- `npm test` - Run tests
- `npm run lint` - Run ESLint
- `npm run lint:fix` - Fix ESLint issues

### Project Structure

```
backend/
├── src/
│   ├── config/          # Database and app configuration
│   ├── controllers/     # Route handlers
│   ├── middleware/      # Express middleware
│   ├── routes/          # API route definitions
│   ├── services/        # Business logic
│   ├── types/           # TypeScript type definitions
│   └── utils/           # Utility functions
├── database/            # Database schema and migrations
├── dist/                # Compiled JavaScript (generated)
├── package.json
├── tsconfig.json
└── .env.example
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PORT` | Server port | `3001` |
| `NODE_ENV` | Environment | `development` |
| `FRONTEND_URL` | Frontend URL for CORS | `http://localhost:3000` |
| `DB_HOST` | Database host | `localhost` |
| `DB_PORT` | Database port | `5432` |
| `DB_NAME` | Database name | `gorant` |
| `DB_USER` | Database user | `gorant_app` |
| `DB_PASSWORD` | Database password | `password` |
| `JWT_SECRET` | JWT signing secret | (required) |
| `JWT_EXPIRES_IN` | JWT expiration time | `7d` |

## Error Handling

The API uses consistent error responses:

```json
{
  "success": false,
  "message": "Error description",
  "error": "ERROR_CODE"
}
```

Common error codes:
- `VALIDATION_ERROR` - Invalid input data
- `AUTH_REQUIRED` - Authentication required
- `NOT_FOUND` - Resource not found
- `INTERNAL_ERROR` - Server error

## Contributing

1. Follow the existing code style
2. Add tests for new features
3. Update documentation as needed
4. Ensure all tests pass before submitting PRs

## License

MIT License - see LICENSE file for details.