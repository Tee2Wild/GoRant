import React from 'react';

export function Footer() {
  const currentYear = new Date().getFullYear();

  return (
    <footer className="border-t border-gray-200 dark:border-gray-700 bg-gray-50 dark:bg-gray-800 mt-16">
      <div className="container-main py-8">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-8 mb-8">
          <div>
            <h3 className="font-bold mb-4">GoRant</h3>
            <p className="text-sm text-gray-600 dark:text-gray-400">
              A supportive community for sharing your thoughts
            </p>
          </div>
          <div>
            <h4 className="font-bold mb-4">Quick Links</h4>
            <ul className="space-y-2 text-sm">
              <li>
                <a href="/" className="text-primary-600 hover:text-primary-700">
                  Home
                </a>
              </li>
              <li>
                <a href="/daily" className="text-primary-600 hover:text-primary-700">
                  Daily Rant
                </a>
              </li>
            </ul>
          </div>
          <div>
            <h4 className="font-bold mb-4">Contact</h4>
            <p className="text-sm text-gray-600 dark:text-gray-400">
              <a href="mailto:hello@gorant.com" className="text-primary-600 hover:text-primary-700">
                hello@gorant.com
              </a>
            </p>
          </div>
        </div>

        <div className="border-t border-gray-200 dark:border-gray-700 pt-8 text-center text-sm text-gray-600 dark:text-gray-400">
          <p>&copy; {currentYear} GoRant. All rights reserved.</p>
        </div>
      </div>
    </footer>
  );
}
