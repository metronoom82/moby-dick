import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import test from 'node:test';

const root = process.cwd();
const map = JSON.parse(readFileSync(path.join(root, 'WHALEBOAT_CLOSE_LAYOUT_MAP.json'), 'utf8'));

function assertRect(rect, label, canvas) {
  assert.ok(rect.x_min <= rect.x_max, `${label}: x bounds ordered`);
  assert.ok(rect.y_min <= rect.y_max, `${label}: y bounds ordered`);
  assert.ok(rect.x_min >= 0 && rect.y_min >= 0, `${label}: top-left inside canvas`);
  assert.ok(rect.x_max < canvas.width && rect.y_max < canvas.height, `${label}: bottom-right inside canvas`);
}

test('close layout is an approved, frozen pre-art reference with distinct exclusions', () => {
  assert.match(map.status, /user-approved frozen pre-art layout reference/);
  assert.equal(map.approval.layout_reference, 'approved by user');
  assert.ok(map.approval.scope.includes('separation of collision, depth-buffer occlusion, and interaction maps'));
  for (const excluded of ['production art', 'final 3D dimensions or physical hitboxes', 'gameplay balance/tuning']) {
    assert.ok(map.approval.excludes.includes(excluded), `approval excludes ${excluded}`);
  }
  assert.match(map.approval_gate, /require separate approval/i);
});

test('pixel landmarks and aim envelopes stay within the source raster and grid contract', () => {
  const { canvas_px: canvas, grid_px: grid, measured_landmarks: landmarks, maps } = map;
  assert.deepEqual(canvas, { width: 1376, height: 768 });
  assert.equal(grid.minor, 16);
  assert.equal(grid.major, 64);
  assert.equal(grid.major % grid.minor, 0);
  assert.equal(canvas.width % grid.minor, 0);
  assert.equal(canvas.height % grid.minor, 0);

  for (const key of ['whale_visual_bounds_px', 'spout_visual_bounds_px']) {
    assertRect(landmarks[key], key, canvas);
  }
  const [x1, y1, x2, y2] = maps.interaction.whale_aim_bounds_px;
  assertRect({ x_min: x1, y_min: y1, x_max: x2, y_max: y2 }, 'whale_aim_bounds_px', canvas);
  for (const key of ['camera_aim_center_px', 'frame_center_px']) {
    const { x, y } = landmarks[key];
    assert.ok(x >= 0 && x < canvas.width && y >= 0 && y < canvas.height, `${key} inside canvas`);
  }
});

test('layout maintains separate collision, occlusion, and interaction responsibilities with no HUD', () => {
  assert.match(map.maps.collision_visual_envelopes.status, /actual collision remains separate 3D/);
  assert.match(map.maps.occlusion.status, /depth-buffer occlusion/);
  assert.match(map.maps.interaction.status, /separate Godot Area3D/);
  assert.equal(map.maps.presentation_constraints.hud_or_subtitle_area, null);
  assert.match(map.maps.presentation_constraints.rule, /No HUD or subtitles during the hunt/);
});
