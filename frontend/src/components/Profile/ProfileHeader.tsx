import React from 'react';
import { User } from '@/types';
import { getInitials } from '@/utils/formatting';
import Link from 'next/link';

interface ProfileHeaderProps {
  user: User;
  isOwner?: boolean;
}

export function ProfileHeader({ user, isOwner }: ProfileHeaderProps) {
  return (
    <div className="card p-6 mb-6">
      <div className="flex items-start justify-between">
        <div className="flex items-center gap-4">
          <div className="w-20 h-20 rounded-full bg-primary-600 flex-center text-white text-2xl font-bold">
            {getInitials(user.display_name)}
          </div>
          <div>
            <h1 className="text-3xl font-bold">{user.display_name}</h1>
            <p className="text-gray-600 dark:text-gray-400">@{user.username}</p>
            {user.bio && <p className="mt-2">{user.bio}</p>}
          </div>
        </div>

        {isOwner && (
          <Link href={`/profile/${user.username}/edit`} className="btn-primary">
            Edit Profile
          </Link>
        )}
      </div>
    </div>
  );
}
