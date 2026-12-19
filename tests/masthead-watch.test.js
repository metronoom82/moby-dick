const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const readJson = relative => JSON.parse(fs.readFileSync(path.join(root, relative), 'utf8'));
const scene = readJson('assets/pequod-masthead-watch.json');

class FakeElement {
  constructor() {
    this.children = [];
    this.handlers = {};
    this.classList = {
      values: new Set(),
      add: name => this.classList.values.add(name),
      remove: name => this.classList.values.delete(name),
      toggle: (name, force) => force ? this.classList.values.add(name) : this.classList.values.delete(name),
    };
  }
  replaceChildren() { this.children = []; }
  appendChild(child) { this.children.push(child); return child; }
  addEventListener(type, handler) { this.handlers[type] = handler; }
  click() { this.handlers.click?.({ target: this }); }
}
const runtimeContext = { window: {}, document: { createElement: () => new FakeElement() } };
vm.createContext(runtimeContext);
const gameSource = fs.readFileSync(path.join(root, 'game.js'), 'utf8')
  .replace('window.pequodGame = startGame();', 'globalThis.Runtime = { HarborAdventure };');
vm.runInContext(gameSource, runtimeContext);
const { HarborAdventure } = runtimeContext.Runtime;
const deck = readJson('assets/pequod-deck.json');
const journal = readJson('assets/journal-entries.json');

assert.equal(scene.sceneId, 'pequod-masthead-watch');
assert.deepEqual(scene.ground.walkablePolygon, [
  { x: 360, y: 671 }, { x: 1005, y: 671 },
  { x: 1005, y: 713 }, { x: 360, y: 713 },
]);
assert.deepEqual(scene.player.start, { x: 525, y: 680 });
assert.deepEqual(scene.player.collisionRadius, { far: 5, near: 8 });
assert.ok(scene.props.some(prop => prop.id === 'mast-at-cross-trees' && prop.solidPolygon), 'the mainmast must block crossing between the cross-trees');
assert.ok(scene.props.some(prop => prop.id === 'front-cross-tree-occlusion' && !prop.solidPolygon), 'the near spar should occlude actors behind it without becoming a collision wall');
assert.deepEqual(scene.spawns['from-pequod-deck'], scene.player.start);
assert.equal(scene.animationLayers.water.type, 'water-shimmer');
assert.equal(scene.animationLayers.water.enabled, true);
assert.equal(scene.animationLayers.water.maskFile, 'pequod-masthead-watch-water-mask.png');
assert.deepEqual(scene.animationLayers.water.bounds, { x: 0, y: 325, width: 1365, height: 285 });
assert.equal(scene.background.width, 1365);
assert.equal(scene.background.height, 768);
const backgroundPng = fs.readFileSync(path.join(root, 'assets', scene.background.file));
assert.equal(backgroundPng.readUInt32BE(16), scene.background.width, 'background PNG width must match scene coordinates');
assert.equal(backgroundPng.readUInt32BE(20), scene.background.height, 'background PNG height must match scene coordinates');

const objects = Object.fromEntries(scene.objects.map(object => [object.id, object]));
const focus = objects['choose-watch-focus'];
const report = objects['report-watch'];
const exit = objects['return-to-deck'];
assert.equal(focus.choices.length, 3, 'the focus interaction should remain one dialogue with three choices');
assert.ok(focus.choices.every(choice => choice.setFlag === 'mastheadWatchFocusSelected'));
assert.equal(focus.unavailableWhen, 'mastheadWatchFocusSelected');
assert.deepEqual(focus.anchor, report.anchor);
assert.deepEqual(report.anchor, exit.anchor);
assert.equal(focus.interactionRadius, 42);
assert.equal(report.availableWhen, 'mastheadWatchFocusSelected');
assert.equal(report.unavailableWhen, 'mastheadWatchReported');
assert.equal(report.setFlag, 'mastheadWatchReported');
assert.equal(report.journalEntry, 'first-masthead-watch');
assert.equal(exit.availableWhen, 'mastheadWatchReported');
assert.deepEqual(exit.transition, { sceneId: 'pequod-deck', spawnId: 'from-masthead-watch' });
assert.deepEqual(deck.spawns['from-masthead-watch'], { x: 700, y: 620 });
assert.ok(journal.entries.some(entry => entry.id === 'first-masthead-watch'));
assert.deepEqual(scene.npcs, [], 'no new crew or Ahab should appear in this slice');

// Drive the actual runtime methods in a light DOM harness to verify the sequence.
const elementIds = ['interaction-hint', 'dialogue-kicker', 'dialogue-text', 'dialogue-choices', 'close-dialogue', 'dialogue'];
const game = Object.create(HarborAdventure.prototype);
game.scene = scene;
game.state = {};
game.player = { ...scene.player.start };
game.pendingTransition = null;
game.dialogueOpen = false;
game.draw = () => {};
game.saveProgress = () => {};
const journalAdds = [];
game.addJournalEntry = id => journalAdds.push(id);
game.loadedScene = null;
game.loadScene = (sceneId, spawnId) => { game.loadedScene = { sceneId, spawnId }; };
game.ui = Object.fromEntries(elementIds.map(id => [id, new FakeElement()]));
assert.ok(game.tryMove(4, 0), 'a small balancing step along the spar is allowed');
assert.ok(game.tryMove(-4, 0), 'Ishmael can return to the stand point');
assert.equal(game.tryMove(160, 0), false, 'the mast must block crossing to the other side');
assert.equal(game.tryMove(0, -20), false, 'the player cannot step off the thin cross-trees');
assert.equal(game.nearbyInteraction(), focus);

game.interact();
assert.equal(game.dialogueOpen, true);
assert.equal(game.ui['dialogue-choices'].children.length, 3);
game.ui['dialogue-choices'].children[0].click();
assert.equal(game.state.mastheadWatchFocusSelected, true);
game.closeDialogue();
assert.equal(game.nearbyInteraction(), report, 'the report replaces the focus interaction at the same perch');

game.interact();
assert.equal(game.state.mastheadWatchReported, true);
assert.deepEqual(journalAdds, ['first-masthead-watch']);
game.closeDialogue();
assert.equal(game.nearbyInteraction(), exit, 'the return interaction becomes available at the same perch');

game.interact();
game.closeDialogue();
assert.deepEqual(game.loadedScene, { sceneId: 'pequod-deck', spawnId: 'from-masthead-watch' });

// Foreground masks layer the mast and near spar over actors at the correct depth.
let activePath = [];
const clips = [];
const drawCalls = [];
game.background = { id: 'background' };
const fakeCanvas = {
  save() {}, restore() {}, beginPath() { activePath = []; },
  moveTo(x, y) { activePath.push({ x, y }); },
  lineTo(x, y) { activePath.push({ x, y }); },
  closePath() {}, clip() { clips.push(activePath); },
  drawImage(image) { drawCalls.push(image); },
};
game.drawForegroundProps(fakeCanvas, 680);
assert.equal(clips.length, 2, 'rear perch actor is behind the mast and near spar masks');
assert.ok(clips[1].every(point => point.y >= 695 && point.y <= 713));
assert.ok(drawCalls.every(image => image === game.background));
clips.length = 0; drawCalls.length = 0;
game.drawForegroundProps(fakeCanvas, 704);
assert.equal(clips.length, 1, 'actor standing on the near spar draws in front of that spar');
clips.length = 0;
game.drawForegroundProps(fakeCanvas, 720);
assert.equal(clips.length, 0, 'no foreground occlusion applies beyond the masthead depth');

// Keep this masthead beat as a draft, not an entry to the canonical flow yet.
assert.ok(!deck.objects.some(object => object.transition?.sceneId === scene.sceneId));

console.log('Masthead watch tests passed: coordinate contract, runtime interaction sequence, journal, deck return, and unlinked entry flow.');
