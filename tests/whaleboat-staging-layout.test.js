import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const base = new URL('../', import.meta.url);
const read = path => readFileSync(new URL(path, base));
const layout = JSON.parse(read('previews/whaleboat-staging-redesign/layout.json'));
const manifest = JSON.parse(read('previews/whaleboat-staging-redesign/manifest.json'));
const html = read('tools/whaleboat-art-viewer/staging-redesign-preview.html').toString();
const script = read('tools/whaleboat-art-viewer/staging-redesign-preview.js').toString();
const expected = [
  { id: 'queequeg', role: 'bow boatsteerer', lane: 'centerline', anchor: [718, 236], height: 166, drop: 56, growth: 25, hullX: [535, 841] },
  { id: 'unnamed_1', role: 'port oarsman', lane: 'port', anchor: [575, 292], height: 273, drop: 87, growth: 25, laneFraction: 0.518, hullX: [470, 906] },
  { id: 'unnamed_2', role: 'starboard oarsman', lane: 'starboard', anchor: [894, 379], height: 348, drop: 111, growth: 25, laneFraction: 0.621, hullX: [355, 1020] },
  { id: 'unnamed_3', role: 'port oarsman', lane: 'port', anchor: [385, 490], height: 369, drop: 130, growth: 25, laneFraction: 0.676, hullX: [240, 1136] },
  { id: 'starbuck', role: 'aft coxswain', lane: 'centerline', anchor: [688, 620], height: 411, drop: 148, growth: 25, hullX: [526, 850] },
];
function pngInfo(relativePath) {
  const bytes = read(relativePath);
  assert.equal(bytes.subarray(0, 8).toString('hex'), '89504e470d0a1a0a', `${relativePath} is PNG`);
  return { width: bytes.readUInt32BE(16), height: bytes.readUInt32BE(20), colorType: bytes[25] };
}

test('v04 remains an isolated legacy pixel-scale candidate, not an approved geometry layout', () => {
  assert.deepEqual(layout.canvas_px, [1376, 768]);
  assert.deepEqual(pngInfo(layout.background), { width: 1376, height: 768, colorType: 2 }, 'the empty boat plate is a separate RGB background');
  assert.equal(layout.staging_is_screen_space_only, true);
  assert.equal(layout.revision, 'v04-large-crew-scale-fit');
  assert.equal(layout.layout_status, 'legacy_visual_scale_experiment_not_geometry_approved');
  assert.equal(layout.measurement_basis.size_scale_from_v03, 1.25);
  assert.match(layout.measurement_basis.method, /Legacy v04 experiment only/);
  assert.match(layout.measurement_basis.physical_units, /no real-world scale reference/);
  assert.deepEqual(layout.measurement_basis.vertical_reference_drops_px, [56, 87, 111, 130, 148]);
  assert.equal(layout.crew_stations.length, 5, 'exactly five visible crew slots; Ishmael is not a sprite');
  assert.equal(manifest.review_status, 'selected options visually screened for staging; no candidate approved as production art');
  assert.match(html, /oude v04-pixelproef/);
  assert.match(html, /geometry-first meetplan/);
  assert.match(script, /const assetForCrew/);
  assert.match(script, /seat_fraction_from_sprite_top/);

  const boatBounds = layout.landmarks_px;
  const rowThwarts = [boatBounds.row_thwart_1, boatBounds.row_thwart_2, boatBounds.row_thwart_3, boatBounds.row_thwart_4];
  assert.equal(rowThwarts.length, 4, 'the selected empty boat shows four rowing thwarts');
  const silhouetteBounds = [];
  for (const [index, actor] of expected.entries()) {
    const actual = layout.crew_stations[index];
    assert.equal(actual.crew_id, actor.id);
    assert.equal(actual.role, actor.role);
    assert.equal(actual.lane, actor.lane);
    assert.deepEqual(actual.anchor_px, actor.anchor);
    assert.equal(actual.height_px, actor.height);
    assert.equal(actual.reference_drop_px, actor.drop);
    assert.equal(actual.height_growth_from_v03_percent, actor.growth);
    const station = index < 4 ? rowThwarts[index] : boatBounds.aft_steering_station;
    assert.equal(actual.anchor_px[1], station.y, `${actor.id} hip/seat anchor lies on the assigned thwart/steering station`);
    if (actor.lane === 'centerline') {
      assert.ok(Math.abs(actual.anchor_px[0] - 688) <= 32, `${actor.id} stays within a 32 px centerline/steering reach`);
    } else {
      const midpoint = (station.x_range[0] + station.x_range[1]) / 2;
      const halfSpan = (station.x_range[1] - station.x_range[0]) / 2;
      const laneRatio = Math.abs(actual.anchor_px[0] - midpoint) / halfSpan;
      assert.ok(Math.abs(laneRatio - actor.laneFraction) < 0.002,
        `${actor.id} lateral oar lane matches its measured half-thwart offset`);
    }
    const spriteSize = pngInfo(actual.sprite);
    assert.equal(spriteSize.colorType, 6, `${actor.id} is an independent RGBA cutout`);
    const drawnWidth = actual.height_px * spriteSize.width / spriteSize.height;
    const left = actual.anchor_px[0] - drawnWidth / 2;
    const right = actual.anchor_px[0] + drawnWidth / 2;
    assert.ok(left >= actor.hullX[0] && right <= actor.hullX[1],
      `${actor.id} sprite bounds ${left.toFixed(1)}..${right.toFixed(1)} stay inside the screen-space boat envelope ${actor.hullX.join('..')}`);
    assert.ok(actual.seat_fraction_from_sprite_top > 0.5 && actual.seat_fraction_from_sprite_top < 0.7,
      `${actor.id} anchor maps to a seated hip/seat zone, not the image corner`);
    const lowerExtent = actual.anchor_px[1] + actual.height_px * (1 - actual.seat_fraction_from_sprite_top);
    if (index < expected.length - 1) {
      const projectedDropRatio = (lowerExtent - actual.anchor_px[1]) / actual.reference_drop_px;
      assert.ok(Math.abs(projectedDropRatio - 1.25) < 0.01,
        `${actor.id} lower body extends 25% beyond the measured next-station drop`);
    } else {
      assert.ok(Math.abs(lowerExtent - layout.canvas_px[1]) <= 1,
        'Starbuck’s enlarged seated silhouette remains within the aft canvas edge');
    }
    const top = actual.anchor_px[1] - actual.height_px * actual.seat_fraction_from_sprite_top;
    silhouetteBounds.push({ id: actor.id, left, right, top, bottom: lowerExtent });
  }
  const allowedOcclusionPx = new Map([
    ['queequeg|unnamed_1', { x: 6, y: 170 }],
    ['starbuck|unnamed_1', { x: 150, y: 46 }],
    ['starbuck|unnamed_2', { x: 82, y: 162 }],
    ['unnamed_1|unnamed_3', { x: 10, y: 120 }],
  ]);
  for (let first = 0; first < silhouetteBounds.length; first += 1) {
    for (let second = first + 1; second < silhouetteBounds.length; second += 1) {
      const a = silhouetteBounds[first];
      const b = silhouetteBounds[second];
      const separated = a.right <= b.left || b.right <= a.left || a.bottom <= b.top || b.bottom <= a.top;
      if (!separated) {
        const pair = [a.id, b.id].sort().join('|');
        const horizontalOverlap = Math.max(0, Math.min(a.right, b.right) - Math.max(a.left, b.left));
        assert.ok(allowedOcclusionPx.has(pair), `${a.id} and ${b.id} are not a planned depth overlap`);
        const verticalOverlap = Math.max(0, Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top));
        const allowance = allowedOcclusionPx.get(pair);
        assert.ok(horizontalOverlap <= allowance.x && verticalOverlap <= allowance.y,
          `${a.id}/${b.id} overlap exceeds its measured screen-space allowance`);
      }
    }
  }
  assert.deepEqual(new Set(layout.crew_stations.map(item => item.crew_id)).size, 5, 'no duplicate crew slot');
});
