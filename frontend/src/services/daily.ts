import { useQuery } from '@tanstack/react-query';
import getApiClient from './api';
import { Rant } from '@/types';

const dailyAPI = {
  getCurrent: () => getApiClient().get<Rant>('/daily'),
  getHistory: (limit: number = 7) =>
    getApiClient().get<Rant[]>(`/daily/history?limit=${limit}`),
};

export function useGetDailyRant() {
  return useQuery({
    queryKey: ['dailyRant'],
    queryFn: () => dailyAPI.getCurrent().then((res) => res.data),
  });
}

export function useGetDailyHistory(limit: number = 7) {
  return useQuery({
    queryKey: ['dailyHistory', limit],
    queryFn: () => dailyAPI.getHistory(limit).then((res) => res.data),
  });
}
