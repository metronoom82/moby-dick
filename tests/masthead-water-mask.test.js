const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const zlib = require('node:zlib');

const root = path.resolve(__dirname, '..');
const scene = JSON.parse(fs.readFileSync(path.join(root, 'assets/pequod-masthead-watch.json'), 'utf8'));
const maskPath = path.join(root, 'assets', scene.animationLayers.water.maskFile);
const png = fs.readFileSync(maskPath);
assert.equal(png.subarray(0, 8).toString('hex'), '89504e470d0a1a0a');

let width, height, bitDepth, colorType;
const compressed = [];
for (let offset = 8; offset < png.length;) {
  const length = png.readUInt32BE(offset);
  const type = png.toString('ascii', offset + 4, offset + 8);
  const data = png.subarray(offset + 8, offset + 8 + length);
  if (type === 'IHDR') {
    width = data.readUInt32BE(0);
    height = data.readUInt32BE(4);
    bitDepth = data[8];
    colorType = data[9];
  } else if (type === 'IDAT') compressed.push(data);
  offset += 12 + length;
  if (type === 'IEND') break;
}
assert.equal(width, 1365);
assert.equal(height, 768);
assert.equal(bitDepth, 8);
assert.equal(colorType, 6, 'water mask must preserve transparent static-structure cutouts');

const bpp = 4;
const stride = width * bpp;
const raw = zlib.inflateSync(Buffer.concat(compressed));
const pixels = Buffer.alloc(height * stride);
function paeth(a, b, c) {
  const p = a + b - c;
  const pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
  return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
}
for (let y = 0; y < height; y++) {
  const src = y * (stride + 1);
  const filter = raw[src];
  const row = y * stride;
  const prev = row - stride;
  for (let i = 0; i < stride; i++) {
    const value = raw[src + 1 + i];
    const left = i >= bpp ? pixels[row + i - bpp] : 0;
    const above = y ? pixels[prev + i] : 0;
    const upperLeft = y && i >= bpp ? pixels[prev + i - bpp] : 0;
    let predictor = 0;
    if (filter === 1) predictor = left;
    else if (filter === 2) predictor = above;
    else if (filter === 3) predictor = Math.floor((left + above) / 2);
    else if (filter === 4) predictor = paeth(left, above, upperLeft);
    else assert.equal(filter, 0, `unsupported PNG filter ${filter}`);
    pixels[row + i] = (value + predictor) & 255;
  }
}
function alphaAt(x, y) { return pixels[y * stride + x * bpp + 3]; }

// The matte covers open water only; horizon, mast, stays and cross-trees stay static.
assert.equal(alphaAt(550, 500), 255, 'open sea remains animatable');
assert.equal(alphaAt(550, 310), 0, 'horizon is excluded');
assert.equal(alphaAt(683, 500), 0, 'mainmast is excluded');
assert.equal(alphaAt(633, 500), 0, 'vertical halyard is excluded');
assert.equal(alphaAt(374, 500), 0, 'left outer stay is excluded');
assert.equal(alphaAt(411, 500), 0, 'left inner stay is excluded');
assert.equal(alphaAt(958, 500), 0, 'right inner stay is excluded');
assert.equal(alphaAt(1012, 500), 0, 'right outer stay is excluded');
assert.equal(alphaAt(550, 680), 0, 'cross-trees are outside the water mask');
console.log('Masthead water mask passed: open sea is isolated; horizon, mast, rigging, and cross-trees stay static.');
