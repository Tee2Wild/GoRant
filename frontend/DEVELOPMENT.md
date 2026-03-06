# GoRant Frontend Development Guide

This document provides additional development guidance for working with the GoRant frontend.

## Quick Start

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# In another terminal, start the backend server
cd ../backend
npm run dev
```

Then open `http://localhost:3000` in your browser.

## Development Workflow

### Creating a New Feature

1. **Create components** in the appropriate directory under `src/components/`
2. **Create types** in `src/types/index.ts` if needed
3. **Create validation** functions in `src/utils/validation.ts`
4. **Create API service** methods in `src/services/` if needed
5. **Create custom hooks** in `src/hooks/` for reusable logic
6. **Create pages** in `src/pages/` for new routes

### Example: Adding a New Feature

```typescript
// 1. Define types in src/types/index.ts
export interface MyFeature {
  id: number;
  title: string;
  // ... more fields
}

// 2. Create validation in src/utils/validation.ts
export function validateMyFeature(data: MyFeature) {
  // validation logic
}

// 3. Create service in src/services/myfeature.ts
export function useGetMyFeature(id: number) {
  return useQuery({
    queryKey: ['myFeature', id],
    queryFn: () => api.get(`/myfeature/${id}`),
  });
}

// 4. Create component in src/components/MyFeature/
export function MyFeatureComponent() {
  const { data, isLoading } = useGetMyFeature(1);
  return <div>{/* component JSX */}</div>;
}

// 5. Use in page
export default function MyFeaturePage() {
  return <MyFeatureComponent />;
}
```

## Component Guidelines

### Naming Conventions
- Components: PascalCase (e.g., `RantCard.tsx`)
- Hooks: camelCase with `use` prefix (e.g., `useAuth.ts`)
- Services: camelCase (e.g., `rants.ts`)
- Constants: UPPER_SNAKE_CASE (e.g., `CHAR_LIMITS`)

### Component Structure
```typescript
import React from 'react';
import { SomeType } from '@/types';
import { useSomeHook } from '@/hooks';
import { SomeComponent } from '@/components';

interface MyComponentProps {
  title: string;
  onAction?: () => void;
}

export function MyComponent({ title, onAction }: MyComponentProps) {
  const [state, setState] = React.useState(false);
  
  return (
    <div className="card p-6">
      <h2>{title}</h2>
      {/* component content */}
    </div>
  );
}
```

### Props Interfaces
- Always define component props as an interface
- Use `?` for optional props
- Use callbacks for event handlers
- Use discriminated unions for complex props

## State Management

### When to Use
- **React Query**: Fetching and caching server data
- **Context API**: Authentication and theme state
- **Zustand**: Complex application state (if needed)
- **useState**: Local component state
- **useLocalStorage**: Persistent local state

### Example: Fetch Data with React Query
```typescript
function useGetRants(page: number) {
  return useQuery({
    queryKey: ['rants', page],  // Include dependencies in key!
    queryFn: () => api.get(`/rants?page=${page}`),
    staleTime: 5 * 60 * 1000,  // 5 minutes
  });
}
```

## Error Handling

### API Errors
```typescript
try {
  await mutation.mutateAsync(data);
} catch (error) {
  const message = error?.response?.data?.message || 'Something went wrong';
  setError(message);
}
```

### Component Error Boundary
```typescript
<ErrorBoundary>
  <YourComponent />
</ErrorBoundary>
```

## Testing

### Unit Tests
```bash
npm test -- --watch
```

### Test Structure
```typescript
import { render, screen } from '@testing-library/react';
import { MyComponent } from '@/components/MyComponent';

describe('MyComponent', () => {
  it('renders correctly', () => {
    render(<MyComponent title="Test" />);
    expect(screen.getByText('Test')).toBeInTheDocument();
  });
});
```

## Code Quality

### Linting
```bash
npm run lint
npm run lint:fix
```

### Type Checking
```bash
npm run type-check
```

### Code Formatting
```bash
npm run format
```

## Performance Tips

1. **Memoize Components**
```typescript
export const MyComponent = React.memo(({ data }: Props) => {
  return <div>{data}</div>;
});
```

2. **Memoize Callbacks**
```typescript
const handleClick = useCallback(() => {
  // handler
}, [dependencies]);
```

3. **Lazy Load Routes**
```typescript
const MyPage = dynamic(() => import('./MyPage'), {
  loading: () => <LoadingSpinner />,
});
```

4. **Image Optimization**
```typescript
import Image from 'next/image';

<Image
  src="/path/to/image.jpg"
  alt="Description"
  width={400}
  height={300}
/>
```

## API Integration

### Common API Patterns

**GET Request**
```typescript
const api = getApiClient();
api.get('/endpoint').then(res => res.data);
```

**POST Request**
```typescript
api.post('/endpoint', { data }).then(res => res.data);
```

**Error Handling**
```typescript
.catch(error => {
  if (error.response?.status === 401) {
    // Unauthorized - handle redirect
  }
  throw error;
});
```

## Useful VS Code Extensions

- ESLint
- Prettier - Code Formatter
- Tailwind CSS IntelliSense
- TypeScript Vue Plugin
- REST Client (for testing APIs)
- Thunder Client (API testing)

## Common Issues and Solutions

### Issue: NextAuth token not persisting
**Solution**: Check localStorage is enabled, verify STORAGE_KEYS constants

### Issue: API calls return 401
**Solution**: Verify token is present in localStorage, check token expiration

### Issue: Styles not applying
**Solution**: Restart dev server, clear .next folder, rebuild

### Issue: Type errors in new files
**Solution**: Ensure import paths use `@/` alias, add proper exports to index files

## File Organization Best Practices

```
If a feature is used in multiple places:
├── Create a component in src/components/[FeatureName]/
├── Create hooks in src/hooks/ (if needed)
├── Create services in src/services/ (if API-related)
└── Create types in src/types/index.ts

If a feature is used only in one page:
├── Create component locally next to page
└── Or keep in src/components/ if it might be reused
```

## Deployment Checklist

- [ ] All tests pass: `npm test`
- [ ] No lint errors: `npm run lint`
- [ ] No type errors: `npm run type-check`
- [ ] Environment variables set correctly
- [ ] API URL points to production backend
- [ ] No console errors in development mode
- [ ] Performance acceptable (check Lighthouse)
- [ ] Mobile responsive (test on device)
- [ ] All features tested in browser

## Next Steps

1. Implement remaining component files
2. Add authentication flow
3. Create pages for main features
4. Add more validation rules
5. Implement error handling throughout
6. Add loading states
7. Write tests for components
8. Optimize performance
9. Deploy to Vercel or hosting platform

## Resources

- [Next.js Documentation](https://nextjs.org/docs)
- [React Documentation](https://react.dev)
- [TypeScript Documentation](https://www.typescriptlang.org/docs/)
- [Tailwind CSS Documentation](https://tailwindcss.com/docs)
- [React Query Documentation](https://tanstack.com/query/latest)
- [Axios Documentation](https://axios-http.com/docs/intro)
