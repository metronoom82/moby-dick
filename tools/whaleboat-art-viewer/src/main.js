import './style.css';
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

const canvas = document.querySelector('#scene');
const viewerBaseUrl = new URL(import.meta.env.BASE_URL, window.location.href);
const status = document.querySelector('#status');
const error = document.querySelector('#error');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: false, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.05;
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;

const scene = new THREE.Scene();
scene.background = new THREE.Color('#a9b5b5');
scene.fog = new THREE.Fog('#a9b5b5', 70, 230);
const camera = new THREE.PerspectiveCamera(63.5, 1, 0.05, 500);
camera.position.set(0, 2.0, 3.15);
const controls = new OrbitControls(camera, renderer.domElement);
controls.target.set(0, 2.0, -24);
controls.enableDamping = true;
controls.dampingFactor = 0.075;
controls.minDistance = 2.5;
controls.maxDistance = 95;
controls.maxPolarAngle = Math.PI * 0.495;
controls.update();

scene.add(new THREE.HemisphereLight('#d5dfdc', '#344148', 2.0));
const keyLight = new THREE.DirectionalLight('#fff0d5', 2.4);
keyLight.position.set(-12, 24, 9);
keyLight.castShadow = true;
keyLight.shadow.mapSize.set(1536, 1536);
keyLight.shadow.camera.left = -38;
keyLight.shadow.camera.right = 38;
keyLight.shadow.camera.top = 35;
keyLight.shadow.camera.bottom = -35;
keyLight.shadow.bias = -0.00018;
scene.add(keyLight);
const coolFill = new THREE.DirectionalLight('#afcbd0', 0.72);
coolFill.position.set(10, 5, -22);
scene.add(coolFill);

let gltfRoot;
let whaleRoot;
let spoutSprite;
let spoutRing;
let towLine;
let harpoonFlight;
let oarPivots = [];
let crewFigures = [];
let tailParts = [];
let wakes = [];
let rowing = false;
let animationClock = 0;
let throwState = null;
let cues = { spout: true, tow: false };
let whalePose = 'idle';
let whalePoseTimer = 0;
let whaleBaseRotation = new THREE.Euler();
let whaleBaseScale = new THREE.Vector3(1, 1, 1);
let whaleBasePosition = new THREE.Vector3();
const poseNotes = {
  idle: 'Rustige, beheerste beweging aan het oppervlak in de geschilderde look-dev-stijl.',
  hit: 'Een korte, zachte lichaamsrol en terugslag; verandert geen gameplaystatus.',
  tow: 'Een krachtiger staartslag en lichte rol suggereren de trekkracht van de lijn.',
  exhausted: 'Minder staartbeweging en een vermoeide rol aan het wateroppervlak.',
  cut: 'De walvis draait weg wanneer de lijn wordt doorgesneden.',
  snapped: 'Een korte wegdraaiing nu de lijn is geknapt.',
  capsized: 'Een beheerste rol toont de artpose voor kapseizen.',
  escaped: 'Een korte duik en voorwaartse beweging, daarna een rustige ontsnappingspose.',
};

function find(name) {
  return gltfRoot?.getObjectByName(name) ?? null;
}

function setStatus(text, ready = false) {
  status.classList.toggle('ready', ready);
  status.innerHTML = `<span class="spinner"></span>${text}`;
}

function setCueButton(key, enabled) {
  const button = document.querySelector(`[data-cue="${key}"]`);
  if (button) button.classList.toggle('active', enabled);
}

function updateResize() {
  const width = window.innerWidth;
  const height = window.innerHeight;
  renderer.setSize(width, height, false);
  camera.aspect = width / height;
  // Keep the approved 95-degree horizontal field of view at the helm preset.
  const horizontalFov = 95 * Math.PI / 180;
  camera.fov = 2 * Math.atan(Math.tan(horizontalFov / 2) / camera.aspect) * 180 / Math.PI;
  camera.updateProjectionMatrix();
}
window.addEventListener('resize', updateResize);
updateResize();

function setView(name) {
  document.querySelectorAll('.view-button').forEach((button) => button.classList.toggle('active', button.dataset.view === name));
  controls.enabled = true;
  if (name === 'helm') {
    camera.position.set(0, 2.0, 3.15);
    controls.target.set(0, 2.0, -24);
    camera.fov = 2 * Math.atan(Math.tan(95 * Math.PI / 360) / camera.aspect) * 180 / Math.PI;
    camera.updateProjectionMatrix();
  } else if (name === 'side') {
    camera.position.set(19, 8, -15);
    controls.target.set(0, 0.4, -11);
    camera.fov = 43;
    camera.updateProjectionMatrix();
  } else {
    camera.position.set(0.2, 25, -10.5);
    controls.target.set(0, 0, -10.5);
    camera.fov = 48;
    camera.updateProjectionMatrix();
  }
  controls.update();
}

document.querySelectorAll('.view-button').forEach((button) => button.addEventListener('click', () => setView(button.dataset.view)));

document.querySelectorAll('.pose-button').forEach((button) => button.addEventListener('click', () => {
  whalePose = button.dataset.pose;
  whalePoseTimer = whalePose === 'hit' ? 0.7 : 0;
  document.querySelectorAll('.pose-button').forEach((item) => item.classList.toggle('active', item === button));
  const note = document.querySelector('#pose-note');
  if (note) note.textContent = poseNotes[whalePose];
  if (towLine) towLine.visible = ['tow', 'exhausted'].includes(whalePose) && cues.tow;
  if (whaleRoot) whaleRoot.visible = true;
}));

document.querySelector('[data-cue="spout"]').addEventListener('click', (event) => {
  cues.spout = !cues.spout;
  if (spoutSprite) spoutSprite.visible = cues.spout;
  if (spoutRing) spoutRing.visible = cues.spout;
  event.currentTarget.classList.toggle('active', cues.spout);
});
document.querySelector('[data-cue="tow"]').addEventListener('click', (event) => {
  cues.tow = !cues.tow;
  if (towLine) towLine.visible = cues.tow && ['tow', 'exhausted'].includes(whalePose);
  event.currentTarget.classList.toggle('active', cues.tow);
});
document.querySelector('[data-cue="row"]').addEventListener('click', (event) => {
  rowing = !rowing;
  event.currentTarget.classList.toggle('active', rowing);
});
document.querySelector('[data-cue="harpoon"]').addEventListener('click', (event) => {
  if (!harpoonFlight || !gltfRoot) return;
  const direction = new THREE.Vector3();
  camera.getWorldDirection(direction);
  const start = camera.position.clone().addScaledVector(direction, 1.5);
  const end = start.clone().addScaledVector(direction, 15);
  harpoonFlight.visible = true;
  throwState = { start, end, time: 0, duration: 0.26 };
  event.currentTarget.classList.add('active');
  window.setTimeout(() => event.currentTarget.classList.remove('active'), 420);
});

const loader = new GLTFLoader();
loader.load(new URL('art-preview.glb', viewerBaseUrl).href, async (gltf) => {
  gltfRoot = gltf.scene;
  scene.add(gltfRoot);
  gltfRoot.traverse((object) => {
    if (object.isMesh) {
      object.castShadow = true;
      object.receiveShadow = true;
      if (object.material) {
        object.material.needsUpdate = true;
        if (object.material.map) object.material.map.colorSpace = THREE.SRGBColorSpace;
      }
    }
  });

  whaleRoot = find('WhaleSilhouettePlaceholder');
  if (whaleRoot) {
    whaleBaseRotation.copy(whaleRoot.rotation);
    whaleBaseScale.copy(whaleRoot.scale);
    whaleBasePosition.copy(whaleRoot.position);
  }
  spoutRing = find('SpoutWaterDisturbanceRing');
  towLine = find('TowLinePlaceholder');
  harpoonFlight = find('HarpoonFlightArt');
  if (towLine) towLine.visible = false;
  if (harpoonFlight) harpoonFlight.visible = false;
  // Some GLTF viewers ignore Godot's visibility extension; set preview-only toggles explicitly.
  for (const name of ['SpoutTelegraphPlaceholder', 'HarpoonWaterSplashCue', 'TerminalRouteReturnPrompt', 'HarpoonFlightArt', 'TowLinePlaceholder', 'SnappedLineSegment_0', 'SnappedLineSegment_1', 'CutLineEnd_0', 'CutLineEnd_1']) {
    const object = find(name);
    if (object) object.visible = false;
  }
  gltfRoot.traverse((object) => {
    if (/^(HullSideBlockout_|BowStemBlockout$|SternStemBlockout$)/.test(object.name)) object.visible = false;
  });
  oarPivots = ['OarPivot_port_1', 'OarPivot_starboard_1', 'OarPivot_port_2', 'OarPivot_starboard_2']
    .map(find).filter(Boolean);
  crewFigures = ['AnonymousCrewLookdev_01', 'AnonymousCrewLookdev_02', 'AnonymousCrewLookdev_03', 'AnonymousCrewLookdev_04']
    .map(find).filter(Boolean);
  tailParts = [...gltfRoot.children].flatMap((node) => {
    const found = [];
    node.traverse((child) => { if (/TailFlukeLookdev|PectoralFinLookdev/.test(child.name)) found.push(child); });
    return found;
  });
  wakes = [find('BoatWake_port'), find('BoatWake_starboard')].filter(Boolean);

  if (whaleRoot) {
    const texture = await new THREE.TextureLoader().loadAsync(new URL('spout-splash.png', viewerBaseUrl).href);
    texture.colorSpace = THREE.SRGBColorSpace;
    texture.magFilter = THREE.NearestFilter;
    texture.minFilter = THREE.LinearMipmapLinearFilter;
    spoutSprite = new THREE.Sprite(new THREE.SpriteMaterial({ map: texture, transparent: true, opacity: 0.9, depthWrite: false, color: '#f1f4ef' }));
    spoutSprite.name = 'BrowserSpoutSpriteFromGodotArt';
    spoutSprite.position.set(-0.15, 1.05, 0);
    spoutSprite.scale.set(1.0, 1.78, 1);
    spoutSprite.visible = true;
    whaleRoot.add(spoutSprite);
  }

  if (spoutRing) spoutRing.visible = true;
  if (towLine) towLine.visible = cues.tow;
  setStatus('GODOT-ASSETS GELADEN · SLEEP OM TE KIJKEN', true);
}, undefined, (loadError) => {
  console.error(loadError);
  error.hidden = false;
  error.textContent = 'De scene kon niet laden. Controleer of previews/whaleboat-art-preview.glb is geëxporteerd.';
  setStatus('LADEN MISLUKT');
});

const clock = new THREE.Clock();
function render() {
  requestAnimationFrame(render);
  const delta = Math.min(clock.getDelta(), 0.04);
  animationClock += delta;
  controls.update();

  if (rowing) {
    // A slower, asymmetric catch-and-recovery stroke about the oarlocks' vertical axis.
    oarPivots.forEach((pivot, index) => {
      const stationOffset = Math.floor(index / 2) * 0.08;
      const phase = (animationClock * 0.78 + stationOffset) % 1;
      const stroke = phase < 0.38
        ? 0.5 - 0.5 * Math.cos(Math.PI * phase / 0.38)
        : 0.5 + 0.5 * Math.cos(Math.PI * (phase - 0.38) / 0.62);
      const side = pivot.name.includes('port') ? -1 : 1;
      const targetAngle = side * (stroke - 0.5) * 0.25;
      pivot.rotation.y = THREE.MathUtils.damp(pivot.rotation.y, targetAngle, 5, delta);
    });
    crewFigures.forEach((figure, index) => {
      figure.rotation.x = Math.sin(animationClock * Math.PI * 1.56 + Math.floor(index / 2) * 0.12) * 0.026;
    });
  } else {
    oarPivots.forEach((pivot) => { pivot.rotation.y = THREE.MathUtils.damp(pivot.rotation.y, 0, 4, delta); });
    crewFigures.forEach((figure) => { figure.rotation.x = THREE.MathUtils.damp(figure.rotation.x, 0, 4, delta); });
  }
  if (whaleRoot) {
    const hitKick = whalePose === 'hit' ? Math.sin(Math.min(1, whalePoseTimer / 0.7) * Math.PI) : 0;
    if (whalePoseTimer > 0) whalePoseTimer = Math.max(0, whalePoseTimer - delta);
    if (whalePose === 'hit' && whalePoseTimer <= 0) {
      whalePose = 'idle';
      document.querySelectorAll('.pose-button').forEach((item) => item.classList.toggle('active', item.dataset.pose === 'idle'));
      const note = document.querySelector('#pose-note');
      if (note) note.textContent = poseNotes.idle;
    }
    let roll = hitKick * 0.09;
    let yaw = 0;
    let depth = 0;
    let verticalScale = 1;
    if (whalePose === 'tow') roll += Math.sin(animationClock * 1.05) * 0.035;
    if (whalePose === 'exhausted') { roll += 0.13; verticalScale = 0.97; }
    if (whalePose === 'cut' || whalePose === 'snapped') yaw = 0.32;
    if (whalePose === 'capsized') roll = 1.05;
    if (whalePose === 'escaped') { depth = -0.9; verticalScale = 0.68; roll = -0.08; }
    whaleRoot.rotation.x = THREE.MathUtils.damp(whaleRoot.rotation.x, whaleBaseRotation.x, 2.4, delta);
    whaleRoot.rotation.y = THREE.MathUtils.damp(whaleRoot.rotation.y, whaleBaseRotation.y + yaw, 2.4, delta);
    whaleRoot.rotation.z = THREE.MathUtils.damp(whaleRoot.rotation.z, whaleBaseRotation.z + roll, 2.4, delta);
    whaleRoot.scale.x = THREE.MathUtils.damp(whaleRoot.scale.x, whaleBaseScale.x, 2.4, delta);
    whaleRoot.scale.y = THREE.MathUtils.damp(whaleRoot.scale.y, whaleBaseScale.y * verticalScale, 2.4, delta);
    whaleRoot.scale.z = THREE.MathUtils.damp(whaleRoot.scale.z, whaleBaseScale.z, 2.4, delta);
    whaleRoot.position.y = THREE.MathUtils.damp(whaleRoot.position.y, whaleBasePosition.y + (whalePose === 'escaped' ? -0.5 : 0), 2.4, delta);
    whaleRoot.position.z = THREE.MathUtils.damp(whaleRoot.position.z, whaleBasePosition.z + depth, 2.4, delta);
  }
  tailParts.forEach((part, index) => {
    const side = index % 2 ? 1 : -1;
    const strength = whalePose === 'tow' ? 1.5 : (whalePose === 'exhausted' || whalePose === 'escaped' ? 0.35 : 1);
    const rate = whalePose === 'tow' ? 1.25 : (whalePose === 'exhausted' ? 0.4 : 0.8);
    part.rotation.x = Math.sin(animationClock * rate + index * 0.35) * 0.065 * side * strength;
    part.rotation.z = Math.sin(animationClock * rate * 0.8 + index) * 0.025 * side * strength;
  });
  if (spoutSprite && spoutSprite.visible) {
    spoutSprite.position.y = 1.05 + Math.sin(animationClock * 1.7) * 0.07;
    spoutSprite.material.opacity = 0.82 + Math.sin(animationClock * 2.4) * 0.12;
  }
  if (spoutRing && spoutRing.visible) {
    const pulse = 0.92 + Math.sin(animationClock * 1.8) * 0.08;
    spoutRing.scale.setScalar(pulse);
  }
  wakes.forEach((wake) => {
    wake.visible = true;
    wake.material.transparent = true;
    wake.material.opacity = 0.7 + Math.sin(animationClock * 1.2) * 0.12;
  });
  if (throwState && harpoonFlight) {
    throwState.time += delta;
    const t = Math.min(1, throwState.time / throwState.duration);
    harpoonFlight.position.copy(throwState.start).lerp(throwState.end, t);
    const direction = throwState.end.clone().sub(throwState.start).normalize();
    harpoonFlight.lookAt(throwState.start.clone().add(direction));
    if (t >= 1) {
      harpoonFlight.visible = false;
      throwState = null;
    }
  }
  renderer.render(scene, camera);
}
render();
