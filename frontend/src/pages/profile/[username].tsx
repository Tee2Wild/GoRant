import React from 'react';
import Head from 'next/head';
import { useRouter } from 'next/router';
import { useGetUserByUsername, useGetUserStats } from '@/services/users';

export default function ProfilePage() {
  const router = useRouter();
  const { username } = router.query;

  const { data: user, isLoading } = useGetUserByUsername(username as string);
  const { data: stats } = useGetUserStats(user?.id || 0);

  if (isLoading) {
    return (
      <div className="container-main flex-center min-h-screen">
        <p>Loading...</p>
      </div>
    );
  }

  if (!user) {
    return (
      <div className="container-main flex-center min-h-screen">
        <p>User not found</p>
      </div>
    );
  }

  return (
    <>
      <Head>
        <title>{user.display_name} - GoRant</title>
      </Head>

      <main className="container-main py-8">
        <div className="card p-6 mb-6">
          <h1 className="text-3xl font-bold mb-2">{user.display_name}</h1>
          <p className="text-gray-600 dark:text-gray-400 mb-4">@{user.username}</p>
          {user.bio && <p className="mb-4">{user.bio}</p>}

          {stats && (
            <div className="grid grid-cols-3 gap-4 mt-6">
              <div className="text-center">
                <p className="text-2xl font-bold">{stats.rants_count}</p>
                <p className="text-sm text-gray-600 dark:text-gray-400">Rants</p>
              </div>
              <div className="text-center">
                <p className="text-2xl font-bold">{stats.comments_count}</p>
                <p className="text-sm text-gray-600 dark:text-gray-400">Comments</p>
              </div>
              <div className="text-center">
                <p className="text-2xl font-bold">{stats.followers_count}</p>
                <p className="text-sm text-gray-600 dark:text-gray-400">Followers</p>
              </div>
            </div>
          )}
        </div>
      </main>
    </>
  );
}
