const W = 1376;
const H = 768;
const CROP_H = 400;
const canvas = document.querySelector('#scene');
const ctx = canvas.getContext('2d', { alpha: false });
const status = document.querySelector('#status');
const phaseLabel = document.querySelector('#phase-label');
const crewStatus = document.querySelector('#crew-status');
const phaseButtons = [...document.querySelectorAll('[data-phase]')];
const base = new Image();
let baseLoaded = false;
base.onload = () => { baseLoaded = true; status.textContent = 'Art geladen; start de visuele jacht hieronder.'; };
base.onerror = () => { status.textContent = 'Kon de basiscompositie niet laden. Herlaad de preview.'; };
base.src = '/game2d/base.png';
const artPaths = {
  'sound-dive': '/game2d/sound-dive.png',
  escaped: '/game2d/escaped.png',
  hit: '/game2d/whale-hit.png',
  'whale-tow': '/game2d/whale-tow.png',
  exhausted: '/game2d/whale-exhausted.png',
  cut: '/game2d/line-cut.png',
  snapped: '/game2d/line-snapped.png',
};
const art = {};
const spritePaths = {
  whale: '/game2d/whale-sprite.png',
  starbuck: '/game2d/crew/starbuck.png',
  queequeg: '/game2d/crew/queequeg.png',
  unnamed_1: '/game2d/crew/rower-01.png',
  unnamed_2: '/game2d/crew/rower-02.png',
  unnamed_3: '/game2d/crew/rower-03.png',
};
const sprites = {};
for (const [key, path] of Object.entries(spritePaths)) {
  const image = new Image();
  image.onload = () => { if (key === 'whale') status.textContent = 'Losse 2D-sprites geladen; W/S en A/D bewegen de speeltest.'; };
  image.onerror = () => { status.textContent = `2D-sprite kon niet laden: ${key}.`; };
  image.src = path;
  sprites[key] = image;
}
function getArt(key) {
  if (!art[key]) {
    const image = new Image();
    image.onload = () => {
      if (key === currentArtKey()) status.textContent = `Fasebeeld geladen: ${phaseNames[phase] ?? phase}.`;
    };
    image.onerror = () => { status.textContent = `Fasebeeld kon niet laden: ${key}.`; };
    image.src = artPaths[key];
    art[key] = image;
  }
  return art[key];
}
const start = {
  starbuck: { x: 690, y: 690 },
  queequeg: { x: 690, y: 550 },
  unnamed_1: { x: 600, y: 585 },
  unnamed_2: { x: 870, y: 615 },
  unnamed_3: { x: 480, y: 645 },
};
let crew = structuredClone(start);
let phase = 'spout';
let postDart = false;
let swapStart = 0;
let hitFrameUntil = 0;
let rowingClock = 0;
let rowing = false;
let brace = false;
let rightHeld = false;
let keys = new Set();
let aim = { x: 688, y: 384, inside: false };
let splashUntil = 0;
let hitUntil = 0;
let tension = 0.15;
let payout = 24;
let cut = false;
let lastTime = 0;
let steerAxis = 0;
let whaleDistance = 24;
let rowSpeed = 0;
const phaseNames = {
  spout: 'Spout · nadering', sound: 'Sound · duik', harpoon: 'Harpoenvenster',
  hit: 'Treffer', tow: 'Tow · lijn loopt', exhausted: 'Exhausted',
  cut: 'Lijn gekapt', snapped: 'Lijn gebroken', towed: 'Meegesleept', escaped: 'Ontsnapt',
};
const rect = { x: 540, y: 286, w: 334, h: 104 };
const ropeFrom = { x: 686, y: 442 };
const ropeTo = { x: 575, y: 346 };

function smooth(t) { return t * t * (3 - 2 * t); }
function posAt(id, now) {
  const from = start[id];
  const to = id === 'starbuck' ? start.queequeg : id === 'queequeg' ? start.starbuck : from;
  if (!postDart) return { ...from };
  const t = Math.max(0, Math.min(1, (now - swapStart) / 850));
  if (t >= 1) return { ...to };
  const side = Math.sin(t * Math.PI) * 36 * (id === 'starbuck' ? 1 : id === 'queequeg' ? -1 : 0);
  const eased = smooth(t);
  return { x: from.x + (to.x - from.x) * eased + side, y: from.y + (to.y - from.y) * eased };
}
function aftId(now) {
  return posAt('starbuck', now).y >= posAt('queequeg', now).y ? 'starbuck' : 'queequeg';
}
function scaleAt(y) { return 0.58 + Math.max(0, Math.min(1, (y - 550) / 140)) * 0.58; }
const crewReferenceHeightPx = 260;
const baseSpriteScale = {
  starbuck: crewReferenceHeightPx / 661,
  queequeg: crewReferenceHeightPx / 128,
  unnamed_1: crewReferenceHeightPx / 712,
  unnamed_2: crewReferenceHeightPx / 994,
  unnamed_3: crewReferenceHeightPx / 901,
};
function drawCrewSprite(id, p, depth, now) {
  const image = sprites[id];
  if (!image?.complete || !image.naturalWidth) return;
  const scale = baseSpriteScale[id] * depth;
  const sourceW = id === 'queequeg' ? 64 : image.naturalWidth;
  const sourceH = id === 'queequeg' ? 128 : image.naturalHeight;
  const destW = sourceW * scale; const destH = sourceH * scale;
  const bob = Math.sin(now * .0022 + p.y * .01) * 1.15;
  const stroke = phase === 'spout' || phase === 'harpoon' || phase === 'tow' ? Math.sin(now * .007 + p.y * .01) * .025 : .008;
  ctx.save(); ctx.translate(p.x, p.y - destH * .5 + bob); ctx.rotate(stroke);
  if (id === 'queequeg') {
    const frame = Math.floor(now / 150) % 9;
    ctx.drawImage(image, frame * 64, 128, 64, 128, -destW * .5, -destH * .5, destW, destH);
  } else {
    ctx.drawImage(image, -destW * .5, -destH * .5, destW, destH);
  }
  ctx.restore();
}
function whaleTargetRect(now) {
  const x = 706 + Math.max(-48, Math.min(126, (whaleDistance - 24) * 3));
  const y = 338 + Math.sin(now * .0018) * 3;
  return { x: x - rect.w * .5, y: y - rect.h * .5, w: rect.w, h: rect.h, cx: x, cy: y };
}
function currentArtKey() {
  if (phase === 'spout' || phase === 'approach' || phase === 'harpoon') return 'sound-dive';
  if (phase === 'sound') return 'escaped';
  if (phase === 'hit' && performance.now() < hitFrameUntil) return 'hit';
  if (phase === 'tow' || phase === 'towed') return 'whale-tow';
  if (phase === 'exhausted') return 'exhausted';
  if (phase === 'cut') return 'cut';
  if (phase === 'snapped') return 'snapped';
  if (phase === 'escaped') return 'escaped';
  return 'sound-dive';
}
function drawFrame(now) {
  ctx.clearRect(0, 0, W, H);
  ctx.fillStyle = '#293a40'; ctx.fillRect(0, 0, W, H);
  const target = whaleTargetRect(now);
  const worldX = -steerAxis * 3.5 + Math.max(-3, Math.min(4, rowSpeed * 1.15));
  const worldY = Math.sin(now * .0042) * 1.4 + Math.max(-3, Math.min(4, rowSpeed * 1.15)) * .45;
  ctx.save(); ctx.translate(worldX, worldY);
  if (baseLoaded) ctx.drawImage(base, 0, 0, W, H);
  else {
    ctx.fillStyle = '#f0e5ca'; ctx.font = '600 24px Georgia, serif';
    ctx.fillText('De sloep vaart zo uit…', 72, 112);
  }

  const phasePlate = !['spout','approach','harpoon','hit','tow'].includes(phase);
  if (phasePlate) {
    const image = getArt(currentArtKey());
    if (image?.complete && image.naturalWidth) {
      const cw = Math.min(image.naturalWidth, W);
      ctx.drawImage(image, 0, 0, cw, CROP_H, (W - cw) / 2, 0, cw, CROP_H);
    }
  } else if (sprites.whale?.complete && sprites.whale.naturalWidth) {
    const rangeScale = Math.max(.72, Math.min(1.08, 1 - Math.max(0, whaleDistance - 24) * .004));
    const scale = .34 * rangeScale;
    const destW = sprites.whale.naturalWidth * scale; const destH = sprites.whale.naturalHeight * scale;
    const swimBob = Math.sin(now * .0018) * 3;
    ctx.save(); ctx.translate(target.cx, target.cy + swimBob); ctx.rotate(Math.sin(now * .00125) * .018);
    ctx.drawImage(sprites.whale, -destW / 2, -destH / 2, destW, destH); ctx.restore();
  }

  const aftStation = aftId(now);
  const rowIds = ['starbuck','queequeg','unnamed_1','unnamed_2','unnamed_3']
    .filter(id => id !== aftStation && id !== 'starbuck');
  rowIds.forEach((id, i) => {
    const p = posAt(id, now); const s = scaleAt(p.y);
    const stroke = phase === 'spout' || phase === 'harpoon' || phase === 'tow' ? Math.sin(now * .007 + i * .72) * .22 : 0;
    const side = i % 2 === 0 ? -1 : 1;
    const pivot = { x:p.x + side * 10 * s, y:p.y - 8 * s };
    const blade = { x:pivot.x + side * (82 + i * 7) * s, y:pivot.y + 25 * s + stroke * 25 * s };
    ctx.strokeStyle = '#241f1b'; ctx.lineWidth = Math.max(3, 6 * s); ctx.lineCap = 'square';
    ctx.beginPath(); ctx.moveTo(pivot.x,pivot.y); ctx.lineTo(blade.x,blade.y); ctx.stroke();
    ctx.strokeStyle = '#796b57'; ctx.lineWidth = Math.max(1.5,3 * s); ctx.beginPath(); ctx.moveTo(pivot.x,pivot.y); ctx.lineTo(blade.x,blade.y); ctx.stroke();
  });
  const people = ['starbuck','queequeg','unnamed_1','unnamed_2','unnamed_3']
    .map(id => ({ id, p: posAt(id, now) })).sort((a,b) => a.p.y-b.p.y);
  for (const person of people) drawCrewSprite(person.id, person.p, scaleAt(person.p.y), now);
  if (aftStation !== 'starbuck') {
    const aft = posAt(aftStation, now); const steerEnd = { x:aft.x+60, y:aft.y-50 };
    ctx.strokeStyle = '#241f1b'; ctx.lineWidth = 8; ctx.beginPath(); ctx.moveTo(aft.x+18,aft.y-12); ctx.lineTo(steerEnd.x,steerEnd.y); ctx.stroke();
    ctx.strokeStyle = '#a38a62'; ctx.lineWidth = 4; ctx.beginPath(); ctx.moveTo(aft.x+18,aft.y-12); ctx.lineTo(steerEnd.x,steerEnd.y); ctx.stroke();
  }

  if (phase === 'harpoon') {
    ctx.strokeStyle = '#eee1bb'; ctx.lineWidth = 2; const k=16;
    [[target.x,target.y,1,1],[target.x+target.w,target.y,-1,1],[target.x,target.y+target.h,1,-1],[target.x+target.w,target.y+target.h,-1,-1]].forEach(([cx,cy,sx,sy]) => {
      ctx.beginPath(); ctx.moveTo(cx,cy); ctx.lineTo(cx+sx*k,cy); ctx.moveTo(cx,cy); ctx.lineTo(cx,cy+sy*k); ctx.stroke();
    });
  }
  if (phase === 'tow' || phase === 'towed' || phase === 'cut' || phase === 'snapped') {
    const mid={x:(ropeFrom.x+ropeTo.x)/2,y:(ropeFrom.y+ropeTo.y)/2+6+(1-tension)*(8+payout/40*24)};
    ctx.strokeStyle=`rgb(${Math.round(178-55*tension)},${Math.round(154-75*tension)},${Math.round(113-42*tension)})`; ctx.lineWidth=4; ctx.beginPath(); ctx.moveTo(ropeFrom.x,ropeFrom.y);
    if (phase==='cut') { ctx.lineTo(mid.x-6,mid.y); ctx.moveTo(mid.x+6,mid.y); ctx.lineTo(ropeTo.x,ropeTo.y); }
    else if (phase==='snapped') { ctx.lineTo(mid.x-18,mid.y-5); ctx.moveTo(mid.x+20,mid.y+5); ctx.lineTo(ropeTo.x,ropeTo.y); }
    else { ctx.lineTo(mid.x,mid.y); ctx.lineTo(ropeTo.x,ropeTo.y); } ctx.stroke();
  }
  if (now < splashUntil) {
    const t=1-(splashUntil-now)/500; ctx.strokeStyle=`rgba(223,239,232,${1-t})`; ctx.lineWidth=2;
    ctx.beginPath(); ctx.arc(aim.x-worldX,aim.y-worldY,8+28*t,0,Math.PI*2); ctx.stroke();
  }
  if (now < hitUntil) {
    const t=1-(hitUntil-now)/420; ctx.strokeStyle=`rgba(255,239,196,${1-t})`; ctx.lineWidth=3;
    ctx.beginPath(); ctx.arc(target.cx,target.cy,28+38*t,0,Math.PI*2); ctx.stroke();
  }
  ctx.restore();
  if (aim.inside) {
    ctx.strokeStyle='#fff5d5'; ctx.lineWidth=2; ctx.beginPath(); ctx.moveTo(aim.x-10,aim.y); ctx.lineTo(aim.x+10,aim.y); ctx.moveTo(aim.x,aim.y-10); ctx.lineTo(aim.x,aim.y+10); ctx.stroke();
    ctx.beginPath(); ctx.arc(aim.x,aim.y,3,0,Math.PI*2); ctx.stroke();
  }
  requestAnimationFrame(drawFrame);
}
function setPhase(next, { swap = false } = {}) {
  phase = next;
  if (swap && !postDart) { postDart = true; swapStart = performance.now(); }
  phaseLabel.textContent = phaseNames[next] ?? next;
  phaseButtons.forEach(button => button.classList.toggle('active', button.dataset.phase === next));
  const after = postDart || swap;
  crewStatus.textContent = after
    ? '5 zichtbaar · Starbuck naar de boeg · Queequeg achterin'
    : '5 zichtbaar · Starbuck achterin · Queequeg voorste riem';
  status.textContent = next === 'harpoon'
    ? 'Harpoenvenster: richt op de walvis. Houd RMB vast en klik LMB voor een treffer-/misser-test.'
    : `${phaseNames[next] ?? next} · wisselt alleen de visualisatie; de Godot-HuntFlow blijft leidend.`;
  if (next === 'hit') {
    hitFrameUntil = performance.now() + 420;
    hitUntil = hitFrameUntil;
    setTimeout(() => { if (phase === 'hit') setPhase('tow', { swap: true }); }, 420);
  }
  cut = next === 'cut';
}
phaseButtons.forEach(button => button.addEventListener('click', () => {
  // Phase-art browsing is not evidence of a successful dart; keep crew stations unchanged.
  setPhase(button.dataset.phase);
}));
document.querySelector('#dart-button').addEventListener('click', () => setPhase('tow', { swap: true }));
document.querySelector('#reset-button').addEventListener('click', () => {
  postDart = false; swapStart = 0; tension = .15; payout = 24; cut = false; rowSpeed = 0; whaleDistance = 24;
  setPhase('spout'); status.textContent = 'Reset: Starbuck staat weer achterin; Queequeg roeit vooraan.';
});

canvas.addEventListener('pointermove', event => {
  const box = canvas.getBoundingClientRect();
  aim = { x:(event.clientX-box.left)*W/box.width, y:(event.clientY-box.top)*H/box.height, inside:true };
});
canvas.addEventListener('pointerleave', () => { aim.inside = false; });
canvas.addEventListener('contextmenu', event => event.preventDefault());
canvas.addEventListener('pointerdown', event => {
  if (event.button === 2) { rightHeld = true; return; }
  if (event.button !== 0 || phase !== 'harpoon') return;
  const target = whaleTargetRect(performance.now());
  const worldX = -steerAxis * 3.5 + Math.max(-3, Math.min(4, rowSpeed * 1.15));
  const worldY = Math.sin(performance.now() * .0042) * 1.4 + Math.max(-3, Math.min(4, rowSpeed * 1.15)) * .45;
  const inTarget = aim.x >= target.x+worldX && aim.x <= target.x+target.w+worldX && aim.y >= target.y+worldY && aim.y <= target.y+target.h+worldY;
  if (rightHeld && inTarget) {
    hitUntil = performance.now() + 420;
    phase = 'hit';
    setPhase('hit');
    status.textContent = 'Treffer: de bemanning wisselt pas nu van station, wanneer de walvis de sloep meetrekt.';
  } else {
    splashUntil = performance.now() + 500;
    status.textContent = rightHeld ? 'Misser: buiten de aangenomen aimzone; de crew wisselt niet van plek.' : 'RMB vasthouden en dan LMB klikken om te werpen.';
  }
});
window.addEventListener('pointerup', event => { if (event.button === 2) rightHeld = false; });
window.addEventListener('keydown', event => {
  const key = event.key.toLowerCase();
  if (['w','a','s','d','e','q'].includes(key)) event.preventDefault();
  keys.add(key);
  if (key === 'q' && phase === 'tow') setPhase('cut');
});
window.addEventListener('keyup', event => keys.delete(event.key.toLowerCase()));
function tick(now) {
  const dt = Math.min(.05, Math.max(0, (now-lastTime)/1000 || 0)); lastTime = now;
  const rowAxis = Number(keys.has('w')) - Number(keys.has('s'));
  const approachPhase = ['spout','approach','harpoon'].includes(phase);
  rowing = approachPhase && rowAxis !== 0;
  if (approachPhase) {
    if (rowAxis > 0) rowSpeed = Math.min(2.5, rowSpeed + 1.5 * dt);
    else if (rowAxis < 0) rowSpeed = Math.max(-.8, rowSpeed - 1.5 * dt);
    else rowSpeed = Math.sign(rowSpeed) * Math.max(0, Math.abs(rowSpeed) - dt);
    whaleDistance = Math.max(0, whaleDistance + .45 * dt - rowSpeed * dt);
  } else if (phase === 'sound' || phase === 'escaped') {
    whaleDistance += .45 * dt;
  }
  if (rowing) rowingClock += dt*7;
  if (phase === 'tow') {
    const lineAxis = Number(keys.has('w')) - Number(keys.has('s'));
    tension = Math.max(0,Math.min(1,tension+dt*(.09+Math.max(0,lineAxis)*.18-Math.max(0,-lineAxis)*.34-(keys.has('e') ? .28 : 0))));
    payout = Math.max(0,Math.min(40,payout-lineAxis*dt*2));
  }
  steerAxis = Number(keys.has('d')) - Number(keys.has('a'));
  requestAnimationFrame(tick);
}
base.addEventListener('error', () => { status.textContent = 'Kon de bevroren artreferentie niet laden.'; });
requestAnimationFrame(drawFrame);
requestAnimationFrame(tick);
