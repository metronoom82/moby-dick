const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const context = { window: {} };
vm.createContext(context);
const gameSource = fs.readFileSync(path.join(root, 'game.js'), 'utf8')
  .replace('window.pequodGame = startGame();', 'globalThis.Geometry = { circleOnWalkableGround, circleTouchesPolygon };');
vm.runInContext(gameSource, context);
const { circleOnWalkableGround, circleTouchesPolygon } = context.Geometry;

const sceneFiles = fs.readdirSync(path.join(root, 'assets')).filter(file => file.endsWith('.json'));
const scenes = sceneFiles.map(file => JSON.parse(fs.readFileSync(path.join(root, 'assets', file), 'utf8')))
  .filter(scene => scene.sceneId && scene.player && scene.ground?.walkablePolygon && Array.isArray(scene.objects));

function playerRadius(scene, y) {
  const { far, near } = scene.player.collisionRadius;
  const { farY, nearY } = scene.player.depthScale;
  const depth = Math.max(0, Math.min(1, (y - farY) / (nearY - farY)));
  return far + depth * (near - far);
}

function isWalkable(scene, point) {
  const radius = playerRadius(scene, point.y);
  return circleOnWalkableGround(point, radius, scene.ground.walkablePolygon)
    && !scene.props.some(prop => Array.isArray(prop.solidPolygon)
      && prop.solidPolygon.length >= 3
      && circleTouchesPolygon(point, radius, prop.solidPolygon));
}

function selectableInteractions(scene) {
  return (scene.objects || []).map((object, index) => ({ object, index }))
    .filter(({ object }) => object.dialogue || object.transition || object.action || object.choices?.length);
}

function reachableInteractionIds(scene) {
  const start = scene.player.start;
  assert.ok(isWalkable(scene, start), `${scene.sceneId}: player spawn is blocked at ${JSON.stringify(start)}`);

  // Traverse the same walkable/collision helpers used by tryMove. Eight-pixel cardinal steps
  // are checked at four-pixel intervals, stricter than the runtime's max seven-pixel substep.
  const step = 8;
  const queue = [start];
  const visited = new Set([`${start.x},${start.y}`]);
  const reached = new Set();
  const interactions = selectableInteractions(scene);

  for (let cursor = 0; cursor < queue.length; cursor++) {
    const point = queue[cursor];
    // Measure geometric access to each interaction independently. Sequential, co-located
    // interactions are gated by flags and their runtime order is asserted in masthead-watch.test.js.
    for (const { object } of interactions) {
      if (Math.hypot(point.x - object.anchor.x, point.y - object.anchor.y) <= object.interactionRadius) {
        reached.add(object.id);
      }
    }

    for (const [dx, dy] of [[step, 0], [-step, 0], [0, step], [0, -step]]) {
      const next = { x: point.x + dx, y: point.y + dy };
      const valid = [0.5, 1].every(fraction => isWalkable(scene, {
        x: point.x + dx * fraction,
        y: point.y + dy * fraction,
      }));
      const key = `${next.x},${next.y}`;
      if (valid && !visited.has(key)) {
        visited.add(key);
        queue.push(next);
      }
    }
  }
  return { reached, visitedCount: visited.size, interactions };
}

for (const scene of scenes) {
  const { reached, interactions } = reachableInteractionIds(scene);
  for (const [spawnId, point] of Object.entries(scene.spawns || {})) {
    assert.ok(isWalkable(scene, point), `${scene.sceneId}: spawn '${spawnId}' is blocked at ${JSON.stringify(point)}`);
  }
  for (const { object } of interactions) {
    assert.ok(reached.has(object.id), `${scene.sceneId}: '${object.id}' cannot be selected from any reachable walkable position`);
  }
}

console.log(`Scene reachability passed: ${scenes.length} scenes; every spawn is clear and every interaction is reachable, collision-clear, and selectable.`);
