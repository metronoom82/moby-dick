import './playtest.css';
import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

const canvas = document.querySelector('#playtest-scene');
const svgaStage = document.querySelector('#svga-stage');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: false, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.75));
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.05;
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;

const scene = new THREE.Scene();
scene.background = new THREE.Color('#9eacad');
scene.fog = new THREE.Fog('#9eacad', 72, 220);
const camera = new THREE.PerspectiveCamera(60, 1, 0.05, 240);
const boatRoot = new THREE.Group();
boatRoot.name = 'BrowserPlaytestBoatRoot';
scene.add(boatRoot);
const cameraYaw = new THREE.Group();
cameraYaw.position.set(0, 2, 3.15);
boatRoot.add(cameraYaw);
const cameraPitch = new THREE.Group();
cameraYaw.add(cameraPitch);
cameraPitch.add(camera);

scene.add(new THREE.HemisphereLight('#d7dfdc', '#35454a', 1.85));
const keyLight = new THREE.DirectionalLight('#fff0d5', 2.6);
keyLight.position.set(-12, 24, 9);
keyLight.castShadow = true;
keyLight.shadow.mapSize.set(1024, 1024);
keyLight.shadow.camera.left = -34;
keyLight.shadow.camera.right = 34;
keyLight.shadow.camera.top = 30;
keyLight.shadow.camera.bottom = -30;
scene.add(keyLight);
const coolFill = new THREE.DirectionalLight('#abc9ce', 0.8);
coolFill.position.set(9, 5, -22);
scene.add(coolFill);

const ui = {
  phase: document.querySelector('#phase-chip'),
  call: document.querySelector('#call-title'),
  description: document.querySelector('#call-description'),
  phaseTime: document.querySelector('#phase-time'),
  line: document.querySelector('#line-readout'),
  eventCount: document.querySelector('#event-count'),
  log: document.querySelector('#event-log'),
  status: document.querySelector('#runtime-status'),
  loadError: document.querySelector('#load-error'),
  startOverlay: document.querySelector('#start-overlay'),
  helpOverlay: document.querySelector('#help-overlay'),
  pauseOverlay: document.querySelector('#pause-overlay'),
  resultOverlay: document.querySelector('#result-overlay'),
  styleReference: document.querySelector('#style-reference'),
};

const PHASE_LABELS = {
  approach: 'NADEREN', sounding: 'SOUND', window: 'HARPOENKANS', tow: 'TOW', exhausted: 'EXHAUSTED', result: 'UITKOMST',
};
const CALLOUT = {
  Spout: 'Spuit zichtbaar vooruit. Roei aan en houd de walvis in het zicht.',
  Sound: 'De walvis duikt. Blijf gericht; een nieuwe kans volgt na het opkomen.',
  'Surface warning': 'Oppervlaktewaarschuwing: de walvis komt zo boven.',
  Turn: 'De walvis verandert koers. Turn is gedrag, geen aparte actieve roep.',
  'Dive warning': 'Duikwaarschuwing: de harpoenkans sluit bijna.',
  Tow: 'Treffer. De walvis trekt de sloep mee; beheer de lijn.',
  Exhausted: 'De walvis verliest vaart. Houd stand tot de vangst wordt bevestigd.',
};
const SVGA_PHASE_ART = {
  approach: '/svga/spout.png',
  sounding: '/svga/sound-dive.png',
  window: '/svga/spout.png',
  tow: '/svga/whale-tow.png',
  exhausted: '/svga/whale-exhausted.png',
};
const SVGA_OUTCOME_ART = {
  CATCH: '/svga/whale-exhausted.png',
  CUT: '/svga/line-cut.png',
  SNAPPED: '/svga/line-snapped.png',
  TOWED: '/svga/whale-tow.png',
  CAPSIZED: '/svga/capsized.png',
  ESCAPED: '/svga/escaped.png',
};
const SVGA_ART_LABELS = {
  '/svga/spout.png': 'oppervlak',
  '/svga/sound-dive.png': 'duik',
  '/svga/whale-hit.png': 'treffer',
  '/svga/whale-tow.png': 'Tow',
  '/svga/whale-exhausted.png': 'uitgeput',
  '/svga/line-cut.png': 'lijn gekapt',
  '/svga/line-snapped.png': 'lijn geknapt',
  '/svga/capsized.png': 'sloep omgeslagen',
  '/svga/escaped.png': 'ontsnapt',
};

let gltfRoot;
let whaleRoot;
let whaleBody;
let spoutSprite;
let spoutRing;
let towLine;
let stowedHarpoon;
let flightHarpoon;
let impactCue;
let oarPivots = [];
let rowers = [];
let crewById = {};
let crewRigBones = {};
let queequegThrowArm;
let throwElapsed = 0;
let queuedThrowState = null;
let placeChangeDone = false;
let starbuckSteering;
let initialTransforms = {};
let towLineBaseScale;
let towLineBaseRadius = 1;
let phase = 'approach';
let phaseElapsed = 0;
let behaviorTurned = false;
let surfaceWarningSent = false;
let diveWarningSent = false;
let exhaustionWarningSent = false;
let paused = true;
let helpOpen = false;
let braceHeld = false;
let holdOn = false;
let rowAxis = 0;
let turnAxis = 0;
let lineAxis = 0;
let boatSpeed = 0;
let paidOut = 0;
let tension = 0;
let selectedCrew = 1;
let eventTotal = 0;
let animationClock = 0;
let rowAnimationClock = 0;
let demoRowClock = 0;
let throwState = null;
let throwPoseRemaining = 0;
let swapState = null;
let resultCode = '';
let impactRemaining = 0;
let whaleStartPosition = new THREE.Vector3();
let worldAim = new THREE.Raycaster();
let steeringBase = new THREE.Quaternion();
let dragLook = null;
let initialBoatPosition = new THREE.Vector3();
let initialBoatRotation = new THREE.Euler();
let routeCheckpoint = 'deck';
let svgaMode = false;
let svgaCurrentAsset = '';
let svgaRequestedAsset = '';
let svgaLoadToken = 0;
let svgaCue = null;

const clock = new THREE.Clock();

function find(name) { return scene.getObjectByName(name) ?? null; }
function logEvent(text) {
  eventTotal += 1;
  ui.eventCount.textContent = String(eventTotal);
  const row = document.createElement('div');
  row.textContent = `${String(eventTotal).padStart(2, '0')} · ${text}`;
  ui.log.prepend(row);
  while (ui.log.children.length > 6) ui.log.lastElementChild.remove();
}
function getSvgaArtForState() {
  if (svgaCue) {
    if (performance.now() < svgaCue.until) return svgaCue.asset;
    svgaCue = null;
  }
  if (phase === 'result') return SVGA_OUTCOME_ART[resultCode] ?? SVGA_PHASE_ART.approach;
  return SVGA_PHASE_ART[phase] ?? SVGA_PHASE_ART.approach;
}
function syncSvgaArt() {
  if (!svgaMode) return;
  const asset = getSvgaArtForState();
  if (asset === svgaCurrentAsset) {
    svgaStage.hidden = false;
    return;
  }
  if (asset === svgaRequestedAsset) return;
  const token = ++svgaLoadToken;
  svgaRequestedAsset = asset;
  const image = new Image();
  image.onload = () => {
    if (!svgaMode || token !== svgaLoadToken) return;
    svgaStage.src = image.src;
    svgaStage.alt = `Statisch geschilderd SVGA-fasebeeld: ${SVGA_ART_LABELS[asset] ?? 'jachtfase'}`;
    svgaStage.hidden = false;
    svgaCurrentAsset = asset;
    svgaRequestedAsset = '';
  };
  image.onerror = () => {
    if (token === svgaLoadToken) {
      svgaRequestedAsset = '';
      if (svgaMode) ui.status.textContent = `SVGA-beeld ontbreekt: ${asset}`;
    }
  };
  image.src = asset;
}
function showSvgaCue(asset, durationMs = 700) {
  svgaCue = { asset, until: performance.now() + durationMs };
  syncSvgaArt();
}
function showCall(name, detail = '') {
  ui.call.textContent = name;
  ui.description.textContent = detail || CALLOUT[name] || 'Bemanning voert de actie uit.';
  logEvent(name);
}
function setPhase(next, call = null) {
  phase = next;
  phaseElapsed = 0;
  ui.phase.textContent = PHASE_LABELS[next] || next.toUpperCase();
  if (call) showCall(call);
}
function setOverlay(element, visible) { element.hidden = !visible; }
function closeStyleReference() {
  setOverlay(ui.styleReference, false);
  if (phase !== 'result' && ui.startOverlay.hidden) setOverlay(ui.pauseOverlay, true);
}
function syncOverlays() {
  setOverlay(ui.helpOverlay, helpOpen);
  setOverlay(ui.pauseOverlay, paused && !helpOpen && ui.startOverlay.hidden && phase !== 'result');
}
function updateCameraProjection() {
  const width = window.innerWidth;
  const height = window.innerHeight;
  renderer.setSize(width, height, false);
  camera.aspect = width / height;
  const horizontal = THREE.MathUtils.degToRad(95);
  camera.fov = THREE.MathUtils.radToDeg(2 * Math.atan(Math.tan(horizontal / 2) / camera.aspect));
  camera.updateProjectionMatrix();
}
window.addEventListener('resize', updateCameraProjection);
updateCameraProjection();

function updateTowLine() {
  if (!towLine || !towLine.visible || !whaleRoot) return;
  const start = boatRoot.localToWorld(new THREE.Vector3(0, 0.72, -4.25));
  const finish = whaleRoot.getWorldPosition(new THREE.Vector3());
  const delta = finish.clone().sub(start);
  const length = delta.length();
  if (length < 0.02) return;
  towLine.position.copy(start).add(finish).multiplyScalar(0.5);
  towLine.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), delta.normalize());
  towLine.scale.set(towLineBaseScale.x, length / towLineBaseRadius, towLineBaseScale.z);
  const strain = THREE.MathUtils.clamp(tension, 0, 1);
  if (towLine.material?.color) towLine.material.color.set(strain > 0.72 ? '#b87952' : '#bca77f');
}
function setSpout(on) {
  if (spoutSprite) spoutSprite.visible = on;
  if (spoutRing) spoutRing.visible = on;
}
function updateWorldCue() {
  if (phase === 'approach') setSpout(true);
  else setSpout(false);
  if (towLine) towLine.visible = phase === 'tow' || phase === 'exhausted';
  if (whaleBody) whaleBody.visible = phase !== 'sounding';
}
function beginHunt() {
  setOverlay(ui.startOverlay, false);
  setOverlay(ui.resultOverlay, false);
  setOverlay(ui.helpOverlay, false);
  setOverlay(ui.pauseOverlay, false);
  paused = false;
  helpOpen = false;
  routeCheckpoint = 'hunt';
  resetWorld();
  phase = 'approach';
  phaseElapsed = 0;
  behaviorTurned = false;
  surfaceWarningSent = false;
  diveWarningSent = false;
  exhaustionWarningSent = false;
  setPhase('approach', 'Spout');
  updateWorldCue();
  ui.status.textContent = 'Speeltest actief · sleep om te kijken; gebruik de knoppen of WASD';
}
function resetWorld() {
  boatRoot.position.copy(initialBoatPosition);
  boatRoot.rotation.copy(initialBoatRotation);
  boatRoot.scale.setScalar(1);
  cameraYaw.rotation.set(0, 0, 0);
  cameraPitch.rotation.set(0, 0, 0);
  boatSpeed = 0;
  paidOut = 0;
  tension = 0;
  rowAxis = turnAxis = lineAxis = 0;
  keys.clear();
  screenButtonPointers.clear();
  document.querySelectorAll('.touch-controls .is-active').forEach((button) => button.classList.remove('is-active'));
  braceHeld = holdOn = false;
  throwPoseRemaining = 0;
  rowAnimationClock = 0;
  throwElapsed = 0;
  queuedThrowState = null;
  throwState = null;
  placeChangeDone = false;
  rowers = ['queequeg', 'unnamed_1', 'unnamed_2', 'unnamed_3'].map((id) => crewById[id]).filter(Boolean);
  swapState = null;
  impactRemaining = 0;
  resultCode = '';
  if (flightHarpoon) flightHarpoon.visible = false;
  if (stowedHarpoon) stowedHarpoon.visible = true;
  if (impactCue) impactCue.visible = false;
  if (towLine) towLine.visible = false;
  for (const [id, actor] of Object.entries(crewById)) {
    const saved = initialTransforms[id];
    if (!saved) continue;
    actor.position.copy(saved.position);
    actor.rotation.copy(saved.rotation);
    actor.visible = true;
  }
  for (const rig of Object.values(crewRigBones)) {
    for (const bone of Object.values(rig)) {
      if (bone) bone.node.quaternion.copy(bone.base);
    }
  }
  if (starbuckSteering && steeringBase) starbuckSteering.quaternion.copy(steeringBase);
  if (starbuckSteering) starbuckSteering.visible = true;
  if (whaleRoot) {
    whaleRoot.position.copy(whaleStartPosition);
    whaleRoot.rotation.set(0, 0, 0);
    whaleRoot.scale.setScalar(1);
    whaleRoot.visible = true;
  }
  oarPivots.forEach((pivot) => { pivot.rotation.set(0, 0, 0); });
  if (queequegThrowArm) queequegThrowArm.rotation.set(0, 0, 0);
  updateWorldCue();
}
function setOutcome(code, detail) {
  phase = 'result';
  resultCode = code;
  ui.phase.textContent = 'UITKOMST';
  ui.call.textContent = code;
  ui.description.textContent = detail;
  ui.line.textContent = '—';
  if (towLine) towLine.visible = false;
  if (flightHarpoon) flightHarpoon.visible = false;
  if (stowedHarpoon) stowedHarpoon.visible = true;
  if (whaleRoot) whaleRoot.visible = code !== 'ESCAPED';
  const title = document.querySelector('#result-title');
  const copy = document.querySelector('#result-copy');
  title.textContent = code === 'CATCH' ? 'Vangst' : code === 'ESCAPED' ? 'Walvis ontsnapt' : `Jacht geëindigd · ${code}`;
  copy.textContent = `${detail} In deze browserproef is Terug naar dekcheckpoint een test-handoff; het vervangt de canonieke adventure-route niet.`;
  setOverlay(ui.resultOverlay, true);
  paused = true;
  document.exitPointerLock?.();
  logEvent(`UITKOMST · ${code}`);
}
function returnToCheckpoint() {
  setOverlay(ui.resultOverlay, false);
  resetWorld();
  phase = 'approach';
  ui.phase.textContent = 'DEKCHECKPOINT';
  ui.call.textContent = 'Sloep gereed';
  ui.description.textContent = 'De tijdelijke workspace-handoff is terug op het Pequod-dek. Start opnieuw om de retry te testen.';
  setOverlay(ui.startOverlay, true);
  paused = true;
  routeCheckpoint = 'deck';
  ui.status.textContent = 'Terug op test-checkpoint';
  logEvent('terug naar dek-checkpoint (testproxy)');
}
function retryHunt() { beginHunt(); }
function requestFocus() {
  if (document.pointerLockElement === canvas || !canvas.requestPointerLock) return;
  try {
    const lockRequest = canvas.requestPointerLock();
    lockRequest?.catch?.(() => { ui.status.textContent = 'Muisfocus geblokkeerd · sleep in beeld werkt zonder muisvangst'; });
  } catch (_error) {
    ui.status.textContent = 'Muisfocus niet beschikbaar · sleep in beeld om te kijken';
  }
}
function aimFromView() {
  scene.updateMatrixWorld(true);
  camera.updateMatrixWorld(true);
  worldAim.setFromCamera(new THREE.Vector2(0, 0), camera);
  const hits = whaleBody ? worldAim.intersectObject(whaleBody, true) : [];
  return hits.length ? hits[0].point : null;
}
function queequegThrowOrigin() {
  const q = crewById.queequeg;
  if (!q) return camera.getWorldPosition(new THREE.Vector3());
  return q.localToWorld(new THREE.Vector3(0, 0.92, -0.48));
}
function attemptThrow() {
  if (phase !== 'window' || !braceHeld || paused || helpOpen) return;
  const impact = aimFromView();
  const hit = impact !== null;
  const start = queequegThrowOrigin();
  const direction = new THREE.Vector3();
  camera.getWorldDirection(direction);
  const end = impact ?? start.clone().addScaledVector(direction, 12);
  queuedThrowState = { start: start.clone(), end: end.clone(), time: 0, duration: 0.3 };
  throwElapsed = 0;
  throwPoseRemaining = 0.42;
  if (flightHarpoon) flightHarpoon.visible = false;
  logEvent(hit ? 'Queequeg werpt · TREFFER' : 'Queequeg werpt · MIS');
  if (impactCue) {
    impactCue.position.copy(end);
    impactCue.visible = !hit;
    impactRemaining = hit ? 0 : 0.65;
  }
  if (!hit) {
    setPhase('sounding', 'Mis · walvis duikt');
    updateWorldCue();
    return;
  }
  showSvgaCue('/svga/whale-hit.png', 700);
  if (whaleRoot) {
    whaleRoot.rotation.z = -0.06;
    setTimeout(() => { if (whaleRoot && phase === 'tow') whaleRoot.rotation.z = 0.015; }, 280);
  }
  paidOut = boatRoot.position.distanceTo(whaleRoot.position) + 3;
  tension = 0.12;
  setPhase('tow', 'Tow');
  updateWorldCue();
  logEvent('lijn loopt · beheer de spanning');
}
function cutLine() {
  if (phase !== 'tow') return;
  setOutcome('CUT', 'Je kapt de lijn; de walvis gaat vrij.');
}
function updatePhase(dt) {
  if (phase === 'approach') {
    if (!behaviorTurned && phaseElapsed >= 6) {
      behaviorTurned = true;
      if (whaleRoot) whaleRoot.rotation.y = 0.15;
      showCall('Turn');
      logEvent('gedrag · Turn (geen extra roep)');
      phaseElapsed = 0;
    } else if (behaviorTurned && phaseElapsed >= 2) {
      setPhase('sounding', 'Sound');
      updateWorldCue();
    }
  } else if (phase === 'sounding') {
    if (!surfaceWarningSent && phaseElapsed >= 3.75) {
      surfaceWarningSent = true;
      showCall('Surface warning');
      if (spoutRing) spoutRing.visible = true;
    }
    if (phaseElapsed >= 5) {
      phase = 'window';
      phaseElapsed = 0;
      diveWarningSent = false;
      surfaceWarningSent = false;
      ui.phase.textContent = PHASE_LABELS.window;
      ui.call.textContent = 'Walvis boven · richt';
      ui.description.textContent = 'De walvis is weer zichtbaar. Houd RMB vast en klik LMB om Queequeg te laten werpen.';
      updateWorldCue();
      logEvent('harpoenkans geopend');
    }
  } else if (phase === 'window') {
    if (!diveWarningSent && phaseElapsed >= 5.75) {
      diveWarningSent = true;
      showCall('Dive warning');
    }
    if (phaseElapsed >= 7) {
      setPhase('sounding', 'Sound');
      updateWorldCue();
    }
  } else if (phase === 'tow') {
    updateTowGameplay(dt);
    if (tension >= 1) setOutcome('SNAPPED', 'De lijn knapt onder te hoge spanning.');
    else if (paidOut >= 40) setOutcome('TOWED', 'De walvis voert de sloep buiten het bruikbare lijnbereik.');
    else if (boatRoot.rotation.z > 0.72 || boatRoot.rotation.z < -0.72) setOutcome('CAPSIZED', 'De sloep slaat om onder lijnspanning en scherpe koerswijziging.');
    else if (whaleRoot && whaleRoot.position.distanceTo(boatRoot.position) >= 42) setOutcome('ESCAPED', 'De walvis raakt buiten bereik en ontsnapt.');
    else if (phaseElapsed >= 24) {
      setPhase('exhausted', 'Exhausted');
      exhaustionWarningSent = false;
      updateWorldCue();
    }
  } else if (phase === 'exhausted') {
    if (!exhaustionWarningSent && phaseElapsed >= 0) {
      exhaustionWarningSent = true;
      showCall('Exhausted');
    }
    if (phaseElapsed >= 2) setOutcome('CATCH', 'De walvis is uitgeput; de vangst is bevestigd.');
  }
}
function updateUncaughtWhaleDrift(dt) {
  if (!whaleRoot || !behaviorTurned || !['approach', 'sounding', 'window'].includes(phase)) return;
  const away = whaleRoot.position.clone().sub(boatRoot.position).setY(0).normalize();
  whaleRoot.position.addScaledVector(away, 0.45 * dt);
  if (whaleRoot.position.distanceTo(boatRoot.position) >= 42) {
    setOutcome('ESCAPED', 'De walvis raakt buiten bereik en ontsnapt.');
  }
}
function updateTowGameplay(dt) {
  paidOut = Math.max(0, paidOut);
  if (lineAxis < 0) {
    paidOut += Math.abs(lineAxis) * dt;
    tension = Math.max(0, tension - 0.34 * dt);
  } else if (lineAxis > 0) {
    paidOut = Math.max(0, paidOut - lineAxis * dt);
    tension += 0.24 * dt;
  } else {
    tension += 0.14 * dt;
  }
  if (holdOn) tension = Math.max(0, tension - 0.28 * dt);
  if (turnAxis !== 0 && tension > 0.82 && !holdOn) boatRoot.rotation.z += turnAxis * 0.9 * dt;
  else boatRoot.rotation.z = THREE.MathUtils.damp(boatRoot.rotation.z, 0, 2.2, dt);
  if (whaleRoot) {
    const away = whaleRoot.position.clone().sub(boatRoot.position).setY(0).normalize();
    whaleRoot.position.addScaledVector(away, 0.45 * dt);
  }
  const boatStart = boatRoot.localToWorld(new THREE.Vector3(0, 0.72, -4.25));
  if (whaleRoot) paidOut = Math.max(paidOut, boatStart.distanceTo(whaleRoot.position));
  updateTowLine();
}
function setRigBoneOffset(bone, axis, angle) {
  if (!bone) return;
  const offset = new THREE.Quaternion().setFromAxisAngle(axis, angle);
  bone.node.quaternion.copy(bone.base).multiply(offset);
}
function sampleThrowPose(progress) {
  const t = THREE.MathUtils.clamp(progress, 0, 1);
  const smooth = (a, b, x) => {
    const u = THREE.MathUtils.clamp((x - a) / (b - a), 0, 1);
    return u * u * (3 - 2 * u);
  };
  if (t < 0.25) return THREE.MathUtils.lerp(0, -0.82, smooth(0, 0.25, t));
  if (t < 0.42) return THREE.MathUtils.lerp(-0.82, 0.72, smooth(0.25, 0.42, t));
  if (t < 0.70) return THREE.MathUtils.lerp(0.72, 0.38, smooth(0.42, 0.70, t));
  return THREE.MathUtils.lerp(0.38, 0, smooth(0.70, 1, t));
}
function updateDemoRowing(dt) {
  if (!oarPivots.length || !Object.keys(crewRigBones).length) return;
  demoRowClock += dt * 1.05;
  const demoRowIds = ['queequeg', 'unnamed_1', 'unnamed_2', 'unnamed_3'];
  for (const rig of Object.values(crewRigBones)) {
    for (const bone of Object.values(rig)) {
      if (bone) bone.node.quaternion.copy(bone.base);
    }
  }
  oarPivots.forEach((pivot, index) => {
    pivot.rotation.y = Math.sin(demoRowClock * Math.PI * 2 + index * 0.18) * 0.28;
  });
  demoRowIds.forEach((id, index) => {
    const rig = crewRigBones[id];
    const figure = crewById[id];
    if (!rig || !figure) return;
    const cycle = Math.sin(demoRowClock * Math.PI * 2 + index * 0.16);
    const base = initialTransforms[id];
    figure.rotation.x = base.rotation.x + cycle * 0.10;
    figure.position.y = base.position.y + Math.abs(cycle) * 0.035;
    const breath = Math.sin(animationClock * 0.8 + index * 0.3) * 0.02;
    setRigBoneOffset(rig.spine, new THREE.Vector3(1, 0, 0), cycle * 0.055 + breath);
    setRigBoneOffset(rig.head, new THREE.Vector3(0, 1, 0), Math.sin(animationClock * 0.8 + index * 0.3) * 0.06);
    const arm = cycle * 0.32;
    setRigBoneOffset(rig.upperPort, new THREE.Vector3(1, 0, 0), arm);
    setRigBoneOffset(rig.upperStarboard, new THREE.Vector3(1, 0, 0), -arm);
    setRigBoneOffset(rig.forePort, new THREE.Vector3(0, 0, 1), Math.abs(arm) * 0.08);
    setRigBoneOffset(rig.foreStarboard, new THREE.Vector3(0, 0, 1), -Math.abs(arm) * 0.08);
    const leg = Math.cos(demoRowClock * Math.PI * 2 + index * 0.16) * 0.16;
    setRigBoneOffset(rig.thighPort, new THREE.Vector3(1, 0, 0), leg);
    setRigBoneOffset(rig.thighStarboard, new THREE.Vector3(1, 0, 0), leg);
    setRigBoneOffset(rig.shinPort, new THREE.Vector3(1, 0, 0), -leg * 0.55);
    setRigBoneOffset(rig.shinStarboard, new THREE.Vector3(1, 0, 0), -leg * 0.55);
  });
  const starbuck = crewRigBones.starbuck;
  if (starbuck) {
    const steering = Math.sin(demoRowClock * Math.PI * 0.7) * 0.14;
    setRigBoneOffset(starbuck.upperPort, new THREE.Vector3(1, 0, 0), steering);
    setRigBoneOffset(starbuck.upperStarboard, new THREE.Vector3(1, 0, 0), -steering);
  }
  if (starbuckSteering) starbuckSteering.rotation.y = Math.sin(demoRowClock * Math.PI * 0.7) * 0.16;
}
function updateMotion(dt) {
  if (phase === 'approach') {
    rowAxis = (keys.has('KeyW') ? 1 : 0) - (keys.has('KeyS') ? 1 : 0);
    const acceleration = 1.5;
    boatSpeed = THREE.MathUtils.clamp(boatSpeed + rowAxis * acceleration * dt, -0.8, 2.5);
    if (rowAxis === 0) boatSpeed = THREE.MathUtils.moveTowards ? THREE.MathUtils.moveTowards(boatSpeed, 0, dt) : boatSpeed * Math.max(0, 1 - dt * 0.35);
    if (rowAxis !== 0) rowAnimationClock += dt * rowAxis * 1.05;
    const forward = new THREE.Vector3(0, 0, -1).applyQuaternion(boatRoot.quaternion);
    boatRoot.position.addScaledVector(forward, boatSpeed * dt);
  } else if (phase === 'tow') {
    lineAxis = (keys.has('KeyW') ? 1 : 0) - (keys.has('KeyS') ? 1 : 0);
    holdOn = keys.has('KeyE');
  } else {
    rowAxis = 0;
    lineAxis = 0;
    holdOn = false;
  }
  turnAxis = (keys.has('KeyD') ? 1 : 0) - (keys.has('KeyA') ? 1 : 0);
  if (turnAxis !== 0 && phase !== 'result') boatRoot.rotation.y += turnAxis * THREE.MathUtils.degToRad(65) * dt;
  const rowingNow = phase === 'approach' && rowAxis !== 0;
  const activeRowerIds = placeChangeDone
    ? ['starbuck', 'unnamed_1', 'unnamed_2', 'unnamed_3']
    : ['queequeg', 'unnamed_1', 'unnamed_2', 'unnamed_3'];
  for (const rig of Object.values(crewRigBones)) {
    for (const bone of Object.values(rig)) {
      if (bone) bone.node.quaternion.copy(bone.base);
    }
  }
  Object.entries(crewById).forEach(([id, figure]) => {
    const base = initialTransforms[id];
    if (base) {
      figure.rotation.x = base.rotation.x;
      figure.position.y = base.position.y;
    }
  });
  Object.values(crewRigBones).forEach((rig, index) => {
    setRigBoneOffset(rig.head, new THREE.Vector3(0, 1, 0), Math.sin(animationClock * 0.8 + index * 0.3) * 0.06);
    setRigBoneOffset(rig.spine, new THREE.Vector3(1, 0, 0), Math.sin(animationClock * 0.8 + index * 0.3) * 0.02);
  });
  oarPivots.forEach((pivot, index) => {
    const phaseOffset = index * 0.18;
    const stroke = rowingNow ? Math.sin(rowAnimationClock * Math.PI * 2 + phaseOffset) * 0.18 : 0;
    pivot.rotation.y = THREE.MathUtils.damp(pivot.rotation.y, stroke, 5, dt);
  });
  activeRowerIds.forEach((id, index) => {
    const rig = crewRigBones[id];
    if (!rig) return;
    const cycle = Math.sin(rowAnimationClock * Math.PI * 2 + index * 0.16);
    const idleBreath = Math.sin(animationClock * 0.8 + index * 0.3) * 0.02;
    const figure = crewById[id];
    const base = initialTransforms[id];
    const lean = (rowingNow ? cycle * 0.055 : 0) + idleBreath;
    if (figure && base) {
      figure.rotation.x = base.rotation.x + (rowingNow ? cycle * 0.10 : 0);
      figure.position.y = base.position.y + (rowingNow ? Math.abs(cycle) * 0.035 : 0);
    }
    setRigBoneOffset(rig.spine, new THREE.Vector3(1, 0, 0), lean);
    const arm = rowingNow ? cycle * 0.32 : 0;
    setRigBoneOffset(rig.upperPort, new THREE.Vector3(1, 0, 0), arm);
    setRigBoneOffset(rig.upperStarboard, new THREE.Vector3(1, 0, 0), -arm);
    setRigBoneOffset(rig.forePort, new THREE.Vector3(0, 0, 1), Math.abs(arm) * 0.08);
    setRigBoneOffset(rig.foreStarboard, new THREE.Vector3(0, 0, 1), -Math.abs(arm) * 0.08);
    const leg = rowingNow ? Math.cos(rowAnimationClock * Math.PI * 2 + index * 0.16) * 0.16 : 0;
    setRigBoneOffset(rig.thighPort, new THREE.Vector3(1, 0, 0), leg);
    setRigBoneOffset(rig.thighStarboard, new THREE.Vector3(1, 0, 0), leg);
    setRigBoneOffset(rig.shinPort, new THREE.Vector3(1, 0, 0), -leg * 0.55);
    setRigBoneOffset(rig.shinStarboard, new THREE.Vector3(1, 0, 0), -leg * 0.55);
  });
  const steeringActor = placeChangeDone ? 'queequeg' : 'starbuck';
  const steeringRig = crewRigBones[steeringActor];
  if (steeringRig && phase === 'approach') {
    setRigBoneOffset(steeringRig.upperPort, new THREE.Vector3(1, 0, 0), turnAxis * 0.12);
    setRigBoneOffset(steeringRig.upperStarboard, new THREE.Vector3(1, 0, 0), -turnAxis * 0.12);
  }
  if (starbuckSteering) {
    const steerAngle = phase === 'approach' ? turnAxis * 0.34 : 0;
    starbuckSteering.rotation.y = THREE.MathUtils.damp(starbuckSteering.rotation.y, steerAngle, 4, dt);
  }
  if (throwPoseRemaining > 0) {
    throwElapsed = Math.min(0.42, throwElapsed + dt);
    const fraction = throwElapsed / 0.42;
    const throwPose = sampleThrowPose(fraction);
    const throwRig = crewRigBones.queequeg;
    if (throwRig) {
      setRigBoneOffset(throwRig.upperStarboard, new THREE.Vector3(1, 0, 0), throwPose);
      setRigBoneOffset(throwRig.foreStarboard, new THREE.Vector3(0, 0, 1), Math.abs(throwPose) * 0.18);
    }
    if (queuedThrowState && throwElapsed >= 0.105) {
      throwState = queuedThrowState;
      queuedThrowState = null;
      if (flightHarpoon) flightHarpoon.visible = true;
      if (stowedHarpoon) stowedHarpoon.visible = false;
    }
    throwPoseRemaining = Math.max(0, 0.42 - throwElapsed);
  }
  if (throwState && flightHarpoon) {
    throwState.time += dt;
    const t = Math.min(1, throwState.time / throwState.duration);
    flightHarpoon.position.copy(throwState.start).lerp(throwState.end, t);
    const direction = throwState.end.clone().sub(throwState.start).normalize();
    flightHarpoon.quaternion.setFromUnitVectors(new THREE.Vector3(0, 0, -1), direction);
    if (t >= 1) {
      flightHarpoon.visible = false;
      if (stowedHarpoon && !['tow', 'result'].includes(phase)) stowedHarpoon.visible = true;
      throwState = null;
    }
  }
  if (swapState) {
    swapState.elapsed = Math.min(swapState.duration, swapState.elapsed + dt);
    const t = swapState.elapsed / swapState.duration;
    const eased = t * t * (3 - 2 * t);
    crewById.starbuck.position.copy(swapState.starbuckFrom).lerp(swapState.starbuckTo, eased);
    crewById.queequeg.position.copy(swapState.queequegFrom).lerp(swapState.queequegTo, eased);
    if (swapState.elapsed >= swapState.duration) swapState = null;
  }
}
function startStationSwap() {
  const starbuck = crewById.starbuck;
  const queequeg = crewById.queequeg;
  if (!starbuck || !queequeg) return;
  swapState = {
    elapsed: 0, duration: 0.85,
    starbuckFrom: starbuck.position.clone(), starbuckTo: initialTransforms.queequeg.position.clone(),
    queequegFrom: queequeg.position.clone(), queequegTo: initialTransforms.starbuck.position.clone(),
  };
  starbuck.userData.station = 'bow';
  queequeg.userData.station = 'aft_steering';
  placeChangeDone = true;
  rowers = ['starbuck', 'unnamed_1', 'unnamed_2', 'unnamed_3'].map((id) => crewById[id]).filter(Boolean);
  if (starbuckSteering) starbuckSteering.visible = true;
  logEvent('Starbuck neemt de boegriem; Queequeg neemt de stuurriem');
}
function animate() {
  requestAnimationFrame(animate);
  const dt = Math.min(clock.getDelta(), 0.04);
  animationClock += dt;
  if (!paused && !helpOpen && ui.startOverlay.hidden && phase !== 'result') {
    phaseElapsed += dt;
    updateMotion(dt);
    updateUncaughtWhaleDrift(dt);
    if (phase !== 'result') updatePhase(dt);
  } else if (!ui.startOverlay.hidden) {
    updateDemoRowing(dt);
  }
  if (impactRemaining > 0 && impactCue) {
    impactRemaining -= dt;
    const scale = 0.35 + (0.65 - Math.max(0, impactRemaining)) * 1.2;
    impactCue.scale.setScalar(Math.max(0.2, scale));
    if (impactRemaining <= 0) impactCue.visible = false;
  }
  if (whaleRoot && phase === 'tow') {
    whaleRoot.rotation.z = THREE.MathUtils.damp(whaleRoot.rotation.z, Math.sin(animationClock * 1.05) * 0.035, 2.8, dt);
  }
  updateTowLine();
  ui.phaseTime.textContent = `${phaseElapsed.toFixed(1)} s`;
  ui.line.textContent = phase === 'tow' || phase === 'exhausted' ? `${paidOut.toFixed(1)} m · ${(tension * 100).toFixed(0)}%` : '—';
  syncSvgaArt();
  renderer.render(scene, camera);
}

const keys = new Set();
const screenButtonPointers = new Map();
window.addEventListener('keydown', (event) => {
  if (!ui.styleReference.hidden) {
    if (event.code === 'Escape') closeStyleReference();
    return;
  }
  if (['Space', 'ArrowUp', 'ArrowDown'].includes(event.code)) event.preventDefault();
  if (event.repeat) return;
  if (event.code === 'Escape') {
    if (phase === 'result') return;
    if (helpOpen) { helpOpen = false; syncOverlays(); return; }
    paused = !paused;
    setOverlay(ui.pauseOverlay, paused && phase !== 'result' && ui.startOverlay.hidden);
    document.exitPointerLock?.();
    return;
  }
  if (event.code === 'KeyH') { helpOpen = !helpOpen; syncOverlays(); return; }
  if (event.code === 'Enter' && phase === 'result') { retryHunt(); return; }
  if (event.code === 'KeyQ') { cutLine(); return; }
  if (event.code === 'Digit1') selectedCrew = 1;
  if (event.code === 'Digit2') selectedCrew = 2;
  if (!ui.startOverlay.hidden && ['KeyW', 'KeyS', 'KeyA', 'KeyD'].includes(event.code)) beginHunt();
  keys.add(event.code);
});
window.addEventListener('keyup', (event) => keys.delete(event.code));
canvas.tabIndex = 0;
canvas.addEventListener('contextmenu', (event) => event.preventDefault());
function applyLookDelta(dx, dy) {
  cameraYaw.rotation.y = THREE.MathUtils.clamp(cameraYaw.rotation.y - dx * 0.0025, -THREE.MathUtils.degToRad(75), THREE.MathUtils.degToRad(75));
  cameraPitch.rotation.x = THREE.MathUtils.clamp(cameraPitch.rotation.x - dy * 0.0025, -THREE.MathUtils.degToRad(30), THREE.MathUtils.degToRad(30));
}
canvas.addEventListener('pointerdown', (event) => {
  if (paused || helpOpen || phase === 'result') return;
  canvas.focus({ preventScroll: true });
  if (event.button === 2) braceHeld = true;
  if (event.button === 0) {
    dragLook = { pointerId: event.pointerId, x: event.clientX, y: event.clientY, moved: false };
  }
});
window.addEventListener('pointermove', (event) => {
  if (paused || helpOpen) return;
  if (document.pointerLockElement === canvas) {
    applyLookDelta(event.movementX, event.movementY);
  } else if (dragLook && dragLook.pointerId === event.pointerId) {
    const dx = event.clientX - dragLook.x;
    const dy = event.clientY - dragLook.y;
    if (Math.abs(dx) + Math.abs(dy) > 2) dragLook.moved = true;
    applyLookDelta(dx, dy);
    dragLook.x = event.clientX;
    dragLook.y = event.clientY;
  }
});
window.addEventListener('pointerup', (event) => {
  if (event.button === 2) braceHeld = false;
  if (event.button === 0 && dragLook && dragLook.pointerId === event.pointerId) {
    if (!dragLook.moved && phase === 'window') attemptThrow();
    dragLook = null;
  }
});
canvas.addEventListener('pointercancel', () => { dragLook = null; braceHeld = false; });
window.addEventListener('mouseup', (event) => { if (event.button === 2) braceHeld = false; });

const startButton = document.querySelector('#start-button');
startButton.disabled = true;
startButton.textContent = 'Scene laden…';
startButton.addEventListener('click', beginHunt);
document.querySelector('#focus-button').addEventListener('click', () => {
  if (!ui.startOverlay.hidden) beginHunt();
  requestFocus();
});
for (const button of document.querySelectorAll('[data-hold-key]')) {
  const code = button.dataset.holdKey;
  const release = () => { keys.delete(code); button.classList.remove('is-active'); };
  button.addEventListener('pointerdown', (event) => {
    event.preventDefault();
    if (!ui.startOverlay.hidden) beginHunt();
    keys.add(code);
    button.classList.add('is-active');
    screenButtonPointers.set(event.pointerId, release);
  });
  for (const type of ['pointerup', 'pointercancel', 'lostpointercapture']) button.addEventListener(type, release);
}
const braceButton = document.querySelector('#brace-button');
const releaseBraceButton = () => {
  keys.delete('KeyE');
  braceHeld = false;
  braceButton.classList.remove('is-active');
};
braceButton.addEventListener('pointerdown', (event) => {
  event.preventDefault();
  if (!ui.startOverlay.hidden) beginHunt();
  keys.add('KeyE');
  braceHeld = true;
  braceButton.classList.add('is-active');
  screenButtonPointers.set(event.pointerId, releaseBraceButton);
});
for (const type of ['pointerup', 'pointercancel', 'lostpointercapture']) braceButton.addEventListener(type, releaseBraceButton);
window.addEventListener('pointerup', (event) => {
  const release = screenButtonPointers.get(event.pointerId);
  if (release) {
    release();
    screenButtonPointers.delete(event.pointerId);
  }
});
window.addEventListener('pointercancel', (event) => {
  const release = screenButtonPointers.get(event.pointerId);
  if (release) {
    release();
    screenButtonPointers.delete(event.pointerId);
  }
  if (dragLook?.pointerId === event.pointerId) dragLook = null;
  braceHeld = false;
});
document.querySelector('#throw-button').addEventListener('click', () => {
  if (!ui.startOverlay.hidden) beginHunt();
  attemptThrow();
});
window.addEventListener('blur', () => {
  keys.clear();
  screenButtonPointers.clear();
  braceHeld = false;
  dragLook = null;
  document.querySelectorAll('.touch-controls .is-active').forEach((button) => button.classList.remove('is-active'));
});
document.querySelector('#help-button').addEventListener('click', () => { helpOpen = !helpOpen; syncOverlays(); });
document.querySelector('#close-help').addEventListener('click', () => { helpOpen = false; syncOverlays(); requestFocus(); });
document.querySelector('#pause-button').addEventListener('click', () => { paused = true; setOverlay(ui.pauseOverlay, true); document.exitPointerLock?.(); });
document.querySelector('#resume-button').addEventListener('click', () => { paused = false; setOverlay(ui.pauseOverlay, false); requestFocus(); });
document.querySelector('#style-toggle').addEventListener('click', () => {
  paused = true;
  helpOpen = false;
  setOverlay(ui.helpOverlay, false);
  setOverlay(ui.pauseOverlay, false);
  setOverlay(ui.styleReference, true);
  document.exitPointerLock?.();
});
document.querySelector('#close-style-reference').addEventListener('click', closeStyleReference);
document.querySelector('#retry-button').addEventListener('click', retryHunt);
document.querySelector('#return-button').addEventListener('click', returnToCheckpoint);
document.querySelector('#checkpoint-button').addEventListener('click', returnToCheckpoint);
document.querySelector('#result-retry-button').addEventListener('click', retryHunt);
document.addEventListener('pointerlockchange', () => {
  if (document.pointerLockElement === canvas) ui.status.textContent = 'Muis gevangen · Esc opent pauze';
  else if (!paused && phase !== 'result' && ui.startOverlay.hidden) ui.status.textContent = 'Sleep in beeld of kies muisfocus om te kijken';
});

const loader = new GLTFLoader();
loader.load('/art-preview.glb', (gltf) => {
  gltfRoot = gltf.scene;
  scene.add(gltfRoot);
  gltfRoot.traverse((object) => {
    if (object.isMesh) {
      object.castShadow = true;
      object.receiveShadow = true;
      if (object.material?.map) object.material.map.colorSpace = THREE.SRGBColorSpace;
    }
  });
  for (const hiddenName of ['SpoutTelegraphPlaceholder', 'HarpoonWaterSplashCue', 'TerminalRouteReturnPrompt', 'HarpoonFlightArt', 'TowLinePlaceholder', 'SnappedLineSegment_0', 'SnappedLineSegment_1', 'CutLineEnd_0', 'CutLineEnd_1', 'PauseWorldPrompt', 'HuntHelpWorldPrompt']) {
    const hidden = find(hiddenName);
    if (hidden) hidden.visible = false;
  }
  gltfRoot.traverse((object) => {
    if (/^(HullSideBlockout_|BowStemBlockout$|SternStemBlockout$)/.test(object.name)) object.visible = false;
  });
  boatRoot.add(find('WhaleboatGraybox'));
  whaleRoot = find('WhaleSilhouettePlaceholder');
  whaleBody = find('BodyBlockout');
  if (whaleRoot) {
    whaleStartPosition = whaleRoot.position.clone();
    whaleRoot.visible = true;
  }
  initialBoatPosition = boatRoot.position.clone();
  initialBoatRotation = boatRoot.rotation.clone();
  spoutRing = find('SpoutWaterDisturbanceRing');
  spoutSprite = find('SpoutSplashArt');
  towLine = find('TowLinePlaceholder');
  stowedHarpoon = find('HarpoonStowedArt');
  flightHarpoon = find('HarpoonFlightArt');
  impactCue = find('HarpoonWaterSplashCue');
  if (towLine) {
    towLineBaseScale = towLine.scale.clone();
    towLineBaseRadius = Math.max(0.1, towLine.scale.y || 1);
    towLine.visible = false;
  }
  if (spoutRing) spoutRing.visible = true;
  if (spoutSprite) spoutSprite.visible = true;
  if (flightHarpoon) flightHarpoon.visible = false;
  if (impactCue) impactCue.visible = false;
  if (stowedHarpoon) stowedHarpoon.visible = true;
  const names = ['starbuck', 'queequeg', 'unnamed_1', 'unnamed_2', 'unnamed_3'];
  for (const id of names) {
    const actor = find(`Crew_${id}`);
    if (!actor) continue;
    crewById[id] = actor;
    initialTransforms[id] = { position: actor.position.clone(), rotation: actor.rotation.clone() };
  }
  const boneSuffix = { starbuck: '', queequeg: '2', unnamed_1: '3', unnamed_2: '4', unnamed_3: '5' };
  for (const id of names) {
    const actor = crewById[id];
    if (!actor) continue;
    const suffix = boneSuffix[id];
    const capture = (name) => {
      const node = actor.getObjectByName(`${name}${suffix}`);
      return node ? { node, base: node.quaternion.clone() } : null;
    };
    crewRigBones[id] = {
      spine: capture('spine'),
      head: capture('head'),
      upperPort: capture('upper_arm_port'),
      upperStarboard: capture('upper_arm_starboard'),
      forePort: capture('forearm_port'),
      foreStarboard: capture('forearm_starboard'),
      thighPort: capture('thigh_port'),
      thighStarboard: capture('thigh_starboard'),
      shinPort: capture('shin_port'),
      shinStarboard: capture('shin_starboard'),
    };
  }
  rowers = ['queequeg', 'unnamed_1', 'unnamed_2', 'unnamed_3'].map((id) => crewById[id]).filter(Boolean);
  queequegThrowArm = crewRigBones.queequeg?.upperStarboard?.node ?? null;
  starbuckSteering = find('StarbuckSteeringOarPivot');
  if (starbuckSteering) steeringBase = starbuckSteering.quaternion.clone();
  oarPivots = ['OarPivot_queequeg', 'OarPivot_unnamed_1', 'OarPivot_unnamed_2', 'OarPivot_unnamed_3'].map(find).filter(Boolean);
  if (flightHarpoon) flightHarpoon.visible = false;
  if (towLine) towLine.visible = false;
  ui.status.textContent = 'Godot-lookdevgeometrie geladen · demo-ankers AANGENOMEN';
  startButton.disabled = false;
  startButton.textContent = 'Sloep te water';
  showCall('Spout');
  logEvent('Godot 4.8 scene geometry loaded (GLB)');
}, undefined, (error) => {
  console.error(error);
  ui.loadError.hidden = false;
  ui.loadError.textContent = 'De Godot-lookdev export kon niet laden. Exporteer res://godot/whaleboat-art-preview.tscn opnieuw.';
  ui.status.textContent = 'Laden mislukt';
});

animate();
