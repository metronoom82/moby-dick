const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const assets = path.join(root, 'assets');
const html = fs.readFileSync(path.join(root, 'scenes.html'), 'utf8');
const index = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
const sceneFiles = fs.readdirSync(assets).filter(file => file.endsWith('.json'));
const scenes = sceneFiles
  .map(file => JSON.parse(fs.readFileSync(path.join(assets, file), 'utf8')))
  .filter(scene => scene.sceneId);
const links = new Map([...html.matchAll(/href="\.\/?\?scene=([a-z0-9-]+)"[^>]*style="--scene-bg:url\('assets\/([^']+)'\)"/g)]
  .map(match => [match[1], match[2]]));

assert.match(index, /href="scenes\.html"/, 'the title screen must expose the scene browser');
assert.equal(links.size, scenes.length, 'every authored scene needs exactly one gallery card');
for (const scene of scenes) {
  assert.equal(links.get(scene.sceneId), scene.background.file, `${scene.sceneId} card route and thumbnail must match its scene data`);
  assert.ok(fs.existsSync(path.join(assets, scene.background.file)), `${scene.sceneId} thumbnail must exist`);
}
assert.match(html, /concept · niet in verhaalroute/, 'draft Pequod scenes must be clearly marked as unlinked');
assert.match(html, /href="\.\/tools\/whaleboat-art-viewer\/static\/"[^>]*style="--scene-bg:url\('previews\/whaleboat-lookdev-batch-1\.png'\)"/, 'the new whaleboat hunt art needs a gallery card that opens the interactive viewer');
assert.ok(fs.existsSync(path.join(root, 'tools/whaleboat-art-viewer/index.html')), 'the whaleboat art viewer source must be present');
assert.ok(fs.existsSync(path.join(root, 'tools/whaleboat-art-viewer/static/index.html')), 'the built static viewer linked by the scene review must exist');
assert.ok(fs.existsSync(path.join(root, 'tools/whaleboat-art-viewer/static/art-preview.glb')), 'the exported Godot art geometry must be served by the gallery card');
assert.ok(fs.existsSync(path.join(root, 'previews/whaleboat-lookdev-batch-1.png')), 'the new hunt-art card thumbnail must exist');
for (const preview of [
  'previews/pequod-masthead-watch-cross-trees-v2-actor-test.png',
  'previews/art-redesign/preproduction/pequod-masthead-watch-plan-v2.png',
]) assert.ok(fs.existsSync(path.join(root, preview)));
assert.match(html, /pequod-masthead-watch-cross-trees-v2-actor-test\.png/);
console.log(`Scene gallery passed: ${links.size} story scenes plus the interactive whale-hunt art card, exported viewer, and existing masthead preview.`);
