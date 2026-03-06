import React from 'react';
import { useGetComments, useDeleteComment } from '@/services/comments';
import { CommentCard } from './CommentCard';
import { LoadingSpinner } from '@/components/Common/LoadingSpinner';

interface CommentThreadProps {
  rantId: number;
  page?: number;
}

export function CommentThread({ rantId, page = 1 }: CommentThreadProps) {
  const { data, isLoading, error } = useGetComments(rantId, page);
  const deleteCommentMutation = useDeleteComment();

  const handleDelete = async (id: number) => {
    if (confirm('Are you sure you want to delete this comment?')) {
      try {
        await deleteCommentMutation.mutateAsync(id);
      } catch (err) {
        console.error('Failed to delete comment:', err);
      }
    }
  };

  if (isLoading) {
    return (
      <div className="flex-center py-8">
        <LoadingSpinner size="sm" />
      </div>
    );
  }

  if (error) {
    return (
      <p className="text-red-600 text-sm">Failed to load comments</p>
    );
  }

  if (!data?.data || data.data.length === 0) {
    return (
      <p className="text-gray-600 dark:text-gray-400 text-sm">No comments yet</p>
    );
  }

  return (
    <div className="mt-6">
      <h3 className="font-bold mb-4">Comments ({data.data.length})</h3>
      {data.data.map((comment) => (
        <CommentCard
          key={comment.id}
          comment={comment}
          onDelete={handleDelete}
        />
      ))}
    </div>
  );
}
