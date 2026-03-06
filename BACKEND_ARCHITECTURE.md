# Backend Architecture - GoRant

Detailed guide for Node.js/Express backend implementation, database layer, and API structure.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│              Incoming HTTP Request                  │
├─────────────────────────────────────────────────────┤
│                                                      │
│  ↓ MIDDLEWARE STACK ↓                              │
│  1. CORS                                            │
│  2. Body Parser (JSON)                              │
│  3. Rate Limiter                                    │
│  4. Request Logger                                  │
│  5. Auth Token Verification (if protected route)  │
│  6. Validation                                      │
│                                                      │
│  ↓ ROUTING LAYER ↓                                 │
│  routes/ → Matches URL pattern                     │
│                                                      │
│  ↓ CONTROLLER LAYER ↓                              │
│  controllers/ → Handles business logic             │
│                                                      │
│  ↓ SERVICE LAYER ↓                                 │
│  services/ → Pure business logic                   │
│                                                      │
│  ↓ DATA ACCESS LAYER ↓                             │
│  models/ → Database queries                        │
│                                                      │
│  ↓ DATABASE ↓                                      │
│  PostgreSQL → Persistent storage                   │
│                                                      │
│  ↓ RESPONSE ↓                                      │
│  JSON response → Back to client                    │
│                                                      │
└─────────────────────────────────────────────────────┘
```

---

## Project Structure Details

### Index/Entry Point (src/index.ts)
```typescript
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import { config } from './config/env';
import { connectDatabase } from './config/database';
import { errorHandler } from './middleware/errorHandler';
import { requestLogger } from './middleware/requestLogger';
import { rateLimiter } from './middleware/rateLimiting';

// Route imports
import authRoutes from './routes/auth';
import userRoutes from './routes/users';
import rantRoutes from './routes/rants';
import commentRoutes from './routes/comments';
import reactionRoutes from './routes/reactions';
import dailyRoutes from './routes/daily';

const app = express();

// Connect to database
connectDatabase();

// Security middleware
app.use(helmet());
app.use(cors(config.cors));

// Body parsing
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Logging
app.use(requestLogger);

// Rate limiting
app.use(rateLimiter);

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/rants', rantRoutes);
app.use('/api/comments', commentRoutes);
app.use('/api/reactions', reactionRoutes);
app.use('/api/daily', dailyRoutes);

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Route not found' });
});

// Error handling middleware (must be last)
app.use(errorHandler);

// Start server
const PORT = config.port || 3001;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

---

## Config Directory

### Database Configuration (src/config/database.ts)
```typescript
import { Pool } from 'pg';
import { config } from './env';

export const pool = new Pool({
  user: config.db.user,
  password: config.db.password,
  host: config.db.host,
  port: config.db.port,
  database: config.db.name,
});

pool.on('error', (err) => {
  console.error('Unexpected error on idle client', err);
  process.exit(-1);
});

export async function connectDatabase() {
  try {
    const result = await pool.query('SELECT NOW()');
    console.log('Connected to PostgreSQL:', result.rows[0]);
  } catch (error) {
    console.error('Failed to connect to database:', error);
    process.exit(1);
  }
}

export async function query(
  text: string,
  params?: any[]
): Promise<{ rows: any[]; rowCount: number }> {
  const start = Date.now();
  try {
    const result = await pool.query(text, params);
    const duration = Date.now() - start;
    console.log('Executed query', { text, duration, rows: result.rowCount });
    return result;
  } catch (error) {
    console.error('Database query error:', error);
    throw error;
  }
}
```

### Environment Configuration (src/config/env.ts)
```typescript
import dotenv from 'dotenv';

dotenv.config();

export const config = {
  environment: process.env.NODE_ENV || 'development',
  port: parseInt(process.env.PORT || '3001'),
  
  db: {
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres',
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    name: process.env.DB_NAME || 'gorant',
  },

  jwt: {
    secret: process.env.JWT_SECRET || 'your-secret-key',
    accessTokenExpiry: process.env.JWT_EXPIRY || '7d',
    refreshTokenExpiry: process.env.REFRESH_TOKEN_EXPIRY || '30d',
  },

  bcrypt: {
    saltRounds: 10,
  },

  cors: {
    origin: process.env.CORS_ORIGIN?.split(',') || [
      'http://localhost:3000',
      'http://localhost:3001',
    ],
    credentials: true,
  },

  pagination: {
    defaultLimit: 20,
    maxLimit: 100,
  },
};
```

### CORS Configuration (src/config/cors.ts)
```typescript
import { CorsOptions } from 'cors';

export const corsOptions: CorsOptions = {
  origin: function (origin, callback) {
    const allowedOrigins = [
      'http://localhost:3000',
      'http://localhost:3001',
      'https://gorant.vercel.app',
      'https://www.gorant.com',
    ];

    if (!origin || allowedOrigins.indexOf(origin) !== -1) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
};
```

---

## Models (Database Layer)

### User Model (src/models/User.ts)
```typescript
import { query } from '../config/database';

export class User {
  static async create(userData: {
    username: string;
    email: string;
    password_hash: string;
    display_name?: string;
  }) {
    const text = `
      INSERT INTO users (username, email, password_hash, display_name)
      VALUES ($1, $2, $3, $4)
      RETURNING id, username, email, display_name, created_at
    `;
    const values = [userData.username, userData.email, userData.password_hash, userData.display_name];
    const result = await query(text, values);
    return result.rows[0];
  }

  static async findById(id: number) {
    const text = 'SELECT * FROM users WHERE id = $1 AND deleted_at IS NULL';
    const result = await query(text, [id]);
    return result.rows[0];
  }

  static async findByUsername(username: string) {
    const text = 'SELECT * FROM users WHERE username = $1 AND deleted_at IS NULL';
    const result = await query(text, [username]);
    return result.rows[0];
  }

  static async findByEmail(email: string) {
    const text = 'SELECT * FROM users WHERE email = $1 AND deleted_at IS NULL';
    const result = await query(text, [email]);
    return result.rows[0];
  }

  static async update(id: number, updates: Partial<any>) {
    const fields = Object.keys(updates)
      .map((key, i) => `${key} = $${i + 1}`)
      .join(', ');
    
    const text = `
      UPDATE users SET ${fields}, updated_at = NOW()
      WHERE id = $${Object.keys(updates).length + 1}
      RETURNING *
    `;
    const values = [...Object.values(updates), id];
    const result = await query(text, values);
    return result.rows[0];
  }

  static async delete(id: number) {
    const text = `
      UPDATE users SET deleted_at = NOW()
      WHERE id = $1
      RETURNING id
    `;
    const result = await query(text, [id]);
    return result.rows[0];
  }

  static async getStats(userId: number) {
    const text = `
      SELECT
        (SELECT COUNT(*) FROM rants WHERE user_id = $1 AND deleted_at IS NULL) as rant_count,
        (SELECT COUNT(*) FROM comments WHERE user_id = $1 AND deleted_at IS NULL) as comment_count,
        (SELECT COUNT(*) FROM reactions WHERE user_id = $1) as reaction_count
    `;
    const result = await query(text, [userId]);
    return result.rows[0];
  }
}
```

### Rant Model (src/models/Rant.ts)
```typescript
import { query } from '../config/database';

export class Rant {
  static async create(rantData: {
    user_id: number;
    content: string;
    is_anonymous: boolean;
  }) {
    const text = `
      INSERT INTO rants (user_id, content, is_anonymous)
      VALUES ($1, $2, $3)
      RETURNING id, user_id, content, is_anonymous, created_at
    `;
    const values = [rantData.user_id, rantData.content, rantData.is_anonymous];
    const result = await query(text, values);
    return result.rows[0];
  }

  static async findById(id: number) {
    const text = `
      SELECT r.*,
        (SELECT COUNT(*) FROM comments WHERE rant_id = r.id AND deleted_at IS NULL) as comment_count,
        (SELECT COUNT(*) FROM reactions WHERE rant_id = r.id) as reaction_count,
        u.username, u.display_name, u.avatar_url
      FROM rants r
      JOIN users u ON r.user_id = u.id
      WHERE r.id = $1 AND r.deleted_at IS NULL
    `;
    const result = await query(text, [id]);
    return result.rows[0];
  }

  static async findByUserWithPagination(
    userId: number,
    page: number = 1,
    limit: number = 20
  ) {
    const offset = (page - 1) * limit;
    const text = `
      SELECT r.*, 
        u.username, u.display_name, u.avatar_url,
        (SELECT COUNT(*) FROM comments WHERE rant_id = r.id AND deleted_at IS NULL) as comment_count,
        (SELECT COUNT(*) FROM reactions WHERE rant_id = r.id) as reaction_count
      FROM rants r
      JOIN users u ON r.user_id = u.id
      WHERE r.user_id = $1 AND r.deleted_at IS NULL
      ORDER BY r.created_at DESC
      LIMIT $2 OFFSET $3
    `;
    const result = await query(text, [userId, limit, offset]);
    
    // Get total count
    const countText = 'SELECT COUNT(*) FROM rants WHERE user_id = $1 AND deleted_at IS NULL';
    const countResult = await query(countText, [userId]);
    
    return {
      rants: result.rows,
      total: parseInt(countResult.rows[0].count),
      pages: Math.ceil(parseInt(countResult.rows[0].count) / limit),
    };
  }

  static async getFeedWithPagination(page: number = 1, limit: number = 20) {
    const offset = (page - 1) * limit;
    const text = `
      SELECT r.*, 
        u.username, u.display_name, u.avatar_url,
        (SELECT COUNT(*) FROM comments WHERE rant_id = r.id AND deleted_at IS NULL) as comment_count,
        (SELECT COUNT(*) FROM reactions WHERE rant_id = r.id) as reaction_count
      FROM rants r
      JOIN users u ON r.user_id = u.id
      WHERE r.deleted_at IS NULL
      ORDER BY r.created_at DESC
      LIMIT $1 OFFSET $2
    `;
    const result = await query(text, [limit, offset]);
    
    const countResult = await query('SELECT COUNT(*) FROM rants WHERE deleted_at IS NULL');
    
    return {
      rants: result.rows,
      total: parseInt(countResult.rows[0].count),
      pages: Math.ceil(parseInt(countResult.rows[0].count) / limit),
    };
  }

  static async update(id: number, content: string) {
    const text = `
      UPDATE rants SET content = $1, updated_at = NOW()
      WHERE id = $2
      RETURNING *
    `;
    const result = await query(text, [content, id]);
    return result.rows[0];
  }

  static async delete(id: number) {
    const text = 'UPDATE rants SET deleted_at = NOW() WHERE id = $1 RETURNING id';
    const result = await query(text, [id]);
    return result.rows[0];
  }

  static async search(searchTerm: string, page: number = 1, limit: number = 20) {
    const offset = (page - 1) * limit;
    const searchPattern = `%${searchTerm}%`;
    
    const text = `
      SELECT r.*, 
        u.username, u.display_name, u.avatar_url,
        (SELECT COUNT(*) FROM comments WHERE rant_id = r.id AND deleted_at IS NULL) as comment_count,
        (SELECT COUNT(*) FROM reactions WHERE rant_id = r.id) as reaction_count
      FROM rants r
      JOIN users u ON r.user_id = u.id
      WHERE r.content ILIKE $1 AND r.deleted_at IS NULL
      ORDER BY r.created_at DESC
      LIMIT $2 OFFSET $3
    `;
    const result = await query(text, [searchPattern, limit, offset]);
    
    const countText = 'SELECT COUNT(*) FROM rants WHERE content ILIKE $1 AND deleted_at IS NULL';
    const countResult = await query(countText, [searchPattern]);
    
    return {
      rants: result.rows,
      total: parseInt(countResult.rows[0].count),
      pages: Math.ceil(parseInt(countResult.rows[0].count) / limit),
    };
  }
}
```

---

## Controllers

### Auth Controller (src/controllers/authController.ts)
```typescript
import { Request, Response, NextFunction } from 'express';
import { authService } from '../services/authService';
import { AppError } from '../utils/errors';

export class AuthController {
  static async register(req: Request, res: Response, next: NextFunction) {
    try {
      const { username, email, password, display_name } = req.body;
      
      const user = await authService.register({
        username,
        email,
        password,
        display_name,
      });

      res.status(201).json({
        success: true,
        message: 'User registered successfully',
        data: user,
      });
    } catch (error) {
      next(error);
    }
  }

  static async login(req: Request, res: Response, next: NextFunction) {
    try {
      const { email, password } = req.body;
      
      const result = await authService.login(email, password);

      res.status(200).json({
        success: true,
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }

  static async getCurrentUser(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user?.id;
      
      if (!userId) {
        throw new AppError('Unauthorized', 401);
      }

      const user = await authService.getCurrentUser(userId);

      res.status(200).json({
        success: true,
        data: user,
      });
    } catch (error) {
      next(error);
    }
  }

  static async logout(req: Request, res: Response, next: NextFunction) {
    try {
      // Just clear token on frontend (stateless JWT)
      res.status(200).json({
        success: true,
        message: 'Logged out successfully',
      });
    } catch (error) {
      next(error);
    }
  }

  static async refreshToken(req: Request, res: Response, next: NextFunction) {
    try {
      const { refreshToken } = req.body;
      
      const tokens = await authService.refreshToken(refreshToken);

      res.status(200).json({
        success: true,
        data: tokens,
      });
    } catch (error) {
      next(error);
    }
  }
}
```

### Rant Controller (src/controllers/rantController.ts)
```typescript
import { Request, Response, NextFunction } from 'express';
import { rantService } from '../services/rantService';
import { AppError } from '../utils/errors';

export class RantController {
  static async create(req: Request, res: Response, next: NextFunction) {
    try {
      const { content, is_anonymous } = req.body;
      const userId = req.user?.id;

      if (!userId) {
        throw new AppError('Unauthorized', 401);
      }

      const rant = await rantService.create({
        user_id: userId,
        content,
        is_anonymous: is_anonymous || false,
      });

      res.status(201).json({
        success: true,
        message: 'Rant created successfully',
        data: rant,
      });
    } catch (error) {
      next(error);
    }
  }

  static async getFeed(req: Request, res: Response, next: NextFunction) {
    try {
      const page = Math.max(1, parseInt(req.query.page as string) || 1);
      const limit = Math.min(100, parseInt(req.query.limit as string) || 20);

      const result = await rantService.getFeed(page, limit);

      res.status(200).json({
        success: true,
        data: {
          rants: result.rants,
          pagination: {
            page,
            limit,
            total: result.total,
            pages: result.pages,
          },
        },
      });
    } catch (error) {
      next(error);
    }
  }

  static async getById(req: Request, res: Response, next: NextFunction) {
    try {
      const { id } = req.params;
      
      const rant = await rantService.getById(parseInt(id));

      if (!rant) {
        throw new AppError('Rant not found', 404);
      }

      res.status(200).json({
        success: true,
        data: rant,
      });
    } catch (error) {
      next(error);
    }
  }

  static async update(req: Request, res: Response, next: NextFunction) {
    try {
      const { id } = req.params;
      const { content } = req.body;
      const userId = req.user?.id;

      if (!userId) {
        throw new AppError('Unauthorized', 401);
      }

      const rant = await rantService.update(parseInt(id), userId, content);

      res.status(200).json({
        success: true,
        message: 'Rant updated successfully',
        data: rant,
      });
    } catch (error) {
      next(error);
    }
  }

  static async delete(req: Request, res: Response, next: NextFunction) {
    try {
      const { id } = req.params;
      const userId = req.user?.id;

      if (!userId) {
        throw new AppError('Unauthorized', 401);
      }

      await rantService.delete(parseInt(id), userId);

      res.status(200).json({
        success: true,
        message: 'Rant deleted successfully',
      });
    } catch (error) {
      next(error);
    }
  }

  static async search(req: Request, res: Response, next: NextFunction) {
    try {
      const { q } = req.query;
      const page = Math.max(1, parseInt(req.query.page as string) || 1);
      const limit = Math.min(100, parseInt(req.query.limit as string) || 20);

      if (!q || typeof q !== 'string' || q.length < 2) {
        throw new AppError('Search query must be at least 2 characters', 400);
      }

      const result = await rantService.search(q, page, limit);

      res.status(200).json({
        success: true,
        data: {
          rants: result.rants,
          pagination: {
            page,
            limit,
            total: result.total,
            pages: result.pages,
          },
        },
      });
    } catch (error) {
      next(error);
    }
  }
}
```

---

## Services (Business Logic Layer)

### Auth Service (src/services/authService.ts)
```typescript
import bcrypt from 'bcrypt';
import { User } from '../models/User';
import { AppError } from '../utils/errors';
import { generateToken, generateRefreshToken } from '../utils/jwt';
import { config } from '../config/env';

export class AuthService {
  static async register(data: {
    username: string;
    email: string;
    password: string;
    display_name?: string;
  }) {
    // Check if user already exists
    const existingUser = await User.findByEmail(data.email);
    if (existingUser) {
      throw new AppError('Email already in use', 409);
    }

    const existingUsername = await User.findByUsername(data.username);
    if (existingUsername) {
      throw new AppError('Username already taken', 409);
    }

    // Hash password
    const password_hash = await bcrypt.hash(data.password, config.bcrypt.saltRounds);

    // Create user
    const user = await User.create({
      username: data.username,
      email: data.email,
      password_hash,
      display_name: data.display_name,
    });

    // Generate tokens
    const token = generateToken(user.id);
    const refreshToken = generateRefreshToken(user.id);

    return {
      id: user.id,
      username: user.username,
      email: user.email,
      display_name: user.display_name,
      token,
      refreshToken,
    };
  }

  static async login(email: string, password: string) {
    // Find user by email
    const user = await User.findByEmail(email);
    if (!user) {
      throw new AppError('Invalid email or password', 401);
    }

    // Verify password
    const validPassword = await bcrypt.compare(password, user.password_hash);
    if (!validPassword) {
      throw new AppError('Invalid email or password', 401);
    }

    // Generate tokens
    const token = generateToken(user.id);
    const refreshToken = generateRefreshToken(user.id);

    return {
      id: user.id,
      username: user.username,
      email: user.email,
      display_name: user.display_name,
      avatar_url: user.avatar_url,
      token,
      refreshToken,
    };
  }

  static async getCurrentUser(userId: number) {
    const user = await User.findById(userId);
    if (!user) {
      throw new AppError('User not found', 404);
    }

    // Remove sensitive data
    delete user.password_hash;

    return user;
  }

  static async refreshToken(refreshToken: string) {
    // Verify refresh token and generate new access token
    // Implementation depends on JWT strategy
    throw new Error('Not implemented');
  }
}

export const authService = new AuthService();
```

### Rant Service (src/services/rantService.ts)
```typescript
import { Rant } from '../models/Rant';
import { User } from '../models/User';
import { AppError } from '../utils/errors';

export class RantService {
  static async create(data: {
    user_id: number;
    content: string;
    is_anonymous: boolean;
  }) {
    // Validate content length
    if (data.content.length === 0 || data.content.length > 300) {
      throw new AppError('Rant must be between 1 and 300 characters', 422);
    }

    // Create rant
    const rant = await Rant.create(data);

    return rant;
  }

  static async getFeed(page: number, limit: number) {
    const result = await Rant.getFeedWithPagination(page, limit);
    return result;
  }

  static async getById(id: number) {
    const rant = await Rant.findById(id);
    return rant;
  }

  static async update(id: number, userId: number, content: string) {
    // Check ownership
    const rant = await Rant.findById(id);
    if (!rant) {
      throw new AppError('Rant not found', 404);
    }

    if (rant.user_id !== userId) {
      throw new AppError('Not authorized to update this rant', 403);
    }

    // Validate content
    if (content.length === 0 || content.length > 300) {
      throw new AppError('Rant must be between 1 and 300 characters', 422);
    }

    const updated = await Rant.update(id, content);
    return updated;
  }

  static async delete(id: number, userId: number) {
    const rant = await Rant.findById(id);
    if (!rant) {
      throw new AppError('Rant not found', 404);
    }

    if (rant.user_id !== userId) {
      throw new AppError('Not authorized to delete this rant', 403);
    }

    await Rant.delete(id);
  }

  static async search(query: string, page: number, limit: number) {
    const result = await Rant.search(query, page, limit);
    return result;
  }
}

export const rantService = new RantService();
```

---

## Middleware

### Auth Middleware (src/middleware/auth.ts)
```typescript
import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { config } from '../config/env';
import { AppError } from '../utils/errors';

declare global {
  namespace Express {
    interface Request {
      user?: { id: number; email: string };
    }
  }
}

export function authMiddleware(req: Request, res: Response, next: NextFunction) {
  try {
    const auth = req.headers.authorization;

    if (!auth || !auth.startsWith('Bearer ')) {
      throw new AppError('Missing or invalid authorization header', 401);
    }

    const token = auth.slice(7);

    const decoded = jwt.verify(token, config.jwt.secret) as { id: number; email: string };
    req.user = decoded;

    next();
  } catch (error) {
    if (error instanceof jwt.JsonWebTokenError) {
      next(new AppError('Invalid token', 401));
    } else {
      next(error);
    }
  }
}
```

### Error Handler Middleware (src/middleware/errorHandler.ts)
```typescript
import { Request, Response, NextFunction } from 'express';
import { AppError } from '../utils/errors';

export function errorHandler(
  err: Error,
  req: Request,
  res: Response,
  next: NextFunction
) {
  console.error(err);

  if (err instanceof AppError) {
    return res.status(err.statusCode).json({
      success: false,
      error: err.message,
      code: err.code,
    });
  }

  // Unhandled error
  res.status(500).json({
    success: false,
    error: 'Internal Server Error',
    code: 'SERVER_ERROR',
  });
}
```

### Validation Middleware (src/middleware/validation.ts)
```typescript
import { Request, Response, NextFunction } from 'express';
import { AppError } from '../utils/errors';

export function validateRantCreation(req: Request, res: Response, next: NextFunction) {
  const { content, is_anonymous } = req.body;

  if (!content || typeof content !== 'string') {
    throw new AppError('Content is required', 422);
  }

  if (content.length > 300) {
    throw new AppError('Content cannot exceed 300 characters', 422);
  }

  if (is_anonymous !== undefined && typeof is_anonymous !== 'boolean') {
    throw new AppError('is_anonymous must be a boolean', 422);
  }

  next();
}

export function validateRegister(req: Request, res: Response, next: NextFunction) {
  const { username, email, password } = req.body;

  if (!username || username.length < 3 || username.length > 50) {
    throw new AppError('Username must be 3-50 characters', 422);
  }

  if (!email || !/^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/.test(email)) {
    throw new AppError('Invalid email format', 422);
  }

  if (!password || password.length < 8) {
    throw new AppError('Password must be at least 8 characters', 422);
  }

  next();
}
```

---

## Routes

### Auth Routes (src/routes/auth.ts)
```typescript
import { Router } from 'express';
import { AuthController } from '../controllers/authController';
import { authMiddleware } from '../middleware/auth';
import { validateRegister } from '../middleware/validation';

const router = Router();

router.post('/register', validateRegister, AuthController.register);
router.post('/login', AuthController.login);
router.post('/logout', authMiddleware, Auth Controller.logout);
router.post('/refresh', AuthController.refreshToken);
router.get('/me', authMiddleware, AuthController.getCurrentUser);

export default router;
```

---

## Utilities

### JWT Utility (src/utils/jwt.ts)
```typescript
import jwt from 'jsonwebtoken';
import { config } from '../config/env';

export function generateToken(userId: number): string {
  return jwt.sign({ id: userId }, config.jwt.secret, {
    expiresIn: config.jwt.accessTokenExpiry,
  });
}

export function generateRefreshToken(userId: number): string {
  return jwt.sign({ id: userId }, config.jwt.secret, {
    expiresIn: config.jwt.refreshTokenExpiry,
  });
}

export function verifyToken(token: string) {
  return jwt.verify(token, config.jwt.secret);
}
```

### Error Utility (src/utils/errors.ts)
```typescript
export class AppError extends Error {
  constructor(
    public message: string,
    public statusCode: number,
    public code: string = 'ERROR'
  ) {
    super(message);
    Error.captureStackTrace(this, this.constructor);
  }
}
```

---

## Scheduled Tasks (Cron Jobs)

### Daily Rant Selection (src/jobs/dailyRantSelection.ts)
```typescript
import cron from 'node-cron';
import { query } from '../config/database';
import { AppError } from '../utils/errors';

// Run every day at 00:00 UTC
export function startDailyRantJob() {
  cron.schedule('0 0 * * *', async () => {
    console.log('Running daily rant selection job...');

    try {
      // Get all rants from the past 24 hours
      const result = await query(`
        SELECT r.id, 
          (SELECT COUNT(*) FROM comments WHERE rant_id = r.id AND deleted_at IS NULL) as comment_count,
          (SELECT COUNT(*) FROM reactions WHERE rant_id = r.id) as reaction_count,
          r.created_at
        FROM rants r
        WHERE r.deleted_at IS NULL
          AND r.created_at >= NOW() - INTERVAL '1 day'
        ORDER BY
          (SELECT COUNT(*) FROM reactions WHERE rant_id = r.id) DESC,
          (SELECT COUNT(*) FROM comments WHERE rant_id = r.id AND deleted_at IS NULL) DESC,
          r.created_at DESC
        LIMIT 1
      `);

      if (result.rows.length === 0) {
        console.log('No rants available for selection');
        return;
      }

      const selectedRant = result.rows[0];

      // Insert into rant_of_the_day table
      await query(`
        INSERT INTO rant_of_the_day (rant_id, date_selected)
        VALUES ($1, CURRENT_DATE)
        ON CONFLICT (date_selected) DO UPDATE
        SET rant_id = $1
      `, [selectedRant.id]);

      // Update rants table
      await query(`
        UPDATE rants
        SET is_rant_of_day = true, rant_of_day_date = CURRENT_DATE
        WHERE id = $1
      `, [selectedRant.id]);

      console.log(`Selected rant ${selectedRant.id} as rant of the day`);
    } catch (error) {
      console.error('Error in daily rant selection job:', error);
    }
  });
}
```

---

## Package.json Configuration

```json
{
  "name": "gorant-backend",
  "version": "1.0.0",
  "description": "GoRant backend API",
  "main": "dist/index.js",
  "scripts": {
    "dev": "ts-node src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js",
    "migrate": "ts-node src/scripts/migrate.ts",
    "seed": "ts-node src/scripts/seed.ts"
  },
  "dependencies": {
    "express": "^4.18.2",
    "pg": "^8.10.0",
    "bcrypt": "^5.1.1",
    "jsonwebtoken": "^9.1.0",
    "cors": "^2.8.5",
    "helmet": "^7.1.0",
    "dotenv": "^16.3.1",
    "node-cron": "^3.0.2",
    "express-rate-limit": "^6.10.0"
  },
  "devDependencies": {
    "@types/node": "^20.10.0",
    "@types/express": "^4.17.21",
    "@types/bcrypt": "^5.0.2",
    "@types/jsonwebtoken": "^9.0.7",
    "typescript": "^5.3.3",
    "ts-node": "^10.9.2"
  }
}
```

---

## Deployment Considerations

### Environment Variables (.env)
```
NODE_ENV=production
PORT=3001

DB_USER=postgres
DB_PASSWORD=your-secure-password
DB_HOST=db.railway.app
DB_PORT=5432
DB_NAME=gorant

JWT_SECRET=your-very-secure-secret-key-min-32-chars
JWT_EXPIRY=7d
REFRESH_TOKEN_EXPIRY=30d

CORS_ORIGIN=https://gorant.vercel.app,https://www.gorant.com

LOG_LEVEL=info
```

### Docker Configuration
```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY dist ./dist

EXPOSE 3001

CMD ["npm", "start"]
```

---

## Testing Strategy

### Unit Tests (Controllers & Services)
```typescript
// tests/services/authService.test.ts
import { authService } from '../src/services/authService';

describe('AuthService', () => {
  test('register creates new user', async () => {
    const user = await authService.register({
      username: 'testuser',
      email: 'test@example.com',
      password: 'SecurePassword123!',
    });

    expect(user.username).toBe('testuser');
    expect(user.token).toBeDefined();
  });
});
```

### Integration Tests (Routes)
```typescript
// tests/routes/auth.test.ts
import request from 'supertest';
import app from '../src/index';

describe('POST /api/auth/register', () => {
  test('registers user successfully', async () => {
    const response = await request(app)
      .post('/api/auth/register')
      .send({
        username: 'newuser',
        email: 'newuser@example.com',
        password: 'SecurePassword123!',
      });

    expect(response.status).toBe(201);
    expect(response.body.success).toBe(true);
  });
});
```
