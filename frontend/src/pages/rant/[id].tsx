import React from 'react';
import Head from 'next/head';
import { useRouter } from 'next/router';
import { useGetRant, useDeleteRant } from '@/services/rants';

export default function RantDetailPage() {
  const router = useRouter();
  const { id } = router.query;
  const rantId = parseInt(id as string);

  const { data: rant, isLoading, error } = useGetRant(rantId);
  const deleteRantMutation = useDeleteRant();

  const handleDelete = async () => {
    if (confirm('Are you sure you want to delete this rant?')) {
      try {
        await deleteRantMutation.mutateAsync(rantId);
        router.push('/');
      } catch (err) {
        console.error('Failed to delete rant:', err);
      }
    }
  };

  if (isLoading) {
    return (
      <div className="container-main flex-center min-h-screen">
        <p>Loading...</p>
      </div>
    );
  }

  if (error || !rant) {
    return (
      <div className="container-main flex-center min-h-screen">
        <p>Rant not found</p>
      </div>
    );
  }

  return (
    <>
      <Head>
        <title>{rant.user.display_name}'s Rant - GoRant</title>
      </Head>

      <main className="container-main py-8">
        <div className="card p-6 mb-6">
          <div className="flex justify-between items-start mb-4">
            <h1 className="text-2xl font-bold">{rant.user.display_name}</h1>
            <button onClick={handleDelete} className="btn-ghost text-red-600">
              Delete
            </button>
          </div>

          <p className="text-gray-600 dark:text-gray-400 text-sm mb-4">
            {new Date(rant.created_at).toLocaleString()}
          </p>

          <p className="text-lg mb-4">{rant.content}</p>

          <div className="flex gap-4 text-sm text-gray-600 dark:text-gray-400">
            <span>{rant.comment_count} comments</span>
            <span>{rant.reaction_count} reactions</span>
          </div>
        </div>
      </main>
    </>
  );
}
