import { useMutation, useQuery, useInfiniteQuery } from '@tanstack/react-query';
import getApiClient from './api';
import { LoginRequest, RegisterRequest, LoginResponse, RegisterResponse, User } from '@/types';

const authAPI = {
  register: (data: RegisterRequest) => getApiClient().post<RegisterResponse>('/auth/register', data),
  login: (data: LoginRequest) => getApiClient().post<LoginResponse>('/auth/login', data),
  logout: () => getApiClient().post('/auth/logout'),
  getCurrentUser: () => getApiClient().get<User>('/auth/me'),
  refreshToken: (refreshToken: string) =>
    getApiClient().post('/auth/refresh', { refreshToken }),
};

export function useRegister() {
  return useMutation({
    mutationFn: (data: RegisterRequest) => authAPI.register(data),
  });
}

export function useLogin() {
  return useMutation({
    mutationFn: (data: LoginRequest) => authAPI.login(data),
  });
}

export function useLogout() {
  return useMutation({
    mutationFn: () => authAPI.logout(),
  });
}

export function useGetCurrentUser() {
  return useQuery({
    queryKey: ['currentUser'],
    queryFn: () => authAPI.getCurrentUser().then((res) => res.data),
  });
}
