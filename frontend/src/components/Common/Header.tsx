import React from 'react';

export function Header({ title, subtitle }: { title: string; subtitle?: string }) {
  return (
    <div className="mb-8">
      <h1 className="text-3xl font-bold mb-2">{title}</h1>
      {subtitle && <p className="text-lg text-gray-600 dark:text-gray-400">{subtitle}</p>}
    </div>
  );
}
