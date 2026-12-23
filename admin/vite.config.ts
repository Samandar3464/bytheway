import react from '@vitejs/plugin-react';
import { loadEnv } from 'vite';
import { defineConfig } from 'vitest/config';

export default defineConfig(({ mode }) => {
  const { BACKEND_URL = 'http://localhost:8081' } = loadEnv(mode, import.meta.dirname, 'BACKEND');
  return {
    plugins: [react()],
    server: {
      port: 5173,
      // Telegram localhost'ni qabul qilmaydi, shuning uchun kirish ngrok manzili orqali sinaladi
      allowedHosts: ['.ngrok-free.app', '.ngrok-free.dev'],
      proxy: {
        '/api': BACKEND_URL,
        '/ws': { target: BACKEND_URL, ws: true },
      },
    },
    test: {
      environment: 'jsdom',
      setupFiles: './src/test/setup.ts',
      restoreMocks: true,
    },
  };
});
