import React from 'react';
import { REACTION_TYPES } from '@/utils/constants';
import { ReactionType } from '@/types';

interface ReactionButtonsProps {
  onReact: (type: ReactionType) => void;
  disabled?: boolean;
  userReaction?: ReactionType | null;
  showCounts?: boolean;
  counts?: Record<ReactionType, number>;
}

export function ReactionButtons({
  onReact,
  disabled = false,
  userReaction,
  showCounts = false,
  counts
}: ReactionButtonsProps) {
  return (
    <div className="flex flex-wrap gap-2">
      {Object.entries(REACTION_TYPES).map(([key, config]) => {
        const isActive = userReaction === key;
        const count = counts?.[key as ReactionType] || 0;

        return (
          <button
            key={key}
            onClick={() => onReact(key as ReactionType)}
            disabled={disabled}
            className={`
              flex items-center space-x-2 px-4 py-2 rounded-full text-sm font-medium transition-all duration-200
              ${isActive
                ? 'bg-blue-100 dark:bg-blue-900/30 text-blue-700 dark:text-blue-300 border border-blue-200 dark:border-blue-800'
                : 'bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-600 border border-transparent'
              }
              ${disabled ? 'opacity-50 cursor-not-allowed' : 'hover:scale-105 active:scale-95'}
            `}
          >
            <span className="text-lg">{config.emoji}</span>
            <span className="hidden sm:inline">{config.label}</span>
            {showCounts && count > 0 && (
              <span className={`text-xs ${isActive ? 'text-blue-600 dark:text-blue-400' : 'text-gray-500 dark:text-gray-400'}`}>
                {count}
              </span>
            )}
          </button>
        );
      })}
    </div>
  );
}
