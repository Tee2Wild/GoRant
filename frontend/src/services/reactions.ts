import { useQuery, useMutation } from '@tanstack/react-query';
import getApiClient from './api';
import { Reaction, ReactionSummary, ReactionType } from '@/types';

const reactionsAPI = {
  add: (data: { rant_id?: number; comment_id?: number; reaction_type: ReactionType }) =>
    getApiClient().post<Reaction>('/reactions', data),
  remove: (id: number) => getApiClient().delete(`/reactions/${id}`),
  getSummary: (rantId?: number, commentId?: number) => {
    const params = rantId ? `?rant_id=${rantId}` : `?comment_id=${commentId}`;
    return getApiClient().get<ReactionSummary>(`/reactions/summary${params}`);
  },
};

export function useAddReaction() {
  return useMutation({
    mutationFn: (data: {
      rant_id?: number;
      comment_id?: number;
      reaction_type: ReactionType;
    }) => reactionsAPI.add(data).then((res) => res.data),
  });
}

export function useRemoveReaction() {
  return useMutation({
    mutationFn: (id: number) => reactionsAPI.remove(id),
  });
}

export function useGetReactionSummary(rantId?: number, commentId?: number) {
  return useQuery({
    queryKey: ['reactionSummary', rantId, commentId],
    queryFn: () => reactionsAPI.getSummary(rantId, commentId).then((res) => res.data),
    enabled: !!(rantId || commentId),
  });
}
