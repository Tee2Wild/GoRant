import React, { useState } from 'react';
import { useAuth } from '@/hooks/useAuth';
import { CHAR_LIMITS } from '@/utils/constants';

interface PostRantBoxProps {
  onSubmit: (content: string, isAnonymous: boolean) => Promise<void>;
  loading?: boolean;
  placeholder?: string;
}

export function PostRantBox({ onSubmit, loading = false, placeholder = "What's on your mind?" }: PostRantBoxProps) {
  const { user, isAuthenticated } = useAuth();
  const [content, setContent] = useState('');
  const [isAnonymous, setIsAnonymous] = useState(false);
  const [isExpanded, setIsExpanded] = useState(false);

  const remainingChars = CHAR_LIMITS.RANT - content.length;
  const isOverLimit = remainingChars < 0;
  const canSubmit = content.trim().length > 0 && !isOverLimit && !loading;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!canSubmit) return;

    try {
      await onSubmit(content.trim(), isAnonymous);
      setContent('');
      setIsAnonymous(false);
      setIsExpanded(false);
    } catch (error) {
      // Error handling is done in the parent component
    }
  };

  const handleFocus = () => {
    if (!isAuthenticated) return;
    setIsExpanded(true);
  };

  const handleCancel = () => {
    setContent('');
    setIsAnonymous(false);
    setIsExpanded(false);
  };

  if (!isAuthenticated) {
    return (
      <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-200 dark:border-gray-700 p-6 mb-6">
        <div className="text-center">
          <div className="text-gray-400 dark:text-gray-500 mb-4">
            <svg className="w-16 h-16 mx-auto" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1.5} d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
            </svg>
          </div>
          <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-2">
            Share Your Rant
          </h3>
          <p className="text-gray-500 dark:text-gray-400 mb-4">
            Join the community and share what's bothering you today.
          </p>
          <a
            href="/login"
            className="inline-flex items-center px-6 py-3 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
          >
            Sign In to Rant
          </a>
        </div>
      </div>
    );
  }

  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-200 dark:border-gray-700 p-6 mb-6">
      <form onSubmit={handleSubmit}>
        {/* User Info */}
        <div className="flex items-center space-x-3 mb-4">
          <div className="w-10 h-10 bg-gradient-to-br from-blue-500 to-purple-600 rounded-full flex items-center justify-center text-white font-semibold">
            {user?.display_name?.charAt(0).toUpperCase() || 'U'}
          </div>
          <div>
            <p className="font-medium text-gray-900 dark:text-white">
              {user?.display_name}
            </p>
            <p className="text-sm text-gray-500 dark:text-gray-400">
              @{user?.username}
            </p>
          </div>
        </div>

        {/* Text Area */}
        <div className="mb-4">
          <textarea
            value={content}
            onChange={(e) => setContent(e.target.value)}
            onFocus={handleFocus}
            placeholder={placeholder}
            className={`
              w-full p-4 border border-gray-300 dark:border-gray-600 rounded-lg
              bg-gray-50 dark:bg-gray-700 text-gray-900 dark:text-white
              placeholder-gray-500 dark:placeholder-gray-400
              focus:ring-2 focus:ring-blue-500 focus:border-transparent
              resize-none transition-all duration-200
              ${isExpanded ? 'min-h-[120px]' : 'min-h-[80px]'}
            `}
            rows={isExpanded ? 4 : 2}
            maxLength={CHAR_LIMITS.RANT + 50} // Allow some overflow for UX
          />

          {/* Character Counter */}
          <div className="flex justify-between items-center mt-2 text-sm">
            <div className={`flex items-center space-x-2 ${
              isOverLimit ? 'text-red-500' : remainingChars < 50 ? 'text-yellow-600 dark:text-yellow-400' : 'text-gray-500 dark:text-gray-400'
            }`}>
              <span>{remainingChars} characters remaining</span>
              {isOverLimit && (
                <span className="text-xs bg-red-100 dark:bg-red-900/30 text-red-700 dark:text-red-300 px-2 py-1 rounded">
                  Too long!
                </span>
              )}
            </div>

            {/* Anonymous Toggle */}
            <label className="flex items-center space-x-2 cursor-pointer">
              <input
                type="checkbox"
                checked={isAnonymous}
                onChange={(e) => setIsAnonymous(e.target.checked)}
                className="w-4 h-4 text-blue-600 bg-gray-100 border-gray-300 rounded focus:ring-blue-500 dark:focus:ring-blue-600 dark:ring-offset-gray-800 focus:ring-2 dark:bg-gray-700 dark:border-gray-600"
              />
              <span className="text-sm text-gray-700 dark:text-gray-300">Post anonymously</span>
            </label>
          </div>
        </div>

        {/* Action Buttons */}
        {isExpanded && (
          <div className="flex items-center justify-end space-x-3">
            <button
              type="button"
              onClick={handleCancel}
              className="px-4 py-2 text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700 rounded-lg transition-colors"
              disabled={loading}
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={!canSubmit}
              className={`
                px-6 py-2 font-medium rounded-lg transition-all duration-200
                ${canSubmit
                  ? 'bg-blue-600 hover:bg-blue-700 text-white shadow-sm hover:shadow-md'
                  : 'bg-gray-300 dark:bg-gray-600 text-gray-500 dark:text-gray-400 cursor-not-allowed'
                }
              `}
            >
              {loading ? (
                <div className="flex items-center space-x-2">
                  <div className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                  <span>Posting...</span>
                </div>
              ) : (
                'Share Rant'
              )}
            </button>
          </div>
        )}
      </form>
    </div>
  );
}