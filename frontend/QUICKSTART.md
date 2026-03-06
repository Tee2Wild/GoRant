# GoRant - Quick Start Guide

Welcome to GoRant! This guide will help you get the Next.js frontend up and running quickly.

## Prerequisites

- Node.js 18+ and npm/yarn
- Backend API running at `http://localhost:3001` (optional but recommended for full features)

## Installation (5 minutes)

### 1. Install Dependencies
```bash
cd frontend
npm install
```

### 2. Configure Environment (Optional)
The default configuration is already set for local development:
```bash
# Already configured in .env.local
NEXT_PUBLIC_API_URL=http://localhost:3001/api
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

### 3. Start Development Server
```bash
npm run dev
```

The frontend will open at `http://localhost:3000` 🎉

## Project Structure at a Glance

- **`src/pages/`** - Next.js pages and routes
- **`src/components/`** - React components organized by feature
- **`src/services/`** - API integration layer with React Query hooks
- **`src/context/`** - Global state (auth, theme)
- **`src/hooks/`** - Custom React hooks
- **`src/types/`** - TypeScript type definitions
- **`src/utils/`** - Utilities (validation, formatting, constants)
- **`src/styles/`** - Global CSS and theme variables

## Key Files

| File | Purpose |
|------|---------|
| `src/pages/_app.tsx` | App wrapper with providers |
| `src/pages/index.tsx` | Home page |
| `src/pages/login.tsx` | Login page |
| `src/pages/register.tsx` | Registration page |
| `src/context/AuthContext.tsx` | Authentication state |
| `src/context/ThemeContext.tsx` | Dark/light theme |
| `src/services/auth.ts` | Auth API integration |
| `src/services/rants.ts` | Rants API integration |

## Common Tasks

### View a Page Component
```typescript
// src/pages/your-page.tsx
import Head from 'next/head';

export default function YourPage() {
  return (
    <>
      <Head>
        <title>Your Page - GoRant</title>
      </Head>
      <main className="container-main py-8">
        {/* Your content */}
      </main>
    </>
  );
}
```

### Create a New Component
```typescript
// src/components/YourFeature/YourComponent.tsx
interface YourComponentProps {
  title: string;
}

export function YourComponent({ title }: YourComponentProps) {
  return <div className="card p-6">{title}</div>;
}
```

### Add API Integration
```typescript
// src/services/yourfeature.ts
import { useQuery, useMutation } from '@tanstack/react-query';
import getApiClient from './api';

export function useGetData() {
  return useQuery({
    queryKey: ['data'],
    queryFn: () => getApiClient().get('/your-endpoint'),
  });
}

// Use in component:
function MyComponent() {
  const { data, isLoading } = useGetData();
  return <div>{isLoading ? 'Loading...' : data}</div>;
}
```

## Available Scripts

```bash
npm run dev        # Start development server
npm run build      # Build for production
npm start          # Start production server
npm run lint       # Run ESLint
npm run lint:fix   # Fix formatting issues
npm run format     # Format with Prettier
npm run type-check # Check TypeScript types
npm test           # Run tests
```

## Features Included

✅ Authentication (Login/Register)
✅ Rant posting with anonymous option
✅ Comments on rants
✅ Reactions (Supportive, Helpful, Funny, Inspiring)
✅ User profiles
✅ Daily featured rant
✅ Dark/light theme toggle
✅ Responsive design with Tailwind CSS
✅ Type-safe with TypeScript
✅ Server state management with React Query
✅ Input validation
✅ Error handling

## What to Do Next

1. **Explore Components**: Check out `src/components/` to see examples
2. **Review Services**: Look at `src/services/auth.ts` to understand API patterns
3. **Check Types**: See `src/types/index.ts` for all data structures
4. **Read Full Docs**: See `README.md` for comprehensive documentation
5. **Development Guide**: Check `DEVELOPMENT.md` for advanced patterns

## Troubleshooting

### Port already in use?
```bash
# Use a different port
npm run dev -- -p 3001
```

### Build fails with TypeScript errors?
```bash
npm run type-check  # See specific errors
npm run lint:fix    # Fix auto-fixable issues
```

### Styles not showing?
```bash
# Clear Next.js cache and rebuild
rm -rf .next
npm run dev
```

## API Endpoints Reference

The frontend expects these endpoints from backend:

```
Auth:
POST   /api/auth/register
POST   /api/auth/login
GET    /api/auth/me
POST   /api/auth/logout

Rants:
GET    /api/rants
GET    /api/rants/:id
POST   /api/rants
PUT    /api/rants/:id
DELETE /api/rants/:id

Comments:
GET    /api/comments?rant_id=:id
POST   /api/comments
DELETE /api/comments/:id

Reactions:
POST   /api/reactions
DELETE /api/reactions/:id

Users:
GET    /api/users/:id
GET    /api/users?username=
GET    /api/users/:id/stats

Daily:
GET    /api/daily
```

## Browser Support

- Chrome/Edge (latest)
- Firefox (latest)
- Safari (latest)
- Mobile browsers (iOS Safari, Chrome Mobile)

## Performance Tips

- Components are automatically code-split by route
- Images optimized via Next.js Image component
- CSS is purged for unused styles (Tailwind)
- API responses cached with React Query

## Getting Help

1. Check `README.md` for comprehensive docs
2. Review `DEVELOPMENT.md` for code patterns
3. See `src/types/index.ts` for all type definitions
4. Check component examples in `src/components/`

## Production Deployment

```bash
# Build optimized production bundle
npm run build

# Start production server
npm start
```

For Vercel deployment: Push to GitHub and connect your repo!

---

**Happy coding! 🚀**
