import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import test from 'node:test';

const root = resolve(new URL('../', import.meta.url).pathname);
const batch = join(root, 'previews/whaleboat-svga-rebuild/review-batch-v02');
const manifest = JSON.parse(readFileSync(join(batch, 'manifest.json'), 'utf8'));

function imageInfo(path) {
  return execFileSync('identify', ['-format', '%w %h %[channels]', path], { encoding: 'utf8' }).trim().split(/\s+/);
}

function sha256(path) {
  return createHash('sha256').update(readFileSync(path)).digest('hex');
}

test('crew review package preserves locked sizes, alpha, recovery aliases and source hashes', () => {
  assert.deepEqual(manifest.canvas_px, [1376, 768]);
  assert.equal(manifest.status, 'review-only; not production/runtime');
  assert.match(manifest.style_contract, /no zombies/i);
  assert.match(manifest.style_contract, /no ultra-realistic/i);
  assert.equal(manifest.actors.length, 4);

  const expectedHeights = [90, 127, 184, 260];
  for (const [index, actor] of manifest.actors.entries()) {
    assert.equal(actor.locked_visible_height_px, expectedHeights[index]);
    assert.equal(actor.recovery_alias, 'catch');
    for (const phase of ['catch', 'drive', 'finish', 'recovery']) {
      const frame = actor.frames[phase];
      const path = join(batch, frame.file);
      const source = resolve(batch, frame.source_candidate);
      assert.ok(existsSync(path), `${actor.id}/${phase} exists`);
      assert.ok(existsSync(source), `${actor.id}/${phase} source candidate exists`);
      const [width, height, channels] = imageInfo(path);
      assert.deepEqual([Number(width), Number(height)], frame.size_px);
      assert.deepEqual(frame.size_px, [2 * actor.locked_visible_height_px, actor.locked_visible_height_px]);
      assert.match(channels, /a/i, `${actor.id}/${phase} has alpha`);
      assert.equal(sha256(path), frame.sha256, `${actor.id}/${phase} hash matches manifest`);
    }
    assert.equal(actor.frames.recovery.sha256, actor.frames.catch.sha256, `${actor.id} recovery reuses catch`);
  }
  const listedFiles = [
    manifest.oar.file,
    manifest.oar_registration.map,
    manifest.oar_registration.summary,
    ...Object.values(manifest.oar_registration.phases),
    manifest.foreground_masks.review_preview,
    manifest.foreground_masks.combined,
    manifest.foreground_masks.art_layer,
    ...manifest.foreground_masks.layers.map(layer => layer.file),
    manifest.review.pose_board,
    manifest.review.mask_preview,
    manifest.review.scene_composites,
  ];
  for (const file of listedFiles) assert.ok(existsSync(join(batch, file)), `manifest reference ${file} exists`);
});

test('review page and visual-mask layers resolve to fixed-size files and stay out of runtime', () => {
  const html = readFileSync(join(batch, 'index.html'), 'utf8');
  assert.match(html, /fetch\('\.\/manifest\.json'\)/);
  assert.match(html, /Crew pose selector/);
  assert.match(html, /Oar \/ hand phases/);
  assert.match(html, /Foreground masks/);
  assert.doesNotMatch(html, /localhost|127\.0\.0\.1/);
  assert.match(html, /no zombies/i);
  assert.match(html, /no runtime animation\/controller/i);

  const review = join(batch, 'review');
  for (const path of [
    'boat-foreground-gunwale-mask-v02.png',
    'boat-foreground-bow-stem-mask-v02.png',
    'boat-foreground-thwart-mask-v02.png',
    'boat-foreground-occlusion-mask-v02.png',
    'boat-foreground-art-v02.png',
    'boat-foreground-mask-preview-v02.png',
    'all-crew-pose-cycles-v01-review.png',
    'oar-hand-registration-overview.png',
    'oar-hand-registration-catch-v01.png',
    'oar-hand-registration-drive-v01.png',
    'oar-hand-registration-finish-v01.png',
    'oar-hand-registration-recovery-v01.png',
  ]) {
    const file = join(review, path);
    assert.ok(existsSync(file), `${path} exists`);
    const [width, height] = imageInfo(file);
    if (path.startsWith('boat-foreground-') || path.startsWith('oar-hand-registration-')) {
      assert.deepEqual([Number(width), Number(height)], [1376, 768], `${path} dimensions`);
    }
    if (path.startsWith('all-crew-')) assert.deepEqual([Number(width), Number(height)], [1376, 1410], `${path} dimensions`);
  }
});
