import { useAuthContext } from '@/context/AuthContext';

export function useAuth() {
  const auth = useAuthContext();
  return {
    user: auth.user,
    token: auth.token,
    isLoading: auth.isLoading,
    isAuthenticated: auth.isAuthenticated,
    login: (user: any, token: string) => {
      auth.setUser(user);
      auth.setToken(token);
    },
    logout: auth.logout,
  };
}
