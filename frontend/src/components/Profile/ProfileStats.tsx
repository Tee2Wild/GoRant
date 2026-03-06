import React from 'react';
import { UserStats } from '@/types';

interface ProfileStatsProps {
  stats: UserStats;
}

export function ProfileStats({ stats }: ProfileStatsProps) {
  return (
    <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
      <div className="card p-4 text-center">
        <p className="text-3xl font-bold text-primary-600">{stats.rants_count}</p>
        <p className="text-sm text-gray-600 dark:text-gray-400">Rants</p>
      </div>
      <div className="card p-4 text-center">
        <p className="text-3xl font-bold text-primary-600">{stats.comments_count}</p>
        <p className="text-sm text-gray-600 dark:text-gray-400">Comments</p>
      </div>
      <div className="card p-4 text-center">
        <p className="text-3xl font-bold text-primary-600">{stats.followers_count}</p>
        <p className="text-sm text-gray-600 dark:text-gray-400">Followers</p>
      </div>
      <div className="card p-4 text-center">
        <p className="text-3xl font-bold text-primary-600">{stats.following_count}</p>
        <p className="text-sm text-gray-600 dark:text-gray-400">Following</p>
      </div>
    </div>
  );
}
