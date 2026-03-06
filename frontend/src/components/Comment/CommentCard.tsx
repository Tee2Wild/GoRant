import React from 'react';
import { Comment } from '@/types';
import { formatRelativeTime } from '@/utils/formatting';
import Link from 'next/link';

interface CommentCardProps {
  comment: Comment;
  onDelete?: (id: number) => void;
}

export function CommentCard({ comment, onDelete }: CommentCardProps) {
  return (
    <div className="border-l-4 border-primary-600 pl-4 py-3 mb-3 bg-gray-50 dark:bg-gray-800 rounded">
      <Link href={`/profile/${comment.user.username}`}>
        <h4 className="font-bold hover:text-primary-600">
          {comment.user.display_name}
        </h4>
      </Link>

      <p className="text-sm text-gray-600 dark:text-gray-400 mb-2">
        @{comment.user.username} • {formatRelativeTime(comment.created_at)}
      </p>

      <p className="text-sm mb-2">{comment.content}</p>

      <div className="flex gap-4 text-xs text-gray-600 dark:text-gray-400">
        <span>❤️ {comment.reaction_count}</span>
        {onDelete && (
          <button
            onClick={() => onDelete(comment.id)}
            className="text-red-600 hover:text-red-700 ml-auto"
          >
            Delete
          </button>
        )}
      </div>
    </div>
  );
}
