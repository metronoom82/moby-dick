const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const context = { window: {}, document: { createElement: () => new FakeElement() } };
vm.createContext(context);
const gameSource = fs.readFileSync(path.join(root, 'game.js'), 'utf8')
  .replace('window.pequodGame = startGame();', 'globalThis.ExportedGame = { HarborAdventure, pointInPolygon, circleOnWalkableGround };');
vm.runInContext(gameSource, context);
const { HarborAdventure, pointInPolygon, circleOnWalkableGround } = context.ExportedGame;
const journalManifest = JSON.parse(fs.readFileSync(path.join(root, 'assets', 'journal-entries.json'), 'utf8'));

function loadScene(id) {
  return JSON.parse(fs.readFileSync(path.join(root, 'assets', `${id}.json`), 'utf8'));
}

class FakeElement {
  constructor() {
    this.children = [];
    this.handlers = {};
    this.attributes = {};
    this.classList = {
      values: new Set(),
      add: name => this.classList.values.add(name),
      remove: name => this.classList.values.delete(name),
      toggle: (name, force) => force ? this.classList.values.add(name) : this.classList.values.delete(name),
      contains: name => this.classList.values.has(name),
    };
  }
  replaceChildren() { this.children = []; }
  appendChild(child) { this.children.push(child); return child; }
  addEventListener(type, handler) { this.handlers[type] = handler; }
  setAttribute(name, value) { this.attributes[name] = value; }
  focus() { this.focused = true; }
  click() { this.handlers.click?.({ target: this }); }
}

function fakeGame(scene, state, player) {
  const game = Object.create(HarborAdventure.prototype);
  game.scene = scene;
  game.state = state;
  game.player = player;
  game.pendingTransition = null;
  game.dialogueOpen = false;
  game.draw = () => {};
  game.loadScene = (sceneId, spawnId) => { game.loadedScene = { sceneId, spawnId }; };
  game.ui = {
    'interaction-hint': new FakeElement(),
    'dialogue-kicker': new FakeElement(),
    'dialogue-text': new FakeElement(),
    'dialogue-choices': new FakeElement(),
    'close-dialogue': new FakeElement(),
    dialogue: new FakeElement(),
  };
  return game;
}

// The source-based main route stays continuous from breakfast to the ship.
const breakfast = loadScene('spouter-inn-breakfast-room');
const chapel = loadScene('whalemans-chapel');
const chapelWalk = loadScene('new-bedford-chapel-walk');
const packetPassage = loadScene('nantucket-packet-passage');
const harbor = loadScene('nantucket-harbor');
const breakfastExit = breakfast.objects.find(object => object.id === 'leave-inn');
const chapelExit = chapel.objects.find(object => object.id === 'leave-chapel-for-nantucket');
const shipChoice = harbor.objects.find(object => object.id === 'pequod-gangplank');
const chapelWalkExit = chapelWalk.objects.find(object => object.id === 'chapel-entry');
const packetArrival = packetPassage.objects.find(object => object.id === 'packet-arrival');
assert.equal(breakfastExit.transition.sceneId, 'new-bedford-chapel-walk');
assert.equal(chapelWalkExit.transition.sceneId, 'whalemans-chapel');
assert.equal(chapelExit.transition.sceneId, 'nantucket-packet-passage');
assert.equal(packetArrival.transition.sceneId, 'nantucket-harbor');
assert.equal(shipChoice.choices.find(choice => choice.label === 'Pequod').transition.sceneId, 'nantucket-elijah-warning');
assert.deepEqual(shipChoice.choices.map(choice => choice.label), ['Devil-Dam', 'Tit-bit', 'Pequod']);
for (const file of fs.readdirSync(path.join(root, 'assets')).filter(file => file.endsWith('.json'))) {
  const sourceScene = JSON.parse(fs.readFileSync(path.join(root, 'assets', file), 'utf8'));
  if (!sourceScene.sceneId || sourceScene.sceneId === 'pequod-first-morning') continue;
  for (const object of sourceScene.objects || []) {
    const transitions = [object.transition, ...(object.choices || []).map(choice => choice.transition)].filter(Boolean);
    assert.ok(transitions.every(transition => transition.sceneId !== 'pequod-first-morning'), `${sourceScene.sceneId} must not link to the first-morning draft`);
    for (const transition of transitions) {
      const targetScene = loadScene(transition.sceneId);
      assert.ok(targetScene.spawns?.[transition.spawnId], `${sourceScene.sceneId} → ${transition.sceneId} has a missing spawn '${transition.spawnId}'`);
    }
  }
}

// Drive the full book-order route and confirm its story flags unlock the next scene in sequence.
const street = loadScene('new-bedford-street');
const commonRoom = loadScene('spouter-inn-common-room');
const bedroom = loadScene('spouter-inn-bedroom');
const breakfastRoom = breakfast;
const routeState = {};
function interactAt(game, object) {
  game.player = { ...object.anchor };
  assert.equal(game.nearbyInteraction(), object, `Expected ${object.id} to be the selected hotspot`);
  game.interact();
}
let routeGame = fakeGame(street, routeState, street.player.start);
const streetDoor = street.objects.find(object => object.id === 'spouter-inn-door');
interactAt(routeGame, streetDoor);
routeGame.closeDialogue();
assert.deepEqual(routeGame.loadedScene, { sceneId: 'spouter-inn-common-room', spawnId: 'from-street' });

routeGame = fakeGame(commonRoom, routeState, commonRoom.player.start);
const peter = commonRoom.objects.find(object => object.id === 'peter-coffin');
const stairs = commonRoom.objects.find(object => object.id === 'stairs-to-bedroom');
assert.equal(routeGame.isObjectAvailable(stairs), false);
interactAt(routeGame, peter);
routeGame.closeDialogue();
assert.equal(routeState.peterSpoken, true);
assert.equal(routeGame.isObjectAvailable(stairs), true);
interactAt(routeGame, stairs);
routeGame.closeDialogue();
assert.deepEqual(routeGame.loadedScene, { sceneId: 'spouter-inn-bedroom', spawnId: 'from-common-room' });

routeGame = fakeGame(bedroom, routeState, bedroom.player.start);
const wait = bedroom.objects.find(object => object.id === 'wait-for-harpooneer');
const queequeg = bedroom.objects.find(object => object.id === 'queequeg');
const downstairs = bedroom.objects.find(object => object.id === 'downstairs');
assert.equal(routeGame.isObjectAvailable(wait), true);
assert.equal(routeGame.isObjectAvailable(downstairs), false);
interactAt(routeGame, wait);
routeGame.closeDialogue();
assert.equal(routeState.queequegArrived, true);
interactAt(routeGame, queequeg);
routeGame.closeDialogue();
assert.equal(routeState.queequegBond, true);
assert.equal(routeGame.isObjectAvailable(downstairs), true);
interactAt(routeGame, downstairs);
routeGame.closeDialogue();
assert.deepEqual(routeGame.loadedScene, { sceneId: 'spouter-inn-breakfast-room', spawnId: 'from-bedroom' });

routeGame = fakeGame(breakfastRoom, routeState, breakfastRoom.player.start);
const breakfastTable = breakfastRoom.objects.find(object => object.id === 'breakfast-table');
assert.equal(routeGame.isObjectAvailable(breakfastExit), false);
interactAt(routeGame, breakfastTable);
routeGame.closeDialogue();
assert.equal(routeState.readyForChapel, true);
assert.equal(routeGame.isObjectAvailable(breakfastExit), true);
interactAt(routeGame, breakfastExit);
routeGame.closeDialogue();
assert.deepEqual(routeGame.loadedScene, { sceneId: 'new-bedford-chapel-walk', spawnId: 'from-breakfast-room' });

routeGame = fakeGame(chapelWalk, routeState, chapelWalk.player.start);
assert.equal(routeGame.isObjectAvailable(chapelWalkExit), true);
interactAt(routeGame, chapelWalkExit);
routeGame.closeDialogue();
assert.deepEqual(routeGame.loadedScene, { sceneId: 'whalemans-chapel', spawnId: 'from-street' });

routeGame = fakeGame(chapel, routeState, chapel.player.start);
const mappleObject = chapel.objects.find(object => object.id === 'father-mapple');
assert.equal(routeGame.isObjectAvailable(chapelExit), false);
interactAt(routeGame, mappleObject);
routeGame.closeDialogue();
assert.equal(routeState.mappleSermonHeard, true);
assert.equal(routeGame.isObjectAvailable(chapelExit), true);
interactAt(routeGame, chapelExit);
routeGame.closeDialogue();
assert.deepEqual(routeGame.loadedScene, { sceneId: 'nantucket-packet-passage', spawnId: 'from-chapel' });

routeGame = fakeGame(packetPassage, routeState, packetPassage.player.start);
assert.equal(routeGame.isObjectAvailable(packetArrival), true);
interactAt(routeGame, packetArrival);
routeGame.closeDialogue();
assert.deepEqual(routeGame.loadedScene, { sceneId: 'nantucket-harbor', spawnId: 'from-packet' });

// Both secondary ships are visual-only, remain over water, and stay clear of the Pequod hotspot/solids.
const harborShips = harbor.measurementReferences.secondaryWhalingShips.vessels;
assert.deepEqual(harborShips.map(vessel => vessel.id), ['devil-dam', 'tit-bit']);
const waterlineY = Math.min(...harbor.ground.walkablePolygon.map(point => point.y));
for (const vessel of harborShips) {
  const { x, y, width, height } = vessel.bounds;
  assert.ok(y + height < waterlineY);
  const nearestX = Math.max(x - shipChoice.anchor.x, 0, shipChoice.anchor.x - (x + width));
  const nearestY = Math.max(y - shipChoice.anchor.y, 0, shipChoice.anchor.y - (y + height));
  assert.ok(Math.hypot(nearestX, nearestY) > shipChoice.interactionRadius);
  const samplePoints = [
    { x: x + width / 2, y: y + height / 2 },
    { x, y }, { x: x + width, y }, { x, y: y + height }, { x: x + width, y: y + height },
  ];
  for (const prop of harbor.props) {
    for (const point of samplePoints) assert.equal(pointInPolygon(point, prop.solidPolygon), false, `${vessel.id} overlaps ${prop.id}`);
  }
}

// Mapple's interaction carries the information required to enter the ship-choice scene.
const chapelGame = fakeGame(chapel, {}, { x: 680, y: 390 });
assert.equal(chapelGame.isObjectAvailable(chapelExit), false);
chapelGame.interact();
assert.equal(chapelGame.state.mappleSermonHeard, true);
assert.equal(chapelGame.isObjectAvailable(chapelExit), true);

// The optional wall-plaque clue is reachable from the walkable aisle, does not gate the route,
// and describes the novel's memorials before nudging the player toward a seasoned whaler.
const plaques = chapel.objects.find(object => object.id === 'memorial-plaques');
const inspectionSpot = { x: 510, y: 430 };
assert.ok(pointInPolygon(inspectionSpot, chapel.ground.walkablePolygon));
assert.ok(circleOnWalkableGround(inspectionSpot, 12, chapel.ground.walkablePolygon));
assert.ok(Math.hypot(inspectionSpot.x - plaques.anchor.x, inspectionSpot.y - plaques.anchor.y) <= plaques.interactionRadius);
const mapple = chapel.objects.find(object => object.id === 'father-mapple');
assert.ok(Math.hypot(inspectionSpot.x - mapple.anchor.x, inspectionSpot.y - mapple.anchor.y) > mapple.interactionRadius);
assert.equal(chapelGame.isObjectAvailable(plaques), true);
const plaqueGame = fakeGame(chapel, {}, inspectionSpot);
assert.equal(plaqueGame.nearbyInteraction(), plaques);
plaqueGame.interact();
assert.match(plaqueGame.ui['dialogue-text'].textContent, /roeibootbemanning.*potvis/i);
assert.equal(plaqueGame.state.mappleSermonHeard, undefined);
assert.equal(plaqueGame.pendingTransition, null);
assert.equal(plaqueGame.isObjectAvailable(chapelExit), false);

// Wrong ships give narrative feedback. Choosing the Pequod signs the articles, then Elijah's warning leads aboard.
const harborGame = fakeGame(harbor, { mappleSermonHeard: true }, { x: shipChoice.anchor.x, y: shipChoice.anchor.y });
harborGame.interact();
assert.deepEqual(harborGame.ui['dialogue-choices'].children.map(button => button.textContent), ['Devil-Dam', 'Tit-bit', 'Pequod']);
harborGame.ui['dialogue-choices'].children[0].click();
assert.equal(harborGame.pendingTransition, null);
assert.match(harborGame.ui['dialogue-text'].textContent, /naam/i);
harborGame.ui['dialogue-choices'].children[1].click();
assert.equal(harborGame.pendingTransition, null);
assert.match(harborGame.ui['dialogue-text'].textContent, /lange walvisreis/i);
harborGame.ui['dialogue-choices'].children[2].click();
assert.equal(harborGame.state.pequodArticlesSigned, true);
assert.deepEqual(harborGame.pendingTransition, { sceneId: 'nantucket-elijah-warning', spawnId: 'from-ship-choice' });
harborGame.closeDialogue();
assert.deepEqual(harborGame.loadedScene, { sceneId: 'nantucket-elijah-warning', spawnId: 'from-ship-choice' });
const elijahScene = loadScene('nantucket-elijah-warning');
const elijahGame = fakeGame(elijahScene, harborGame.state, elijahScene.player.start);
elijahGame.interact();
assert.equal(elijahGame.state.elijahWarningHeard, true);
assert.equal(elijahGame.ui['dialogue-choices'].children.length, 3);
elijahGame.ui['dialogue-choices'].children[0].click();
assert.equal(elijahGame.state.ishmaelElijahAskedAboutAhab, true);
elijahGame.closeDialogue();
assert.deepEqual(elijahGame.loadedScene, { sceneId: 'pequod-deck', spawnId: 'from-harbor' });

// Port-side occlusion must not cover a walkable inboard point where Ishmael previously disappeared.
const deck = loadScene('pequod-deck');
const portBulwark = deck.props.find(prop => prop.id === 'port-bulwark-collision');
assert.equal(pointInPolygon({ x: 400, y: 600 }, portBulwark.occlusionPolygon), false);
assert.deepEqual(portBulwark.occlusionPolygon, portBulwark.solidPolygon);

// Every scene-authored journal reference resolves to a unique, readable entry.
const journalIds = new Set(journalManifest.entries.map(entry => entry.id));
assert.equal(journalIds.size, journalManifest.entries.length);
for (const file of fs.readdirSync(path.join(root, 'assets')).filter(file => file.endsWith('.json'))) {
  const scene = JSON.parse(fs.readFileSync(path.join(root, 'assets', file), 'utf8'));
  for (const object of scene.objects || []) {
    const references = [object.journalEntry, ...(object.choices || []).map(choice => choice.journalEntry)].filter(Boolean);
    for (const entryId of references) assert.ok(journalIds.has(entryId), `${scene.sceneId} references unknown journal entry '${entryId}'`);
  }
}

// Journal entries deduplicate and story flags/entries survive a reload through localStorage.
const storedProgress = new Map();
context.window.localStorage = {
  getItem: key => storedProgress.get(key) || null,
  setItem: (key, value) => storedProgress.set(key, value),
};
const journalGame = fakeGame(deck, { mappleSermonHeard: true }, { x: 0, y: 0 });
journalGame.journalEntryIds = [];
journalGame.journalEntries = new Map(journalManifest.entries.map(entry => [entry.id, entry]));
journalGame.renderJournal = () => {};
journalGame.updateJournalCount = () => {};
journalGame.addJournalEntry('jonah-sermon');
journalGame.addJournalEntry('jonah-sermon');
journalGame.saveProgress();
assert.deepEqual(journalGame.journalEntryIds, ['jonah-sermon']);
const restoredProgress = journalGame.restoreProgress();
assert.equal(restoredProgress.flags.mappleSermonHeard, true);
assert.deepEqual(Array.from(restoredProgress.journalEntries), ['jonah-sermon']);
journalGame.mode = 'play';
journalGame.keys = new Set();
journalGame.ui['journal-panel'] = new FakeElement();
journalGame.ui['journal-toggle'] = new FakeElement();
journalGame.ui['close-journal'] = new FakeElement();
journalGame.toggleJournal();
assert.equal(journalGame.journalOpen, true);
assert.equal(journalGame.ui['journal-toggle'].attributes['aria-expanded'], 'true');
assert.equal(journalGame.ui['close-journal'].focused, true);
journalGame.closeJournal();
assert.equal(journalGame.journalOpen, false);
assert.equal(journalGame.ui['journal-toggle'].attributes['aria-expanded'], 'false');
assert.equal(journalGame.ui['journal-toggle'].focused, true);

console.log('Adventure flow tests passed: route, ship choices, scene entries, persistent journal controls, and deck visibility.');
