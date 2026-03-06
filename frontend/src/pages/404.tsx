import React from 'react';

export default function Custom404() {
  return (
    <div className="container-main flex-center min-h-screen flex-col">
      <h1 className="text-6xl font-bold mb-4">404</h1>
      <p className="text-xl text-gray-600 dark:text-gray-400 mb-8">Page not found</p>
      <a href="/" className="btn-primary">
        Back to Home
      </a>
    </div>
  );
}
