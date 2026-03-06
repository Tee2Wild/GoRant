import React, { useState } from 'react';
import Head from 'next/head';
import Link from 'next/link';
import { useRegister } from '@/services/auth';
import { useAuthContext } from '@/context/AuthContext';
import { useRouter } from 'next/router';
import {
  validateUsername,
  validateEmail,
  validatePassword,
  validateDisplayName,
} from '@/utils/validation';

export default function RegisterPage() {
  const router = useRouter();
  const { setUser, setToken } = useAuthContext();
  const registerMutation = useRegister();

  const [formData, setFormData] = useState({
    username: '',
    email: '',
    password: '',
    displayName: '',
  });
  const [errors, setErrors] = useState<Record<string, string>>({});

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const { name, value } = e.target;
    setFormData((prev) => ({ ...prev, [name]: value }));
    if (errors[name]) {
      setErrors((prev) => ({ ...prev, [name]: '' }));
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();

    const newErrors: Record<string, string> = {};

    const usernameValidation = validateUsername(formData.username);
    if (!usernameValidation.valid) {
      newErrors.username = usernameValidation.error || 'Invalid username';
    }

    const emailValidation = validateEmail(formData.email);
    if (!emailValidation.valid) {
      newErrors.email = emailValidation.error || 'Invalid email';
    }

    const passwordValidation = validatePassword(formData.password);
    if (!passwordValidation.valid) {
      newErrors.password = passwordValidation.error || 'Invalid password';
    }

    if (formData.displayName) {
      const displayNameValidation = validateDisplayName(formData.displayName);
      if (!displayNameValidation.valid) {
        newErrors.displayName = displayNameValidation.error || 'Invalid display name';
      }
    }

    if (Object.keys(newErrors).length > 0) {
      setErrors(newErrors);
      return;
    }

    try {
      const response = await registerMutation.mutateAsync({
        username: formData.username,
        email: formData.email,
        password: formData.password,
        display_name: formData.displayName || formData.username,
      });

      setUser(response.data.user);
      setToken(response.data.token);
      router.push('/');
    } catch (err: any) {
      setErrors({
        submit: err.response?.data?.message || 'Registration failed',
      });
    }
  };

  return (
    <>
      <Head>
        <title>Register - GoRant</title>
      </Head>

      <div className="container-main flex-center min-h-screen">
        <div className="card w-full max-w-md p-8">
          <h1 className="text-2xl font-bold mb-6 text-center">Join GoRant</h1>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label htmlFor="username" className="block text-sm font-medium mb-1">
                Username
              </label>
              <input
                type="text"
                id="username"
                name="username"
                value={formData.username}
                onChange={handleChange}
                placeholder="your_username"
                className="input"
              />
              {errors.username && <p className="text-red-600 text-sm mt-1">{errors.username}</p>}
            </div>

            <div>
              <label htmlFor="email" className="block text-sm font-medium mb-1">
                Email
              </label>
              <input
                type="email"
                id="email"
                name="email"
                value={formData.email}
                onChange={handleChange}
                placeholder="you@example.com"
                className="input"
              />
              {errors.email && <p className="text-red-600 text-sm mt-1">{errors.email}</p>}
            </div>

            <div>
              <label htmlFor="displayName" className="block text-sm font-medium mb-1">
                Display Name (Optional)
              </label>
              <input
                type="text"
                id="displayName"
                name="displayName"
                value={formData.displayName}
                onChange={handleChange}
                placeholder="Your Name"
                className="input"
              />
              {errors.displayName && (
                <p className="text-red-600 text-sm mt-1">{errors.displayName}</p>
              )}
            </div>

            <div>
              <label htmlFor="password" className="block text-sm font-medium mb-1">
                Password
              </label>
              <input
                type="password"
                id="password"
                name="password"
                value={formData.password}
                onChange={handleChange}
                placeholder="••••••••"
                className="input"
              />
              {errors.password && <p className="text-red-600 text-sm mt-1">{errors.password}</p>}
            </div>

            {errors.submit && <p className="text-red-600 text-sm">{errors.submit}</p>}

            <button
              type="submit"
              disabled={registerMutation.isLoading}
              className="btn-primary w-full"
            >
              {registerMutation.isLoading ? 'Creating account...' : 'Create Account'}
            </button>
          </form>

          <p className="text-center text-sm text-gray-600 dark:text-gray-400 mt-4">
            Already have an account?{' '}
            <Link href="/login" className="text-primary-600 hover:text-primary-700">
              Sign in
            </Link>
          </p>
        </div>
      </div>
    </>
  );
}
