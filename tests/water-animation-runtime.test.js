const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.resolve(__dirname, '..');
const scene = JSON.parse(fs.readFileSync(path.join(root, 'assets/pequod-masthead-watch.json'), 'utf8'));
const contextCalls = [];
class FakeImage {
  constructor() { this.handlers = {}; this.complete = true; this.naturalWidth = 1365; }
  addEventListener(type, handler) { this.handlers[type] = handler; }
  set src(value) { this._src = value; }
  get src() { return this._src; }
}
const compositeStack = [];
const layerContext = {
  globalCompositeOperation: 'source-over',
  clearRect(...args) { contextCalls.push(['clearRect', ...args]); },
  save() { compositeStack.push(this.globalCompositeOperation); contextCalls.push(['save']); },
  restore() { this.globalCompositeOperation = compositeStack.pop(); contextCalls.push(['restore']); },
  beginPath() { contextCalls.push(['beginPath']); },
  rect(...args) { contextCalls.push(['rect', ...args]); },
  clip() { contextCalls.push(['clip']); },
  moveTo(...args) { contextCalls.push(['moveTo', ...args]); },
  quadraticCurveTo(...args) { contextCalls.push(['quadraticCurveTo', ...args]); },
  stroke() { contextCalls.push(['stroke']); },
  drawImage(image, ...args) { contextCalls.push(['maskDraw', image, ...args]); },
};
const offscreen = {
  width: 0,
  height: 0,
  getContext: () => layerContext,
};
const runtimeContext = {
  window: {},
  Image: FakeImage,
  document: { createElement: () => offscreen },
};
vm.createContext(runtimeContext);
const gameSource = fs.readFileSync(path.join(root, 'game.js'), 'utf8')
  .replace('window.pequodGame = startGame();', 'globalThis.Runtime = { HarborAdventure };');
vm.runInContext(gameSource, runtimeContext);
const { HarborAdventure } = runtimeContext.Runtime;
const game = Object.create(HarborAdventure.prototype);
game.draw = () => {};
const layers = game.loadAnimationLayers(scene);
assert.equal(layers.size, 1, 'enabled water shimmer is registered by the scene runtime');
assert.equal(layers.get('water').mask.src, 'assets/pequod-masthead-watch-water-mask.png');
assert.equal(offscreen.width, 1365);
assert.equal(offscreen.height, 768);
game.scene = scene;
game.animationLayers = layers;
const mainDraws = [];
game.drawAnimationLayers({ drawImage: (...args) => mainDraws.push(args) }, 12.5);
assert.ok(contextCalls.some(call => call[0] === 'quadraticCurveTo'), 'animated wavelets are drawn');
assert.ok(contextCalls.some(call => call[0] === 'rect' && call[1] === 0 && call[2] === 325 && call[3] === 1365 && call[4] === 285), 'animation rendering is clipped to configured sea bounds');
assert.ok(contextCalls.some(call => call[0] === 'maskDraw' && call[1] === layers.get('water').mask), 'the alpha mask is applied to the animated layer');
const firstWaveStart = contextCalls.find(call => call[0] === 'moveTo').slice(1);
const previousCalls = contextCalls.length;
game.drawAnimationLayers({ drawImage: (...args) => mainDraws.push(args) }, 14.5);
const nextWaveStart = contextCalls.slice(previousCalls).find(call => call[0] === 'moveTo').slice(1);
assert.notDeepEqual(nextWaveStart, firstWaveStart, 'wavelets drift over time rather than remaining a static overlay');
assert.equal(layerContext.globalCompositeOperation, 'source-over', 'offscreen compositing state is restored');
assert.equal(mainDraws.length, 2, 'each frame composites the masked animated water over the static background');
assert.equal(mainDraws[0][0], offscreen);
console.log('Water animation runtime passed: scene metadata loads, wavelets drift, and the water alpha mask gates the overlay.');
