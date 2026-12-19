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
function walkTo(target) {
  while (Math.hypot(target.x - game.player.x, target.y - game.player.y) > 0.5) {
    const dx = Math.max(-4, Math.min(4, target.x - game.player.x));
    const dy = Math.max(-4, Math.min(4, target.y - game.player.y));
    if (dx) assert.ok(game.tryMove(dx, 0), `blocked while walking horizontally at ${JSON.stringify(game.player)}`);
    if (dy) assert.ok(game.tryMove(0, dy), `blocked while walking vertically at ${JSON.stringify(game.player)}`);
  }
  assert.deepEqual({ x: game.player.x, y: game.player.y }, target);
}

game.interact();
assert.equal(game.dialogueOpen, true);
assert.equal(game.ui['dialogue-choices'].children.length, 3);
game.ui['dialogue-choices'].children[0].click();
assert.equal(game.state.mastheadWatchFocusSelected, true);
game.closeDialogue();

walkTo({ x: 410, y: 700 });
assert.equal(game.nearbyInteraction(), null, 'return must remain gated until the report');
walkTo({ x: 790, y: 690 });
assert.equal(game.nearbyInteraction(), report);
game.interact();
assert.equal(game.state.mastheadWatchReported, true);
assert.deepEqual(journalAdds, ['first-masthead-watch']);
game.closeDialogue();

walkTo({ x: 410, y: 700 });
assert.equal(game.nearbyInteraction(), exit);
game.interact();
game.closeDialogue();
assert.deepEqual(game.loadedScene, { sceneId: 'pequod-deck', spawnId: 'from-masthead-watch' });

// Keep this masthead beat as a draft, not an entry to the canonical flow yet.
assert.ok(!deck.objects.some(object => object.transition?.sceneId === scene.sceneId));

console.log('Masthead watch tests passed: coordinate contract, runtime interaction sequence, journal, deck return, and unlinked entry flow.');
