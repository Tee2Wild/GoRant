import { useQuery, useMutation } from '@tanstack/react-query';
import getApiClient from './api';
import { Comment } from '@/types';

const commentsAPI = {
  getByRant: (rantId: number, page: number = 1, limit: number = 20) =>
    getApiClient().get<any>(
      `/comments?rant_id=${rantId}&page=${page}&limit=${limit}`
    ),
  create: (data: { rant_id: number; content: string; is_anonymous: boolean }) =>
    getApiClient().post<Comment>('/comments', data),
  update: (id: number, content: string) =>
    getApiClient().put<Comment>(`/comments/${id}`, { content }),
  delete: (id: number) => getApiClient().delete(`/comments/${id}`),
};

export function useGetComments(rantId: number, page: number = 1) {
  return useQuery({
    queryKey: ['comments', rantId, page],
    queryFn: () => commentsAPI.getByRant(rantId, page).then((res) => res.data),
    enabled: !!rantId,
  });
}

export function useCreateComment() {
  return useMutation({
    mutationFn: (data: { rant_id: number; content: string; is_anonymous: boolean }) =>
      commentsAPI.create(data).then((res) => res.data),
  });
}

export function useUpdateComment() {
  return useMutation({
    mutationFn: ({ id, content }: { id: number; content: string }) =>
      commentsAPI.update(id, content).then((res) => res.data),
  });
}

export function useDeleteComment() {
  return useMutation({
    mutationFn: (id: number) => commentsAPI.delete(id),
  });
}
