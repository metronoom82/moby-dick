import { createReadStream, statSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vite';

const configDirectory = fileURLToPath(new URL('.', import.meta.url));
const workspaceRoot = resolve(configDirectory, '../..');
const assets = new Map([
  ['/game2d/base.png', 'previews/whaleboat-concept-close.png'],
  ['/game2d/sound-dive.png', 'previews/whaleboat-svga-states/sound-dive.png'],
  ['/game2d/escaped.png', 'previews/whaleboat-svga-states/escaped.png'],
  ['/game2d/whale-hit.png', 'previews/whaleboat-svga-states/whale-hit.png'],
  ['/game2d/whale-tow.png', 'previews/whaleboat-svga-states/whale-tow.png'],
  ['/game2d/whale-exhausted.png', 'previews/whaleboat-svga-states/whale-exhausted.png'],
  ['/game2d/line-cut.png', 'previews/whaleboat-svga-states/line-cut.png'],
  ['/game2d/line-snapped.png', 'previews/whaleboat-svga-states/line-snapped.png'],
  ['/game2d/whale-sprite.png', 'assets/whaleboat/whale-sperm-side-alpha-candidate.png'],
  ['/game2d/crew/starbuck.png', 'assets/whaleboat/crew/processed/starbuck-stern-back-alpha-candidate.png'],
  ['/game2d/crew/queequeg.png', 'assets/queequeg-sprite-sheet.png'],
  ['/game2d/crew/rower-01.png', 'assets/whaleboat/crew/processed/unnamed-rower-01-alpha-candidate.png'],
  ['/game2d/crew/rower-02.png', 'assets/whaleboat/crew/processed/unnamed-rower-02-alpha-candidate.png'],
  ['/game2d/crew/rower-03.png', 'assets/whaleboat/crew/processed/unnamed-rower-03-alpha-candidate.png'],
  ['/redesign/boat.png', 'previews/whaleboat-staging-redesign/v01-empty-boat.png'],
  ['/redesign/crew/starbuck.png', 'previews/whaleboat-staging-redesign/processed/v01-starbuck-hsv-key-alpha-candidate.png'],
  ['/redesign/crew/queequeg.png', 'previews/whaleboat-staging-redesign/processed/v01-queequeg-hsv-key-alpha-candidate.png'],
  ['/redesign/crew/rower-01.png', 'previews/whaleboat-staging-redesign/processed/v01-rower-01-hsv-key-alpha-candidate.png'],
  ['/redesign/crew/rower-02.png', 'previews/whaleboat-staging-redesign/processed/v01-rower-02-hsv-key-alpha-candidate.png'],
  ['/redesign/crew/rower-03.png', 'previews/whaleboat-staging-redesign/processed/v01-rower-03-hsv-key-alpha-candidate.png'],
  ['/redesign/layout.json', 'previews/whaleboat-staging-redesign/layout.json'],
  ['/redesign/geometry-plan.json', 'previews/whaleboat-staging-redesign/geometry-plan-v01.json'],
  ['/redesign/geometry-measurements.json', 'previews/whaleboat-staging-redesign/geometry-measurements-v02.json'],
]);

export default defineConfig({
  base: '/',
  server: { host: '0.0.0.0', allowedHosts: true, strictPort: true },
  plugins: [{
    name: 'svga-2d-workspace-preview-assets',
    configureServer(server) {
      server.middlewares.use((request, response, next) => {
        const pathname = new URL(request.url ?? '/', 'http://vite.local').pathname;
        if (pathname === '/') {
          response.statusCode = 302;
          response.setHeader('Location', '/staging-geometry-plan.html');
          response.end();
          return;
        }
        const assetPath = assets.get(pathname);
        if (!assetPath) return next();
        const absolutePath = resolve(workspaceRoot, assetPath);
        try {
          const size = statSync(absolutePath).size;
          response.statusCode = 200;
          response.setHeader('Content-Type', pathname.endsWith('.json') ? 'application/json; charset=utf-8' : 'image/png');
          response.setHeader('Content-Length', String(size));
          response.setHeader('Cache-Control', 'no-cache');
          createReadStream(absolutePath).pipe(response);
        } catch (error) {
          next(error);
        }
      });
    },
  }],
});
