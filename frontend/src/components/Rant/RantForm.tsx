import React, { useState } from 'react';
import { useCreateRant } from '@/services/rants';
import { validateRantContent } from '@/utils/validation';
import { CHAR_LIMITS } from '@/utils/constants';

interface RantFormProps {
  onSuccess?: () => void;
}

export function RantForm({ onSuccess }: RantFormProps) {
  const [content, setContent] = useState('');
  const [isAnonymous, setIsAnonymous] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const createRantMutation = useCreateRant();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    const validation = validateRantContent(content);
    if (!validation.valid) {
      setError(validation.error || 'Invalid rant');
      return;
    }

    try {
      await createRantMutation.mutateAsync({
        content,
        is_anonymous: isAnonymous,
      });

      setContent('');
      setIsAnonymous(false);
      onSuccess?.();
    } catch (err: any) {
      setError(err.response?.data?.message || 'Failed to create rant');
    }
  };

  const remainingChars = CHAR_LIMITS.RANT - content.length;

  return (
    <form onSubmit={handleSubmit} className="card p-6 mb-6">
      <h2 className="text-xl font-bold mb-4">Share Your Rant</h2>

      <textarea
        value={content}
        onChange={(e) => setContent(e.target.value)}
        placeholder="What's on your mind?"
        maxLength={CHAR_LIMITS.RANT}
        className="input mb-4 min-h-24 resize-none"
      />

      <div className="flex items-center justify-between mb-4">
        <label className="flex items-center">
          <input
            type="checkbox"
            checked={isAnonymous}
            onChange={(e) => setIsAnonymous(e.target.checked)}
            className="mr-2"
          />
          <span className="text-sm">Post anonymously</span>
        </label>
        <span className={`text-sm ${remainingChars < 50 ? 'text-yellow-600' : 'text-gray-600'}`}>
          {remainingChars} characters left
        </span>
      </div>

      {error && <p className="text-red-600 text-sm mb-4">{error}</p>}

      <button
        type="submit"
        disabled={createRantMutation.isLoading || content.length === 0}
        className="btn-primary"
      >
        {createRantMutation.isLoading ? 'Posting...' : 'Post Rant'}
      </button>
    </form>
  );
}
