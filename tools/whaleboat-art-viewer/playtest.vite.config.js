import { createReadStream, statSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vite';

const configDirectory = fileURLToPath(new URL('.', import.meta.url));
const workspaceRoot = resolve(configDirectory, '../..');
const svgaAssets = new Map([
  ['/svga/spout.png', 'previews/whaleboat-svga-art-study.png'],
  ['/svga/sound-dive.png', 'previews/whaleboat-svga-states/sound-dive.png'],
  ['/svga/whale-hit.png', 'previews/whaleboat-svga-states/whale-hit.png'],
  ['/svga/whale-tow.png', 'previews/whaleboat-svga-states/whale-tow.png'],
  ['/svga/whale-exhausted.png', 'previews/whaleboat-svga-states/whale-exhausted.png'],
  ['/svga/line-cut.png', 'previews/whaleboat-svga-states/line-cut.png'],
  ['/svga/line-snapped.png', 'previews/whaleboat-svga-states/line-snapped.png'],
  ['/svga/capsized.png', 'previews/whaleboat-svga-states/capsized.png'],
  ['/svga/escaped.png', 'previews/whaleboat-svga-states/escaped.png'],
]);

export default defineConfig({
  base: '/',
  server: {
    host: '0.0.0.0',
    allowedHosts: true,
    strictPort: true,
  },
  plugins: [{
    name: 'workspace-playtest-assets',
    configureServer(server) {
      server.middlewares.use((request, response, next) => {
        const pathname = new URL(request.url ?? '/', 'http://vite.local').pathname;
        const assetPath = svgaAssets.get(pathname);
        if (assetPath) {
          const absolutePath = resolve(workspaceRoot, assetPath);
          try {
            const size = statSync(absolutePath).size;
            response.statusCode = 200;
            response.setHeader('Content-Type', 'image/png');
            response.setHeader('Content-Length', String(size));
            response.setHeader('Cache-Control', 'no-cache');
            createReadStream(absolutePath).pipe(response);
          } catch (error) {
            next(error);
          }
          return;
        }
        if (pathname === '/') {
          response.statusCode = 302;
          response.setHeader('Location', '/playtest.html');
          response.end();
          return;
        }
        next();
      });
    },
  }],
});
