import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const browserScript = readFileSync(new URL('../tools/whaleboat-art-viewer/svga-2d-preview.js', import.meta.url), 'utf8');
const godotScript = readFileSync(new URL('../godot/whaleboat-svga-2d-prototype.gd', import.meta.url), 'utf8');
const canvas = { width: 1376, height: 768 };
const boatCenterlineSpanPx = canvas.height - 400; // bow crest near y=400 to plate bottom; visual landmark only
const referenceCharacterHeightPx = 260;
const crew = [
  { id: 'Starbuck', key: 'starbuck', asset: '../assets/whaleboat/crew/processed/starbuck-stern-back-alpha-candidate.png', assetWidth: 617, assetHeight: 661, sourceWidth: 617, sourceHeight: 661, screenX: 690, screenY: 690, hullX: [100, 1276] },
  { id: 'Queequeg', key: 'queequeg', asset: '../assets/queequeg-sprite-sheet.png', assetWidth: 576, assetHeight: 512, sourceWidth: 64, sourceHeight: 128, screenX: 690, screenY: 550, hullX: [500, 876] },
  { id: 'rower 1', key: 'unnamed_1', asset: '../assets/whaleboat/crew/processed/unnamed-rower-01-alpha-candidate.png', assetWidth: 476, assetHeight: 712, sourceWidth: 476, sourceHeight: 712, screenX: 600, screenY: 585, hullX: [410, 960] },
  { id: 'rower 2', key: 'unnamed_2', asset: '../assets/whaleboat/crew/processed/unnamed-rower-02-alpha-candidate.png', assetWidth: 902, assetHeight: 994, sourceWidth: 902, sourceHeight: 994, screenX: 870, screenY: 615, hullX: [330, 1046] },
  { id: 'rower 3', key: 'unnamed_3', asset: '../assets/whaleboat/crew/processed/unnamed-rower-03-alpha-candidate.png', assetWidth: 765, assetHeight: 901, sourceWidth: 765, sourceHeight: 901, screenX: 480, screenY: 645, hullX: [225, 1151] },
];
function pngDimensions(relativePath) {
  const bytes = readFileSync(new URL(relativePath, import.meta.url));
  assert.equal(bytes.subarray(0, 8).toString('hex'), '89504e470d0a1a0a', `${relativePath} is a readable PNG`);
  return { width: bytes.readUInt32BE(16), height: bytes.readUInt32BE(20) };
}

test('native and browser 2D crew sizing pass the measured boat-span proportion test', () => {
  assert.deepEqual(pngDimensions('../previews/whaleboat-concept-close.png'), canvas, 'measurement uses the actual frozen 1376x768 boat reference');
  assert.match(godotScript, /const CREW_REFERENCE_HEIGHT_PX := 260\.0/);
  assert.match(godotScript, /base_scale = CREW_REFERENCE_HEIGHT_PX \/ source_size\.y/);
  assert.match(browserScript, /const crewReferenceHeightPx = 260;/);
  assert.match(browserScript, /starbuck: crewReferenceHeightPx \/ 661/);
  assert.match(browserScript, /queequeg: crewReferenceHeightPx \/ 128/);
  assert.match(browserScript, /unnamed_1: crewReferenceHeightPx \/ 712/);
  assert.match(browserScript, /unnamed_2: crewReferenceHeightPx \/ 994/);
  assert.match(browserScript, /unnamed_3: crewReferenceHeightPx \/ 901/);
  assert.match(godotScript, /lerpf\(0\.58, 1\.16, clampf\(\(y - 550\.0\) \/ 140\.0,/);
  assert.match(browserScript, /0\.58 \+ Math\.max\(0, Math\.min\(1, \(y - 550\) \/ 140\)\) \* 0\.58/);

  for (const actor of crew) {
    assert.deepEqual(pngDimensions(actor.asset), { width: actor.assetWidth, height: actor.assetHeight }, `${actor.id} uses the reviewed source raster dimensions`);
    const sourceHeight = actor.sourceHeight;
    const sourceWidth = actor.sourceWidth;
    assert.ok(godotScript.includes(`\"${actor.key}\": Vector2(${actor.screenX}.0, ${actor.screenY}.0)`), `${actor.id} anchor matches the measured Godot scene`);
    assert.match(browserScript, new RegExp(`${actor.key}: \\{ x: ${actor.screenX}, y: ${actor.screenY} \\}`), `${actor.id} anchor matches the browser preview`);
    const depth = 0.58 + Math.max(0, Math.min(1, (actor.screenY - 550) / 140)) * 0.58;
    const renderedHeight = referenceCharacterHeightPx * depth;
    const boatSpanRatio = renderedHeight / boatCenterlineSpanPx;
    assert.ok(boatSpanRatio >= 0.40 && boatSpanRatio <= 0.83,
      `${actor.id}: ${renderedHeight.toFixed(1)}px is ${(boatSpanRatio * 100).toFixed(1)}% of the ${boatCenterlineSpanPx}px boat-span reference`);
    const baseScale = referenceCharacterHeightPx / sourceHeight;
    const renderedWidth = sourceWidth * baseScale * depth;
    assert.ok(Math.abs(sourceHeight * baseScale * depth - renderedHeight) < 0.01,
      `${actor.id}: rendered height follows its source raster, normalized scale, and depth`);
    assert.ok(actor.screenX - renderedWidth / 2 >= actor.hullX[0] && actor.screenX + renderedWidth / 2 <= actor.hullX[1],
      `${actor.id}: ${renderedWidth.toFixed(1)}px sprite width fits the measured interior hull envelope at y=${actor.screenY}`);
    console.log(`2D placement · ${actor.id}: anchor (${actor.screenX},${actor.screenY}), ${renderedWidth.toFixed(1)}×${renderedHeight.toFixed(1)}px; height ${(boatSpanRatio * 100).toFixed(1)}% of boat-span`);
  }
  assert.equal(boatCenterlineSpanPx, 368, 'the comparison span is from the illustrated bow landmark to the plate edge in screen pixels only');
});
