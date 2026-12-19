const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '..');
const readJson = relative => JSON.parse(fs.readFileSync(path.join(root, relative), 'utf8'));
const scene = readJson('assets/pequod-masthead-watch.json');
const deck = readJson('assets/pequod-deck.json');
const journal = readJson('assets/journal-entries.json');

assert.equal(scene.sceneId, 'pequod-masthead-watch');
assert.deepEqual(scene.ground.walkablePolygon, [
  { x: 360, y: 630 }, { x: 1005, y: 630 },
  { x: 1040, y: 738 }, { x: 330, y: 738 },
]);
assert.deepEqual(scene.player.start, { x: 525, y: 690 });
assert.equal(scene.background.width, 1365);
assert.equal(scene.background.height, 768);
assert.ok(fs.existsSync(path.join(root, 'assets', scene.background.file)));

const objects = Object.fromEntries(scene.objects.map(object => [object.id, object]));
const focus = objects['choose-watch-focus'];
const report = objects['report-watch'];
const exit = objects['return-to-deck'];
assert.equal(focus.choices.length, 3, 'the focus interaction should remain one dialogue with three choices');
assert.ok(focus.choices.every(choice => choice.setFlag === 'mastheadWatchFocusSelected'));
assert.equal(report.availableWhen, 'mastheadWatchFocusSelected');
assert.equal(report.setFlag, 'mastheadWatchReported');
assert.equal(report.journalEntry, 'first-masthead-watch');
assert.equal(exit.availableWhen, 'mastheadWatchReported');
assert.deepEqual(exit.transition, { sceneId: 'pequod-deck', spawnId: 'from-masthead-watch' });
assert.deepEqual(deck.spawns['from-masthead-watch'], { x: 700, y: 620 });
assert.ok(journal.entries.some(entry => entry.id === 'first-masthead-watch'));
assert.deepEqual(scene.npcs, [], 'no new crew or Ahab should appear in this slice');

// Keep this masthead beat as a draft, not an entry to the canonical flow yet.
assert.ok(!deck.objects.some(object => object.transition?.sceneId === scene.sceneId));

console.log('Masthead watch draft tests passed: coordinate contract, focus/report/return gating, journal, and unlinked entry flow.');
