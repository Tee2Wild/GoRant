import React from 'react';
import { Rant } from '@/types';
import { formatRelativeTime } from '@/utils/formatting';
import Link from 'next/link';
import { ReactionButtons } from '@/components/Reactions/ReactionButtons';
import { REACTION_TYPES } from '@/utils/constants';

interface RantCardProps {
  rant: Rant;
  onDelete?: (id: number) => void;
  onReact?: (rantId: number, reactionType: string) => void;
  showReactions?: boolean;
}

export function RantCard({ rant, onDelete, onReact, showReactions = true }: RantCardProps) {
  const handleReaction = (reactionType: string) => {
    if (onReact) {
      onReact(rant.id, reactionType);
    }
  };

  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-200 dark:border-gray-700 p-6 mb-4 hover:shadow-md dark:hover:shadow-lg transition-all duration-200">
      {/* Header */}
      <div className="flex items-start justify-between mb-4">
        <div className="flex items-center space-x-3">
          <div className="w-10 h-10 bg-gradient-to-br from-blue-500 to-purple-600 rounded-full flex items-center justify-center text-white font-semibold">
            {rant.is_anonymous ? 'A' : rant.user.display_name.charAt(0).toUpperCase()}
          </div>
          <div>
            <Link href={rant.is_anonymous ? '#' : `/profile/${rant.user.username}`}>
              <h3 className="font-semibold text-gray-900 dark:text-white hover:text-blue-600 dark:hover:text-blue-400 transition-colors cursor-pointer">
                {rant.is_anonymous ? 'Anonymous' : rant.user.display_name}
              </h3>
            </Link>
            <p className="text-sm text-gray-500 dark:text-gray-400">
              {rant.is_anonymous ? 'Anonymous' : `@${rant.user.username}`} • {formatRelativeTime(rant.created_at)}
            </p>
          </div>
        </div>

        {rant.is_rant_of_day && (
          <div className="flex items-center space-x-1 bg-yellow-100 dark:bg-yellow-900/30 text-yellow-800 dark:text-yellow-300 px-3 py-1 rounded-full text-xs font-medium">
            <span>⭐</span>
            <span>Rant of the Day</span>
          </div>
        )}
      </div>

      {/* Content */}
      <div className="mb-4">
        <Link href={`/rant/${rant.id}`}>
          <p className="text-gray-800 dark:text-gray-200 leading-relaxed hover:text-blue-600 dark:hover:text-blue-400 transition-colors cursor-pointer">
            {rant.content}
          </p>
        </Link>
      </div>

      {/* Reactions */}
      {showReactions && (
        <div className="mb-4">
          <ReactionButtons
            onReact={handleReaction}
            userReaction={rant.user_reaction}
          />
        </div>
      )}

      {/* Stats and Actions */}
      <div className="flex items-center justify-between pt-4 border-t border-gray-100 dark:border-gray-700">
        <div className="flex items-center space-x-6 text-sm text-gray-500 dark:text-gray-400">
          <Link href={`/rant/${rant.id}`} className="flex items-center space-x-2 hover:text-blue-600 dark:hover:text-blue-400 transition-colors">
            <span>💬</span>
            <span>{rant.comment_count} {rant.comment_count === 1 ? 'comment' : 'comments'}</span>
          </Link>

          <div className="flex items-center space-x-2">
            <span>❤️</span>
            <span>{rant.reaction_count} {rant.reaction_count === 1 ? 'reaction' : 'reactions'}</span>
          </div>
        </div>

        {onDelete && (
          <button
            onClick={() => onDelete(rant.id)}
            className="text-red-500 hover:text-red-600 dark:text-red-400 dark:hover:text-red-300 text-sm font-medium transition-colors"
          >
            Delete
          </button>
        )}
      </div>
    </div>
  );
}
