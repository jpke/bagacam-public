import path from 'path';
import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig(({ mode }) => {
    const env = loadEnv(mode, '.', '');
    return {
      server: {
        port: 5173,
        host: '0.0.0.0',
        proxy: {
          '/api': {
            target: 'http://localhost:3002',
            changeOrigin: true,
          },
          '/v1': {
            target: 'http://localhost:3002',
            changeOrigin: true,
          }
        }
      },
      plugins: [react()],
      define: {
        'import.meta.env.VITE_API_ENDPOINT': JSON.stringify(env.VITE_API_ENDPOINT || ''),
        'import.meta.env.VITE_KVS_STREAM_NAME': JSON.stringify(env.VITE_KVS_STREAM_NAME || 'raspberry-pi-stream'),
      },
      resolve: {
        alias: {
          '@': path.resolve(__dirname, '.'),
        }
      },
      build: {
        outDir: 'dist',
        sourcemap: true,
      }
    };
});
