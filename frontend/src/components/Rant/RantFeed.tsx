import React from 'react';
import { RantCard } from './RantCard';
import { useGetRants, useDeleteRant } from '@/services/rants';
import { LoadingSpinner } from '@/components/Common/LoadingSpinner';

interface RantFeedProps {
  page?: number;
  limit?: number;
}

export function RantFeed({ page = 1, limit = 20 }: RantFeedProps) {
  const { data, isLoading, error } = useGetRants(page, limit);
  const deleteRantMutation = useDeleteRant();

  const handleDelete = async (id: number) => {
    if (confirm('Are you sure you want to delete this rant?')) {
      try {
        await deleteRantMutation.mutateAsync(id);
      } catch (err) {
        console.error('Failed to delete rant:', err);
      }
    }
  };

  if (isLoading) {
    return (
      <div className="flex-center py-12">
        <LoadingSpinner />
      </div>
    );
  }

  if (error) {
    return (
      <div className="card p-6 text-center text-red-600">
        Failed to load rants
      </div>
    );
  }

  if (!data?.data || data.data.length === 0) {
    return (
      <div className="card p-6 text-center text-gray-600 dark:text-gray-400">
        No rants yet. Be the first to share!
      </div>
    );
  }

  return (
    <div>
      {data.data.map((rant) => (
        <RantCard key={rant.id} rant={rant} onDelete={handleDelete} />
      ))}
    </div>
  );
}
