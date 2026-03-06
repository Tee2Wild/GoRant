import React from 'react';
import Head from 'next/head';
import { useGetDailyRant } from '@/services/daily';

export default function DailyPage() {
  const { data: dailyRant, isLoading } = useGetDailyRant();

  if (isLoading) {
    return (
      <div className="container-main flex-center min-h-screen">
        <p>Loading...</p>
      </div>
    );
  }

  if (!dailyRant) {
    return (
      <div className="container-main flex-center min-h-screen">
        <p>No daily rant today</p>
      </div>
    );
  }

  return (
    <>
      <Head>
        <title>Daily Rant - GoRant</title>
      </Head>

      <main className="container-main py-8">
        <h1 className="text-3xl font-bold mb-8">Today's Featured Rant</h1>
        <div className="card p-6">
          <h2 className="text-2xl font-bold mb-4">{dailyRant.user.display_name}</h2>
          <p className="text-lg mb-4">{dailyRant.content}</p>
          <div className="flex gap-4 text-sm text-gray-600 dark:text-gray-400">
            <span>{dailyRant.comment_count} comments</span>
            <span>{dailyRant.reaction_count} reactions</span>
          </div>
        </div>
      </main>
    </>
  );
}
