import { defineConfig } from 'vite';

export default defineConfig({
  base: './',
  build: { chunkSizeWarningLimit: 700, outDir: 'static', emptyOutDir: true },
  server: {
    host: '0.0.0.0',
    allowedHosts: true,
    strictPort: true,
  },
});
