# GoRant Frontend

A modern Next.js 14 frontend for GoRant, a supportive social media platform for sharing rants.

## Tech Stack

- **Framework**: Next.js 14 with React 18
- **Language**: TypeScript 5.3
- **Styling**: Tailwind CSS 3.3
- **State Management**: 
  - React Query 5.28 (server state)
  - Zustand 4.4 (application state)
  - Context API (auth & theme)
- **HTTP Client**: Axios 1.6
- **Code Quality**: ESLint, Prettier
- **Testing**: Jest, React Testing Library

## Project Structure

```
frontend/
├── public/                 # Static assets
├── src/
│   ├── components/        # React components (atomic design)
│   │   ├── Common/       # Shared components (Navbar, Footer, etc.)
│   │   ├── Rant/         # Rant-related components
│   │   ├── Comment/      # Comment-related components
│   │   ├── Profile/      # Profile-related components
│   │   ├── Auth/         # Auth-related components
│   │   └── Reactions/    # Reaction-related components
│   ├── context/          # React Context providers
│   ├── hooks/            # Custom React hooks
│   ├── pages/            # Next.js pages and API routes
│   ├── services/         # API service layer
│   ├── styles/           # Global CSS and theme variables
│   ├── types/            # TypeScript type definitions
│   └── utils/            # Utility functions
├── .env.local            # Environment variables (local)
├── .eslintrc.json        # ESLint configuration
├── .prettierrc.json      # Prettier configuration
├── next.config.js        # Next.js configuration
├── tailwind.config.js    # Tailwind CSS configuration
├── tsconfig.json         # TypeScript configuration
└── package.json          # Dependencies and scripts
```

## Installation

1. **Install dependencies**
```bash
npm install
```

2. **Configure environment variables**
```bash
# Copy .env.local and update as needed
NEXT_PUBLIC_API_URL=http://localhost:3001/api
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

## Development

### Start the development server
```bash
npm run dev
```

The app will be available at `http://localhost:3000`

### Build for production
```bash
npm run build
npm start
```

### Run linting
```bash
npm run lint
npm run lint:fix  # Fix fixable issues automatically
```

### Type checking
```bash
npm run type-check
```

### Testing
```bash
npm test
npm run test:watch  # Watch mode
```

## Key Features

### Authentication
- User registration and login
- JWT token management
- Protected routes with auth guard
- Automatic token refresh

### Rants
- Create, read, update, delete rants
- Anonymous posting option
- Rich text formatting
- Character limits (300 chars)

### Comments
- Reply to rants with comments
- Anonymous commenting
- Character limits (1000 chars)
- Thread view with nested replies

### Reactions
- React to rants and comments
- Reaction types: Supportive ❤️, Helpful 💡, Funny 😂, Inspiring ✨
- View reaction summaries

### User Profiles
- View user profiles with stats
- Custom display names and bios
- Follow/unfollow functionality
- User rant history

### Daily Rant
- Curated "Rant of the Day" feature
- Historical daily rants view

### Theme Support
- Light/dark mode toggle
- System preference detection
- Persistent theme preference

## API Integration

### Axios Configuration
The API client is configured in `src/services/api.ts` and includes:
- Base URL: `http://localhost:3001/api`
- Request timeout: 30s
- Automatic auth token injection
- Error handling and 401 response interception

### Service Layer
All API interactions are abstracted in the `services/` directory:
- `auth.ts` - Authentication endpoints
- `rants.ts` - Rant CRUD operations
- `comments.ts` - Comment management
- `users.ts` - User profiles and stats
- `reactions.ts` - Reaction operations
- `daily.ts` - Daily rant feature

Uses React Query for caching and automatic refetching.

## Validation

Input validation is centralized in `src/utils/validation.ts`:
- `validateUsername()` - 3-50 chars, alphanumeric + underscore
- `validateEmail()` - RFC-compliant email format
- `validatePassword()` - Min 8 chars with uppercase, lowercase, digit, special char
- `validateRantContent()` - Required, max 300 chars
- `validateCommentContent()` - Required, max 1000 chars
- `validateDisplayName()` - Optional, max 100 chars
- `validateBio()` - Optional, max 500 chars

## Utility Functions

### Formatting (`src/utils/formatting.ts`)
- `formatDate()` - Display-friendly date formatting
- `formatRelativeTime()` - "5 min ago" style timestamps
- `truncateText()` - Truncate long text with ellipsis
- `formatNumber()` - Human-readable numbers (1.5K, 1.5M)
- `getInitials()` - Get user initials from name

### Constants (`src/utils/constants.ts`)
- Reaction types and emoji mappings
- Character limits for all inputs
- API configuration
- Local storage keys
- Route paths
- Error and success messages

## Custom Hooks

### `useAuth()`
Access and manage authentication state
```typescript
const { user, isAuthenticated, login, logout } = useAuth();
```

### `useLocalStorage(key, initialValue)`
Persist data to localStorage
```typescript
const [value, setValue] = useLocalStorage('my-key', 'default');
```

### `usePagination(options)`
Manage pagination state
```typescript
const { page, nextPage, prevPage, hasNextPage } = usePagination();
```

### `useThemeToggle()`
Access and toggle theme
```typescript
const { theme, isDark, toggleTheme } = useThemeToggle();
```

### `useToggle(initialState)`
Simple boolean toggle hook
```typescript
const [isOpen, toggle] = useToggle(false);
```

### `useFetch(url, options)`
Manual fetch with loading and error states
```typescript
const { data, loading, error, fetch } = useFetch('/api/data');
```

## Tailwind CSS

### Configured Extensions
- **Colors**: Primary and secondary color palettes
- **Spacing**: Extended spacing utilities (up to 128 = 32rem)
- **Variants**: Dark mode with class strategy

### Custom Component Classes
- `.btn-primary`, `.btn-secondary`, `.btn-ghost` - Button styles
- `.card` - Card component with hover effect
- `.input` - Input field styling
- `.badge` - Badge component with variants
- `.container-main` - Main content container

### Animations
- `.animate-fade-in` - Fade in animation
- `.animate-slide-up` - Slide up animation
- `.animate-slide-down` - Slide down animation

## Type Safety

All data structures are strongly typed:
- `User` - User account information
- `Rant` - Rant post data
- `Comment` - Comment data
- `Reaction` - Reaction data
- `ApiResponse<T>` - Generic API response wrapper
- `LoginResponse` / `RegisterResponse` - Auth responses

See `src/types/index.ts` for complete type definitions.

## Environment Variables

```
NEXT_PUBLIC_API_URL      # Backend API base URL
NEXT_PUBLIC_APP_URL      # Frontend app URL
```

## Security

- **Headers**: Content-Type, X-Frame-Options, X-XSS-Protection configured
- **Auth**: JWT token stored in localStorage with auto-refresh
- **CORS**: Configured for cross-origin API requests
- **Type Safety**: Full TypeScript strict mode

## Performance

- **Image Optimization**: Next.js image component configured
- **Code Splitting**: Automatic route-based code splitting
- **Caching**: React Query handles server state caching
- **Bundle Analysis**: Built-in bundle analyzer (use `ANALYZE=true npm run build`)

## Deployment

### Vercel (Recommended)
```bash
vercel
```

### Docker
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY . .
RUN npm install
RUN npm run build
EXPOSE 3000
CMD ["npm", "start"]
```

### Environment Variables for Production
```
NEXT_PUBLIC_API_URL=https://api.gorant.com
NEXT_PUBLIC_APP_URL=https://gorant.com
```

## Troubleshooting

### API calls failing
- Check if backend is running at `http://localhost:3001`
- Verify `NEXT_PUBLIC_API_URL` environment variable
- Check browser console for CORS errors

### Authentication not persisting
- Ensure localStorage is enabled
- Check DevTools Application tab for `gorant_token` key
- Clear browser cache and refresh

### Styling not applying
- Restart dev server after modifying Tailwind config
- Clear `.next` folder: `rm -rf .next`
- Rebuild: `npm run build`

## Contributing

1. Create a feature branch: `git checkout -b feature/my-feature`
2. Commit changes: `git commit -m 'Add my feature'`
3. Push to branch: `git push origin feature/my-feature`
4. Create Pull Request

## License

MIT - See LICENSE file for details

## Support

For issues and questions:
- Check [Documentation](./docs)
- Open an issue on GitHub
- Contact: hello@gorant.com
