import { useCallback } from 'react';
import { useTheme } from '@/context/ThemeContext';

export function useThemeToggle() {
  const { theme, toggleTheme } = useTheme();

  const isDark = theme === 'dark';

  const setTheme = useCallback(
    (newTheme: 'light' | 'dark') => {
      if (newTheme !== theme) {
        toggleTheme();
      }
    },
    [theme, toggleTheme]
  );

  return {
    theme,
    isDark,
    toggleTheme,
    setTheme,
  };
}
