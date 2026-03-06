import React from 'react';
import Head from 'next/head';

export default function Home() {
  return (
    <>
      <Head>
        <title>GoRant - Share Your Thoughts</title>
        <meta name="description" content="GoRant - A supportive social media platform for sharing rants" />
      </Head>

      <main className="container-main py-8">
        <div className="flex-center min-h-screen flex-col">
          <h1 className="text-4xl font-bold mb-4">Welcome to GoRant</h1>
          <p className="text-xl text-gray-600 dark:text-gray-400 mb-8">
            A supportive community for sharing your thoughts
          </p>
          <div className="flex gap-4">
            <a href="/register" className="btn-primary">
              Get Started
            </a>
            <a href="/login" className="btn-ghost">
              Sign In
            </a>
          </div>
        </div>
      </main>
    </>
  );
}
