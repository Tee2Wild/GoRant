import React, { useState } from 'react';
import Head from 'next/head';
import Link from 'next/link';
import { useLogin } from '@/services/auth';
import { useAuthContext } from '@/context/AuthContext';
import { useRouter } from 'next/router';
import { validateEmail, validatePassword } from '@/utils/validation';

export default function LoginPage() {
  const router = useRouter();
  const { setUser, setToken } = useAuthContext();
  const loginMutation = useLogin();

  const [formData, setFormData] = useState({
    email: '',
    password: '',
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

    const emailValidation = validateEmail(formData.email);
    if (!emailValidation.valid) {
      newErrors.email = emailValidation.error || 'Invalid email';
    }

    const passwordValidation = validatePassword(formData.password);
    if (!passwordValidation.valid) {
      newErrors.password = passwordValidation.error || 'Invalid password';
    }

    if (Object.keys(newErrors).length > 0) {
      setErrors(newErrors);
      return;
    }

    try {
      const response = await loginMutation.mutateAsync({
        email: formData.email,
        password: formData.password,
      });

      setUser(response.data.user);
      setToken(response.data.token);
      router.push('/');
    } catch (err: any) {
      setErrors({
        submit: err.response?.data?.message || 'Login failed',
      });
    }
  };

  return (
    <>
      <Head>
        <title>Login - GoRant</title>
      </Head>

      <div className="container-main flex-center min-h-screen">
        <div className="card w-full max-w-md p-8">
          <h1 className="text-2xl font-bold mb-6 text-center">Sign In to GoRant</h1>

          <form onSubmit={handleSubmit} className="space-y-4">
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
              disabled={loginMutation.isLoading}
              className="btn-primary w-full"
            >
              {loginMutation.isLoading ? 'Signing in...' : 'Sign In'}
            </button>
          </form>

          <p className="text-center text-sm text-gray-600 dark:text-gray-400 mt-4">
            Don't have an account?{' '}
            <Link href="/register" className="text-primary-600 hover:text-primary-700">
              Sign up
            </Link>
          </p>
        </div>
      </div>
    </>
  );
}
