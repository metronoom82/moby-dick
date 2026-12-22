import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const html = readFileSync(new URL('../tools/whaleboat-art-viewer/playtest.html', import.meta.url), 'utf8');
const script = readFileSync(new URL('../tools/whaleboat-art-viewer/src/playtest.js', import.meta.url), 'utf8');

 test('whaleboat browser proxy exposes visible keyboard/touch controls and drag-look fallback', () => {
  for (const id of ['brace-button', 'throw-button']) {
    assert.match(html, new RegExp(`id="${id}"`), `${id} is present in the playtest panel`);
  }
  for (const key of ['KeyW', 'KeyS', 'KeyA', 'KeyD']) {
    assert.match(html, new RegExp(`data-hold-key="${key}"`), `${key} has a visible hold control`);
  }
  assert.match(script, /window\.addEventListener\('pointermove'/, 'drag-look remains available without Pointer Lock or pointer capture');
  assert.doesNotMatch(script, /setPointerCapture/, 'the preview avoids unsupported pointer capture in embedded browsers');
  assert.match(script, /else if \(!ui\.startOverlay\.hidden\)\s*\{\s*updateDemoRowing\(dt\);/, 'the start screen shows a live rowing loop before input');
  assert.match(script, /if \(!ui\.startOverlay\.hidden\) beginHunt\(\)/, 'screen controls or keyboard input can start play immediately');
  assert.match(script, /function updateDemoRowing\(dt\)/, 'the automatic demo moves crew bones, body silhouettes and oars');
  assert.match(script, /figure\.rotation\.x = base\.rotation\.x \+ cycle \* 0\.10/, 'the auto loop produces visible full-figure movement');
  assert.doesNotMatch(html, /start-svga-button|svga-toggle/, 'the live 3D playtest cannot accidentally switch to static illustration keyframes');
  assert.match(script, /requestPointerLock/, 'optional pointer-lock support remains available');
  assert.match(script, /queuedThrowState/, 'throw control queues the visual release beat');
  assert.match(script, /rowAnimationClock \+= dt \* rowAxis \* 1\.05/, 'rowing uses a responsive one-hertz cycle');
});
