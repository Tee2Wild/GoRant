import React, { useState } from 'react';
import { Comment } from '@/types';
import { CommentCard } from './Comment/CommentCard';
import { CommentForm } from './Comment/CommentForm';
import { useAuth } from '@/hooks/useAuth';

interface CommentSectionProps {
  rantId: number;
  comments: Comment[];
  onAddComment: (rantId: number, content: string, isAnonymous: boolean) => Promise<void>;
  onDeleteComment?: (commentId: number) => Promise<void>;
  onReactToComment?: (commentId: number, reactionType: string) => Promise<void>;
  loading?: boolean;
}

export function CommentSection({
  rantId,
  comments,
  onAddComment,
  onDeleteComment,
  onReactToComment,
  loading = false
}: CommentSectionProps) {
  const { isAuthenticated } = useAuth();
  const [showCommentForm, setShowCommentForm] = useState(false);

  const handleAddComment = async (content: string, isAnonymous: boolean) => {
    await onAddComment(rantId, content, isAnonymous);
    setShowCommentForm(false);
  };

  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-200 dark:border-gray-700 overflow-hidden">
      {/* Header */}
      <div className="px-6 py-4 border-b border-gray-200 dark:border-gray-700">
        <div className="flex items-center justify-between">
          <h3 className="text-lg font-semibold text-gray-900 dark:text-white">
            Comments ({comments.length})
          </h3>

          {isAuthenticated && !showCommentForm && (
            <button
              onClick={() => setShowCommentForm(true)}
              className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium rounded-lg transition-colors"
            >
              Add Comment
            </button>
          )}
        </div>
      </div>

      {/* Comment Form */}
      {showCommentForm && (
        <div className="px-6 py-4 border-b border-gray-200 dark:border-gray-700 bg-gray-50 dark:bg-gray-800/50">
          <CommentForm
            onSubmit={handleAddComment}
            onCancel={() => setShowCommentForm(false)}
            loading={loading}
          />
        </div>
      )}

      {/* Comments List */}
      <div className="divide-y divide-gray-200 dark:divide-gray-700">
        {comments.length === 0 ? (
          <div className="px-6 py-8 text-center">
            <div className="text-gray-400 dark:text-gray-500 mb-2">
              <svg className="w-12 h-12 mx-auto mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1.5} d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z" />
              </svg>
            </div>
            <p className="text-gray-500 dark:text-gray-400 text-sm">
              No comments yet. Be the first to share your thoughts!
            </p>
          </div>
        ) : (
          comments.map((comment) => (
            <div key={comment.id} className="px-6 py-4">
              <CommentCard
                comment={comment}
                onDelete={onDeleteComment}
                onReact={onReactToComment}
              />
            </div>
          ))
        )}
      </div>

      {/* Load More Button (if needed) */}
      {comments.length > 0 && comments.length >= 20 && (
        <div className="px-6 py-4 border-t border-gray-200 dark:border-gray-700 text-center">
          <button className="text-blue-600 dark:text-blue-400 hover:text-blue-700 dark:hover:text-blue-300 text-sm font-medium transition-colors">
            Load more comments
          </button>
        </div>
      )}
    </div>
  );
}