# Frontend Architecture - GoRant

Detailed guide for React components, state management, and frontend structure.

---

## Component Organization

### Atomic Design Principles

Components are organized using atomic design principles:

```
Atoms (basic) → Molecules (combinations) → Organisms (complex) → Templates (layouts)
```

---

## Component Breakdown

### **Atoms** - Basic Building Blocks

#### Form Elements
- `Button.tsx` - Reusable button component
  ```typescript
  interface ButtonProps {
    onClick: () => void;
    variant: 'primary' | 'secondary' | 'danger';
    disabled?: boolean;
    loading?: boolean;
    children: React.ReactNode;
  }
  ```

- `Input.tsx` - Text input field
  ```typescript
  interface InputProps {
    type: 'text' | 'email' | 'password' | 'number';
    placeholder?: string;
    value: string;
    onChange: (value: string) => void;
    error?: string;
    disabled?: boolean;
  }
  ```

- `TextArea.tsx` - Multi-line text input
- `Checkbox.tsx` - Checkbox component
- `RadioButton.tsx` - Radio button component

#### Display Elements
- `Avatar.tsx` - User profile picture
  ```typescript
  interface AvatarProps {
    src?: string;
    alt: string;
    size: 'sm' | 'md' | 'lg';
    fallback?: string;
  }
  ```

- `Badge.tsx` - Label/tag component
- `Spinner.tsx` - Loading indicator
- `Icon.tsx` - SVG icon wrapper
- `Text.tsx` - Typography component

---

### **Molecules** - Component Combinations

#### User Components
- `UserCard.tsx` - Display user info compactly
  ```typescript
  interface UserCardProps {
    user: User;
    onClick?: () => void;
  }
  ```

- `UserAvatar.tsx` - Avatar with username
- `UserBadge.tsx` - User badge with metadata

#### Form Components
- `FormField.tsx` - Input with label and error
- `PasswordField.tsx` - Password input with visibility toggle
- `SelectField.tsx` - Dropdown with options

#### Meta Components
- `Timestamp.tsx` - Formatted date/time
- `CharacterCounter.tsx` - Show remaining characters
- `LoadingPlaceholder.tsx` - Skeleton loader

#### Reaction Components
- `ReactionButton.tsx` - Individual reaction button
- `ReactionBadge.tsx` - Show reaction count

---

### **Organisms** - Complex Components

#### Authentication Forms
- `LoginForm.tsx` - Login form component
  ```typescript
  interface LoginFormProps {
    onSuccess: (token: string) => void;
    onError: (error: string) => void;
  }
  ```

- `RegisterForm.tsx` - Registration form
- `ChangePasswordForm.tsx` - Password change form

#### Rant Components
- `RantCard.tsx` - Display single rant
  ```typescript
  interface RantCardProps {
    rant: Rant;
    onDelete: (id: number) => void;
    onReact: (id: number, type: ReactionType) => void;
  }
  ```

- `RantForm.tsx` - Create/edit rant
- `RantFeed.tsx` - List of rants with pagination
- `RantDetail.tsx` - Full rant view with comments

#### Comment Components
- `CommentCard.tsx` - Single comment display
- `CommentForm.tsx` - Add comment form
- `CommentThread.tsx` - All comments for a rant

#### Profile Components
- `ProfileHeader.tsx` - User name, bio, avatar
- `ProfileStats.tsx` - User statistics
- `UserRants.tsx` - User's rant list
- `EditProfileForm.tsx` - Edit profile modal

#### Navigation Components
- `Navbar.tsx` - Top navigation bar
  ```typescript
  interface NavbarProps {
    user?: User;
    isAuthenticated: boolean;
    onLogout: () => void;
  }
  ```

- `Sidebar.tsx` - Side menu
- `NavLink.tsx` - Navigation link

#### Modals & Dialogs
- `Modal.tsx` - Generic modal wrapper
- `ConfirmDialog.tsx` - Confirmation dialog
- `NotificationToast.tsx` - Toast notification

---

### **Templates** - Page Layouts

- `AuthLayout.tsx` - For login/register pages
- `MainLayout.tsx` - Main app layout with navbar + sidebar
- `ProfileLayout.tsx` - Profile page layout
- `DailyLayout.tsx` - Rant of the day page layout

---

## State Management Architecture

### Context API Usage

#### AuthContext
```typescript
interface AuthContextType {
  user: User | null;
  token: string | null;
  isLoading: boolean;
  login: (email: string, password: string) => Promise<void>;
  register: (data: RegisterData) => Promise<void>;
  logout: () => void;
  updateUser: (data: Partial<User>) => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);
```

#### UserContext
```typescript
interface UserContextType {
  currentUser: User | null;
  fetchUser: (userId: number) => Promise<void>;
  updateProfile: (data: Partial<User>) => Promise<void>;
}
```

#### ThemeContext
```typescript
interface ThemeContextType {
  theme: 'light' | 'dark';
  toggleTheme: () => void;
}
```

---

### React Query / SWR Usage

Use React Query for:
- Fetching rant feed
- Paginated queries
- Comments and reactions
- User profile data

```typescript
// Example: Fetching rants
const fetchRants = (page: number) => {
  return fetch(`/api/rants?page=${page}`).then(r => r.json());
};

const { data, isLoading, error, fetchNextPage, hasNextPage } = useInfiniteQuery({
  queryKey: ['rants'],
  queryFn: ({ pageParam = 1 }) => fetchRants(pageParam),
  getNextPageParam: (lastPage) => lastPage.pagination.page + 1,
});
```

---

### Component State

Use `useState` for:
- Form inputs
- UI toggles (modals, dropdowns, etc.)
- Local loading states
- Temporary UI state

```typescript
// Example: Creating a rant
const [content, setContent] = useState('');
const [isAnonymous, setIsAnonymous] = useState(false);
const [isSubmitting, setIsSubmitting] = useState(false);
```

---

## Custom Hooks

### useAuth
```typescript
// Hook for accessing auth context
function useAuth() {
  const context = useContext(AuthContext);
  if (!context) throw new Error('useAuth must be used within AuthProvider');
  return context;
}
```

### useRants
```typescript
// Hook for fetching and managing rants
function useRants(options?: FetchOptions) {
  return useQuery({
    queryKey: ['rants', options],
    queryFn: () => fetchRants(options),
  });
}
```

### useFetch
```typescript
// Generic fetch hook
function useFetch<T>(url: string, deps?: any[]) {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  useEffect(() => {
    apiClient.get<T>(url)
      .then(res => setData(res.data))
      .catch(err => setError(err))
      .finally(() => setLoading(false));
  }, deps);

  return { data, loading, error };
}
```

### useLocalStorage
```typescript
// Hook for persisting state
function useLocalStorage<T>(key: string, initialValue: T) {
  const [storedValue, setStoredValue] = useState<T>(() => {
    try {
      const item = typeof window !== 'undefined' ? localStorage.getItem(key) : null;
      return item ? JSON.parse(item) : initialValue;
    } catch {
      return initialValue;
    }
  });

  const setValue = (value: T) => {
    try {
      setStoredValue(value);
      if (typeof window !== 'undefined') {
        localStorage.setItem(key, JSON.stringify(value));
      }
    } catch (error) {
      console.error(error);
    }
  };

  return [storedValue, setValue] as const;
}
```

---

## Services Layer

### API Client
```typescript
// services/api.ts
import axios from 'axios';

const client = axios.create({
  baseURL: process.env.NEXT_PUBLIC_API_URL,
  timeout: 10000,
});

// Add token to requests
client.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export default client;
```

### Auth Service
```typescript
// services/auth.ts
import client from './api';

export const authService = {
  register: (data: RegisterData) => client.post('/auth/register', data),
  login: (email: string, password: string) =>
    client.post('/auth/login', { email, password }),
  logout: () => client.post('/auth/logout'),
  getCurrentUser: () => client.get('/auth/me'),
  refreshToken: (refreshToken: string) =>
    client.post('/auth/refresh', { refreshToken }),
};
```

### Rants Service
```typescript
// services/rants.ts
import client from './api';

export const rantsService = {
  getAll: (page: number, limit: number) =>
    client.get(`/rants?page=${page}&limit=${limit}`),
  getById: (id: number) => client.get(`/rants/${id}`),
  create: (content: string, isAnonymous: boolean) =>
    client.post('/rants', { content, is_anonymous: isAnonymous }),
  update: (id: number, content: string) =>
    client.put(`/rants/${id}`, { content }),
  delete: (id: number) => client.delete(`/rants/${id}`),
  search: (query: string) => client.get(`/rants/search?q=${query}`),
};
```

---

## Page Structure

### Home/Feed Page (pages/index.tsx)
```
MainLayout
├── Navbar
├── Sidebar
├── Content
│   ├── RantForm (Create new rant)
│   ├── RantFeed
│   │   ├── RantCard 1
│   │   ├── RantCard 2
│   │   └── RantCard 3
│   └── Pagination Controls
└── Footer
```

### Rant Detail Page (pages/rant/[id].tsx)
```
MainLayout
├── Navbar
├── Sidebar
├── Content
│   ├── RantDetail
│   │   ├── RantCard
│   │   ├── ReactionButtons
│   │   └── CommentThread
│   │       ├── CommentForm
│   │       ├── CommentCard 1
│   │       ├── CommentCard 2
│   │       └── CommentCard 3
└── Footer
```

### Profile Page (pages/profile/[username].tsx)
```
MainLayout
├── Navbar
├── Sidebar
├── Content
│   ├── ProfileHeader
│   ├── ProfileStats
│   ├── EditProfileButton (if own profile)
│   └── UserRants
│       ├── RantCard 1
│       ├── RantCard 2
│       └── RantCard 3
└── Footer
```

### Daily Rant Page (pages/daily/index.tsx)
```
MainLayout
├── Navbar
├── Sidebar
├── Content
│   ├── Featured Rant
│   │   ├── Large RantCard
│   │   ├── Large ReactionButtons
│   │   └── CommentThread
│   └── Daily History
│       ├── Past RantCard 1
│       ├── Past RantCard 2
│       └── Past RantCard 3
└── Footer
```

---

## Error Handling

### Error Boundary
```typescript
// components/Common/ErrorBoundary.tsx
interface ErrorBoundaryState {
  hasError: boolean;
  error?: Error;
}

class ErrorBoundary extends React.Component<{ children: React.ReactNode }, ErrorBoundaryState> {
  constructor(props: { children: React.ReactNode }) {
    super(props);
    this.state = { hasError: false };
  }

  static getDerivedStateFromError(error: Error) {
    return { hasError: true, error };
  }

  componentDidCatch(error: Error, errorInfo: React.ErrorInfo) {
    console.error('Error caught by boundary:', error, errorInfo);
  }

  render() {
    if (this.state.hasError) {
      return <div>Something went wrong. Please refresh the page.</div>;
    }
    return this.props.children;
  }
}
```

### Global Error Handler
```typescript
// Create notification on API errors
client.interceptors.response.use(
  (response) => response,
  (error) => {
    const message = error.response?.data?.message || 'An error occurred';
    showNotification(message, 'error');
    return Promise.reject(error);
  }
);
```

---

## Tailwind CSS Integration

### Global Styles
```css
/* styles/globals.css */
@tailwind base;
@tailwind components;
@tailwind utilities;

/* Custom color variables */
:root {
  --primary: rgb(59, 130, 246); /* blue-500 */
  --secondary: rgb(107, 114, 128); /* gray-500 */
  --success: rgb(34, 197, 94); /* green-500 */
  --danger: rgb(239, 68, 68); /* red-500 */
  --warning: rgb(251, 146, 60); /* orange-500 */
}

@layer components {
  .btn-primary {
    @apply px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600;
  }
  
  .btn-secondary {
    @apply px-4 py-2 border border-gray-300 rounded-lg hover:bg-gray-50;
  }
}
```

### Component Styling Pattern
```typescript
// components/Rant/RantCard.tsx
export default function RantCard({ rant }: RantCardProps) {
  return (
    <div className="flex flex-col gap-4 p-4 border border-gray-200 rounded-lg hover:shadow-md transition-shadow">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-2">
          <Avatar src={rant.user.avatar_url} alt={rant.user.username} size="md" />
          <div className="flex flex-col">
            <span className="font-semibold">{rant.user.display_name}</span>
            <span className="text-sm text-gray-500">@{rant.user.username}</span>
          </div>
        </div>
        <Timestamp date={rant.created_at} />
      </div>

      {/* Content */}
      <p className="text-gray-800 leading-relaxed">{rant.content}</p>

      {/* Footer */}
      <div className="flex gap-4 text-gray-500">
        <button className="flex items-center gap-1 hover:text-blue-500">
          💬 {rant.comment_count}
        </button>
        <ReactionButtons rant={rant} />
      </div>
    </div>
  );
}
```

---

## Responsive Design

### Mobile-First Approach
```typescript
// Use Tailwind's responsive prefixes
<div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
  {/* Single column on mobile, 2 on tablet, 3 on desktop */}
</div>
```

### Breakpoints
- `sm`: 640px - Small devices
- `md`: 768px - Tablets
- `lg`: 1024px - Desktop
- `xl`: 1280px - Large desktop

---

## Performance Optimization

### Code Splitting
```typescript
// pages/rant/[id].tsx
import dynamic from 'next/dynamic';

const CommentThread = dynamic(() => import('@/components/Comment/CommentThread'), {
  loading: () => <LoadingSpinner />,
});
```

### Image Optimization
```typescript
import Image from 'next/image';

<Image
  src={avatarUrl}
  alt="User avatar"
  width={40}
  height={40}
  className="rounded-full"
/>
```

### Memoization
```typescript
// Prevent unnecessary re-renders
export default memo(RantCard, (prev, next) => {
  return prev.rant.id === next.rant.id;
});
```

---

## TypeScript Interfaces

```typescript
// types/index.ts

export interface User {
  id: number;
  username: string;
  email: string;
  display_name: string;
  bio: string;
  avatar_url: string;
  created_at: string;
}

export interface Rant {
  id: number;
  user_id: number;
  user: User;
  content: string;
  is_anonymous: boolean;
  created_at: string;
  updated_at: string;
  comment_count: number;
  reaction_count: number;
  reactions: ReactionSummary;
  user_reaction?: ReactionType;
  is_rant_of_day: boolean;
}

export interface Comment {
  id: number;
  rant_id: number;
  user_id: number;
  user: User;
  content: string;
  is_anonymous: boolean;
  created_at: string;
  updated_at: string;
  reaction_count: number;
  reactions: ReactionSummary;
}

export type ReactionType = 'supportive' | 'helpful' | 'funny' | 'inspiring';

export interface ReactionSummary {
  supportive: number;
  helpful: number;
  funny: number;
  inspiring: number;
}

export interface PaginatedResponse<T> {
  items: T[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    pages: number;
  };
}
```

---

## Testing Strategy

### Unit Tests (Jest + Vitest)
- Test utility functions
- Test hooks
- Test service functions

### Component Tests (React Testing Library)
- Test component rendering
- Test user interactions
- Test prop variations

### E2E Tests (Cypress or Playwright)
- Test user flows (register, login, create rant)
- Test full page interactions
- Test responsive behavior

