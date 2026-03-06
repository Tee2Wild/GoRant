import { useQuery, useMutation } from '@tanstack/react-query';
import getApiClient from './api';
import { User, UserStats } from '@/types';

const usersAPI = {
  getById: (id: number) => getApiClient().get<User>(`/users/${id}`),
  getByUsername: (username: string) =>
    getApiClient().get<User>(`/users?username=${username}`),
  update: (id: number, data: Partial<User>) =>
    getApiClient().put<User>(`/users/${id}`, data),
  getStats: (id: number) => getApiClient().get<UserStats>(`/users/${id}/stats`),
  delete: (id: number) => getApiClient().delete(`/users/${id}`),
};

export function useGetUser(id: number) {
  return useQuery({
    queryKey: ['user', id],
    queryFn: () => usersAPI.getById(id).then((res) => res.data),
  });
}

export function useGetUserByUsername(username: string) {
  return useQuery({
    queryKey: ['user', username],
    queryFn: () => usersAPI.getByUsername(username).then((res) => res.data),
    enabled: !!username,
  });
}

export function useUpdateUser() {
  return useMutation({
    mutationFn: ({ id, data }: { id: number; data: Partial<User> }) =>
      usersAPI.update(id, data).then((res) => res.data),
  });
}

export function useGetUserStats(id: number) {
  return useQuery({
    queryKey: ['userStats', id],
    queryFn: () => usersAPI.getStats(id).then((res) => res.data),
  });
}

export function useDeleteUser() {
  return useMutation({
    mutationFn: (id: number) => usersAPI.delete(id),
  });
}
