import React from 'react';
import Link from 'next/link';
import { User, UserStats } from '@/types';
import { formatRelativeTime } from '@/utils/formatting';

interface UserProfileProps {
  user: User;
  stats?: UserStats;
  isOwnProfile?: boolean;
  onEditProfile?: () => void;
  onFollow?: () => void;
  onUnfollow?: () => void;
  isFollowing?: boolean;
  followersCount?: number;
  followingCount?: number;
}

export function UserProfile({
  user,
  stats,
  isOwnProfile = false,
  onEditProfile,
  onFollow,
  onUnfollow,
  isFollowing = false,
  followersCount = 0,
  followingCount = 0
}: UserProfileProps) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-xl shadow-sm border border-gray-200 dark:border-gray-700 overflow-hidden">
      {/* Cover Photo Placeholder */}
      <div className="h-32 bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500"></div>

      {/* Profile Content */}
      <div className="px-6 pb-6">
        {/* Avatar and Basic Info */}
        <div className="flex flex-col sm:flex-row sm:items-end sm:justify-between -mt-16 mb-4">
          <div className="flex flex-col sm:flex-row sm:items-end space-y-4 sm:space-y-0 sm:space-x-6">
            {/* Avatar */}
            <div className="relative">
              <div className="w-32 h-32 bg-gradient-to-br from-blue-500 to-purple-600 rounded-full border-4 border-white dark:border-gray-800 flex items-center justify-center text-white text-4xl font-bold shadow-lg">
                {user.display_name.charAt(0).toUpperCase()}
              </div>
              {user.avatar_url && (
                <img
                  src={user.avatar_url}
                  alt={`${user.display_name}'s avatar`}
                  className="absolute inset-0 w-32 h-32 rounded-full object-cover border-4 border-white dark:border-gray-800"
                />
              )}
            </div>

            {/* User Info */}
            <div className="sm:pb-4">
              <h1 className="text-2xl font-bold text-gray-900 dark:text-white mb-1">
                {user.display_name}
              </h1>
              <p className="text-gray-500 dark:text-gray-400 mb-2">
                @{user.username}
              </p>
              {user.bio && (
                <p className="text-gray-700 dark:text-gray-300 max-w-md">
                  {user.bio}
                </p>
              )}
            </div>
          </div>

          {/* Action Button */}
          <div className="mt-4 sm:mt-0">
            {isOwnProfile ? (
              <button
                onClick={onEditProfile}
                className="px-6 py-2 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 text-gray-900 dark:text-white rounded-lg font-medium transition-colors"
              >
                Edit Profile
              </button>
            ) : (
              <button
                onClick={isFollowing ? onUnfollow : onFollow}
                className={`px-6 py-2 rounded-lg font-medium transition-colors ${
                  isFollowing
                    ? 'bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 text-gray-900 dark:text-white'
                    : 'bg-blue-600 hover:bg-blue-700 text-white'
                }`}
              >
                {isFollowing ? 'Following' : 'Follow'}
              </button>
            )}
          </div>
        </div>

        {/* Stats */}
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-6">
          <div className="text-center">
            <div className="text-2xl font-bold text-gray-900 dark:text-white">
              {stats?.rant_count || 0}
            </div>
            <div className="text-sm text-gray-500 dark:text-gray-400">
              Rants
            </div>
          </div>

          <div className="text-center">
            <div className="text-2xl font-bold text-gray-900 dark:text-white">
              {stats?.comment_count || 0}
            </div>
            <div className="text-sm text-gray-500 dark:text-gray-400">
              Comments
            </div>
          </div>

          <div className="text-center">
            <div className="text-2xl font-bold text-gray-900 dark:text-white">
              {followersCount}
            </div>
            <div className="text-sm text-gray-500 dark:text-gray-400">
              Followers
            </div>
          </div>

          <div className="text-center">
            <div className="text-2xl font-bold text-gray-900 dark:text-white">
              {followingCount}
            </div>
            <div className="text-sm text-gray-500 dark:text-gray-400">
              Following
            </div>
          </div>
        </div>

        {/* Additional Info */}
        <div className="border-t border-gray-200 dark:border-gray-700 pt-4">
          <div className="flex items-center justify-between text-sm text-gray-500 dark:text-gray-400">
            <span>Joined {formatRelativeTime(user.created_at)}</span>
            {stats?.most_recent_rant && (
              <span>Last ranted {formatRelativeTime(stats.most_recent_rant)}</span>
            )}
          </div>
        </div>

        {/* Recent Activity Preview */}
        {stats && stats.rant_count > 0 && (
          <div className="mt-6">
            <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-3">
              Recent Activity
            </h3>
            <div className="space-y-3">
              <div className="flex items-center space-x-3 text-sm text-gray-600 dark:text-gray-400">
                <div className="w-2 h-2 bg-blue-500 rounded-full"></div>
                <span>Posted {stats.rant_count} rant{stats.rant_count !== 1 ? 's' : ''}</span>
              </div>
              <div className="flex items-center space-x-3 text-sm text-gray-600 dark:text-gray-400">
                <div className="w-2 h-2 bg-green-500 rounded-full"></div>
                <span>Received {stats.comment_count} comment{stats.comment_count !== 1 ? 's' : ''}</span>
              </div>
              <div className="flex items-center space-x-3 text-sm text-gray-600 dark:text-gray-400">
                <div className="w-2 h-2 bg-purple-500 rounded-full"></div>
                <span>Joined {formatRelativeTime(user.created_at)}</span>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}