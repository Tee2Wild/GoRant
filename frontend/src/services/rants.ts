import { useQuery, useInfiniteQuery, useMutation } from '@tanstack/react-query';
import getApiClient from './api';
import { Rant } from '@/types';

const rantsAPI = {
  getAll: (page: number, limit: number) =>
    getApiClient().get<any>(`/rants?page=${page}&limit=${limit}`),
  getById: (id: number) => getApiClient().get<Rant>(`/rants/${id}`),
  create: (data: { content: string; is_anonymous: boolean }) =>
    getApiClient().post<Rant>('/rants', data),
  update: (id: number, content: string) =>
    getApiClient().put<Rant>(`/rants/${id}`, { content }),
  delete: (id: number) => getApiClient().delete(`/rants/${id}`),
  search: (query: string, page: number, limit: number) =>
    getApiClient().get(`/rants/search?q=${query}&page=${page}&limit=${limit}`),
};

export function useGetRants(page: number = 1, limit: number = 20) {
  return useQuery({
    queryKey: ['rants', page, limit],
    queryFn: () => rantsAPI.getAll(page, limit).then((res) => res.data),
  });
}

export function useGetRant(id: number) {
  return useQuery({
    queryKey: ['rant', id],
    queryFn: () => rantsAPI.getById(id).then((res) => res.data),
  });
}

export function useCreateRant() {
  return useMutation({
    mutationFn: (data: { content: string; is_anonymous: boolean }) =>
      rantsAPI.create(data).then((res) => res.data),
  });
}

export function useUpdateRant() {
  return useMutation({
    mutationFn: ({ id, content }: { id: number; content: string }) =>
      rantsAPI.update(id, content).then((res) => res.data),
  });
}

export function useDeleteRant() {
  return useMutation({
    mutationFn: (id: number) => rantsAPI.delete(id),
  });
}

export function useSearchRants() {
  return useInfiniteQuery({
    queryKey: ['searchRants'],
    queryFn: ({ pageParam = 1 }) =>
      rantsAPI.search('', pageParam as number, 20).then((res) => res.data),
    getNextPageParam: (lastPage) => {
      if (lastPage.pagination.page < lastPage.pagination.pages) {
        return lastPage.pagination.page + 1;
      }
      return undefined;
    },
    initialPageParam: 1,
  });
}
