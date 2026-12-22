const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const scene = id => JSON.parse(fs.readFileSync(path.join(root, 'assets', `${id}.json`), 'utf8'));
class FakeElement {
  constructor() {
    this.children = [];
    this.handlers = {};
    this.textContent = '';
    this.classList = { add() {}, remove() {}, toggle() {} };
  }
  addEventListener(type, handler) { this.handlers[type] = handler; }
  replaceChildren() { this.children = []; }
  appendChild(child) { this.children.push(child); return child; }
  click() { this.handlers.click?.({ target: this }); }
}
const context = { window: {}, document: { createElement: () => new FakeElement() } };
vm.createContext(context);
const source = fs.readFileSync(path.join(root, 'game.js'), 'utf8')
  .replace('window.pequodGame = startGame();', 'globalThis.Runtime = { HarborAdventure };');
vm.runInContext(source, context);
const { HarborAdventure } = context.Runtime;
function gameFor(currentScene, state, start=currentScene.player.start) {
  const game = Object.create(HarborAdventure.prototype);
  game.scene = currentScene;
  game.state = state;
  game.player = { ...start };
  game.pendingTransition = null;
  game.dialogueOpen = false;
  game.draw = () => {};
  game.saveProgress = () => {};
  game.addJournalEntry = id => game.entries.push(id);
  game.entries = [];
  const ids = ['interaction-hint','dialogue-kicker','dialogue-text','dialogue-choices','close-dialogue','dialogue'];
  game.ui = Object.fromEntries(ids.map(id => [id,new FakeElement()]));
  game.loadScene = (sceneId, spawnId) => { game.loadedScene = { sceneId, spawnId }; };
  return game;
}
function clickObject(game, objectId) {
  const object = game.scene.objects.find(item => item.id === objectId);
  assert.ok(object, `${game.scene.sceneId}: missing ${objectId}`);
  game.player = { ...object.anchor };
  assert.equal(game.nearbyInteraction(), object, `${objectId} should be selectable at its authored anchor`);
  game.interact();
  return object;
}
function continueDialogue(game) { game.closeDialogue(); }

const routeBridgeSource = fs.readFileSync(path.join(root, 'godot/whaleboat-route-bridge.gd'), 'utf8');
assert.match(routeBridgeSource, /const HUNT_SCENE := "res:\/\/godot\/whaleboat-graybox\.tscn"/);
assert.doesNotMatch(routeBridgeSource, /change_scene_to_file\(\s*"res:\/\/godot\/whaleboat-svga-2d-prototype\.tscn"/);

const harbor = scene('nantucket-harbor');
const shipChoice = harbor.objects.find(object => object.id === 'pequod-gangplank');
const pequodOption = shipChoice.choices.find(choice => choice.label === 'Pequod');
assert.deepEqual(pequodOption.transition, { sceneId: 'nantucket-elijah-warning', spawnId: 'from-ship-choice' });
assert.equal(pequodOption.setFlag, 'pequodArticlesSigned');

const state = { mappleSermonHeard: true };
const route = gameFor(harbor, state, shipChoice.anchor);
clickObject(route, 'pequod-gangplank');
route.ui['dialogue-choices'].children[2].click();
assert.equal(state.pequodArticlesSigned, true);
assert.deepEqual(route.pendingTransition, { sceneId: 'nantucket-elijah-warning', spawnId: 'from-ship-choice' });
continueDialogue(route);

const elijahScene = scene('nantucket-elijah-warning');
route.scene = elijahScene;
route.player = { ...elijahScene.player.start };
clickObject(route, 'elijah-warning');
assert.equal(state.elijahWarningHeard, true);
assert.equal(route.ui['dialogue-choices'].children.length, 3);
route.ui['dialogue-choices'].children[1].click();
assert.equal(state.ishmaelElijahDismissedWarning, true);
assert.deepEqual(route.pendingTransition, { sceneId: 'pequod-deck', spawnId: 'from-harbor' });
continueDialogue(route);

const deck = scene('pequod-deck');
route.scene = deck;
route.player = { ...deck.player.start };
clickObject(route, 'continue-voyage');
assert.deepEqual(route.pendingTransition, { sceneId: 'pequod-voyage-bridge', spawnId: 'from-arrival-deck' });
continueDialogue(route);

const bridge = scene('pequod-voyage-bridge');
route.scene = bridge;
route.player = { ...bridge.player.start };
assert.deepEqual(route.visibleNpcs().map(npc => npc.id), ['queequeg-on-deck'], 'Ahab and Starbuck stay out of view before their story beats');
const phases = [
  ['christmas-departure','pequodUnderway'],
  ['ahab-first-appearance','ahabFirstSeen'],
  ['quarter-deck-address','quarterDeckSpeechHeard'],
  ['first-whale-watch','firstWhaleSightingReady'],
];
for (const [id, flag] of phases) {
  clickObject(route, id);
  assert.equal(state[flag], true, `${id} sets ${flag}`);
  continueDialogue(route);
  if (id === 'ahab-first-appearance') assert.ok(route.visibleNpcs().some(npc => npc.id === 'ahab-on-deck'));
  if (id === 'quarter-deck-address') {
    assert.ok(route.visibleNpcs().some(npc => npc.id === 'starbuck-at-quarter-deck'));
    assert.ok(route.entries.includes('quarter-deck-reveal'));
  }
}
assert.equal(route.nearbyInteraction(), null, 'the browser-only runtime does not pretend it can launch the Godot 3D scene');
assert.ok(route.entries.includes('first-whale-sighting'));
assert.equal(
  bridge.measurementReferences.routeContract.handoff,
  'firstWhaleSightingReady story beat launches the standalone Godot whaleboat scene; terminal outcome returns to the same route checkpoint; retry is an explicit deck hotspot.',
);
const firstSighting = bridge.objects.find(object => object.id === 'first-whale-watch');
assert.deepEqual(firstSighting.godotHandoff, {
  scenePath: 'res://godot/whaleboat-graybox.tscn',
  returnSceneId: 'pequod-voyage-bridge',
  returnSpawnId: 'from-whaleboat',
});
const retry = bridge.objects.find(object => object.id === 'whaleboat-hunt-retry');
assert.equal(retry.availableWhen, 'firstWhaleSightingReady');
assert.deepEqual(retry.godotHandoff, firstSighting.godotHandoff);
assert.ok(!harbor.objects.some(object => object.transition?.sceneId === 'pequod-masthead-watch'));

for (const file of ['elijah-idle.png','ahab-idle.png','starbuck-idle.png']) {
  const png = fs.readFileSync(path.join(root,'assets',file));
  assert.equal(png.subarray(0,8).toString('hex'),'89504e470d0a1a0a');
  assert.equal(png[25],6,`${file} must be RGBA so no checkerboard background leaks into the scene`);
}
console.log('Whaleboat route bridge passed: signed articles → Elijah → Pequod → departure → Ahab → Quarter-Deck → whale-sighting handoff.');
