import React, { useState } from 'react';
import { useCreateComment } from '@/services/comments';
import { validateCommentContent } from '@/utils/validation';
import { CHAR_LIMITS } from '@/utils/constants';

interface CommentFormProps {
  rantId: number;
  onSuccess?: () => void;
}

export function CommentForm({ rantId, onSuccess }: CommentFormProps) {
  const [content, setContent] = useState('');
  const [isAnonymous, setIsAnonymous] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const createCommentMutation = useCreateComment();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    const validation = validateCommentContent(content);
    if (!validation.valid) {
      setError(validation.error || 'Invalid comment');
      return;
    }

    try {
      await createCommentMutation.mutateAsync({
        rant_id: rantId,
        content,
        is_anonymous: isAnonymous,
      });

      setContent('');
      setIsAnonymous(false);
      onSuccess?.();
    } catch (err: any) {
      setError(err.response?.data?.message || 'Failed to post comment');
    }
  };

  const remainingChars = CHAR_LIMITS.COMMENT - content.length;

  return (
    <form onSubmit={handleSubmit} className="bg-gray-50 dark:bg-gray-800 p-4 rounded-lg mb-4">
      <textarea
        value={content}
        onChange={(e) => setContent(e.target.value)}
        placeholder="Add a supportive comment..."
        maxLength={CHAR_LIMITS.COMMENT}
        className="input mb-3 min-h-20 resize-none"
      />

      <div className="flex items-center justify-between mb-3">
        <label className="flex items-center">
          <input
            type="checkbox"
            checked={isAnonymous}
            onChange={(e) => setIsAnonymous(e.target.checked)}
            className="mr-2"
          />
          <span className="text-sm">Comment anonymously</span>
        </label>
        <span className={`text-sm ${remainingChars < 50 ? 'text-yellow-600' : 'text-gray-600'}`}>
          {remainingChars} characters left
        </span>
      </div>

      {error && <p className="text-red-600 text-sm mb-3">{error}</p>}

      <button
        type="submit"
        disabled={createCommentMutation.isLoading || content.length === 0}
        className="btn-primary text-sm"
      >
        {createCommentMutation.isLoading ? 'Posting...' : 'Post Comment'}
      </button>
    </form>
  );
}
