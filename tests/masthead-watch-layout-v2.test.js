const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const plan = JSON.parse(fs.readFileSync(path.join(root, 'previews/art-redesign/preproduction/pequod-masthead-watch-layout-v2.json'), 'utf8'));
const scene = JSON.parse(fs.readFileSync(path.join(root, 'assets/pequod-masthead-watch.json'), 'utf8'));
const context = { window: {} };
vm.createContext(context);
const gameSource = fs.readFileSync(path.join(root, 'game.js'), 'utf8')
  .replace('window.pequodGame = startGame();', 'globalThis.Geometry = { circleOnWalkableGround, circleTouchesPolygon };');
vm.runInContext(gameSource, context);
const { circleOnWalkableGround, circleTouchesPolygon } = context.Geometry;

function radiusAt(y) {
  const { far, near } = plan.player.collisionRadius;
  const { farY, nearY } = plan.player.depthScale;
  const depth = Math.max(0, Math.min(1, (y - farY) / (nearY - farY)));
  return far + depth * (near - far);
}
function clearAt(point) {
  const radius = radiusAt(point.y);
  return circleOnWalkableGround(point, radius, plan.ground.walkablePolygon)
    && !plan.props.some(prop => Array.isArray(prop.solidPolygon)
      && prop.solidPolygon.length >= 3
      && circleTouchesPolygon(point, radius, prop.solidPolygon));
}

assert.deepEqual(plan.coordinateSystem.canvas, { width: 1365, height: 768 });
assert.deepEqual(scene.ground.walkablePolygon, plan.ground.walkablePolygon, 'the draft scene must use the book-led planned walk band');
assert.deepEqual(scene.player.start, plan.player.start);
assert.equal(scene.background.file, 'pequod-masthead-watch-cross-trees.png');
assert.equal(scene.animationLayers.water.type, 'water-shimmer');
assert.equal(scene.animationLayers.water.enabled, true);
assert.equal(scene.animationLayers.water.maskFile, 'pequod-masthead-watch-water-mask.png');
assert.ok(scene.props.some(prop => prop.id === 'front-cross-tree-occlusion'));
assert.equal(plan.assumedGeometry.beamThicknessPx, 18);
assert.equal(plan.assumedGeometry.beamGapPx, 6);
assert.ok(clearAt(plan.player.start), 'Ishmael must stand safely on a cross-tree');
assert.ok(radiusAt(680) < plan.assumedGeometry.beamThicknessPx / 2, 'collision circle must fit on one 18px spar');
assert.ok(!clearAt({ x: 661, y: 680 }), 'the mast must block crossing between sides');
assert.ok(!clearAt({ x: 525, y: 663 }), 'the player must not walk into open air above the spars');

const [focus, report, exit] = plan.objects;
assert.deepEqual(focus.anchor, report.anchor);
assert.deepEqual(report.anchor, exit.anchor);
assert.equal(focus.unavailableWhen, 'mastheadWatchFocusSelected');
assert.equal(report.availableWhen, 'mastheadWatchFocusSelected');
assert.equal(report.unavailableWhen, 'mastheadWatchReported');
assert.equal(exit.availableWhen, 'mastheadWatchReported');
for (const object of plan.objects) {
  assert.ok(Math.hypot(plan.player.start.x - object.anchor.x, plan.player.start.y - object.anchor.y) <= object.interactionRadius);
}
console.log('Book-accurate masthead layout v2 passed: two thin spars, safe stand, mast collision, and sequential co-located interactions.');
