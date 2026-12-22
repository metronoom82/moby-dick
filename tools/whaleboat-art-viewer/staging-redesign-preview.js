const canvas = document.querySelector('#stage');
const ctx = canvas.getContext('2d');
const status = document.querySelector('#status');
const toggle = document.querySelector('#toggle-stations');
const W = 1376;
const H = 768;
const assetForCrew = {
  starbuck: '/redesign/crew/starbuck.png',
  queequeg: '/redesign/crew/queequeg.png',
  unnamed_1: '/redesign/crew/rower-01.png',
  unnamed_2: '/redesign/crew/rower-02.png',
  unnamed_3: '/redesign/crew/rower-03.png',
};
const boat = new Image();
const spriteImages = new Map();
let layout = null;
let showStations = false;
let loadErrors = 0;

function loadImage(image, path) {
  return new Promise((resolve, reject) => {
    image.onload = () => resolve(image);
    image.onerror = () => reject(new Error(`Could not load ${path}`));
    image.src = path;
  });
}

function draw() {
  ctx.clearRect(0, 0, W, H);
  ctx.fillStyle = '#293a40';
  ctx.fillRect(0, 0, W, H);
  if (!boat.complete || !boat.naturalWidth || !layout) return;
  ctx.imageSmoothingEnabled = true;
  ctx.drawImage(boat, 0, 0, W, H);

  const ordered = [...layout.crew_stations].sort((a, b) => a.anchor_px[1] - b.anchor_px[1]);
  for (const station of ordered) {
    const image = spriteImages.get(station.crew_id);
    if (!image?.complete || !image.naturalHeight) continue;
    const [x, seatY] = station.anchor_px;
    const height = station.height_px;
    const width = height * image.naturalWidth / image.naturalHeight;
    const top = seatY - height * station.seat_fraction_from_sprite_top;
    ctx.drawImage(image, x - width / 2, top, width, height);
  }

  if (showStations) {
    layout.crew_stations.forEach((station, index) => {
      const [x, y] = station.anchor_px;
      ctx.beginPath();
      ctx.fillStyle = 'rgba(17, 27, 29, .9)';
      ctx.strokeStyle = '#f1c981';
      ctx.lineWidth = 3;
      ctx.arc(x, y, 15, 0, Math.PI * 2);
      ctx.fill();
      ctx.stroke();
      ctx.fillStyle = '#fff0d3';
      ctx.font = '700 13px ui-monospace, monospace';
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText(String(index + 1), x, y + .5);
    });
  }
}

async function initialize() {
  try {
    const response = await fetch('/redesign/layout.json', { cache: 'no-store' });
    if (!response.ok) throw new Error(`Layout fetch failed: ${response.status}`);
    layout = await response.json();
    const tasks = [loadImage(boat, '/redesign/boat.png')];
    for (const station of layout.crew_stations) {
      const image = new Image();
      spriteImages.set(station.crew_id, image);
      tasks.push(loadImage(image, assetForCrew[station.crew_id]));
    }
    const results = await Promise.allSettled(tasks);
    loadErrors = results.filter(result => result.status === 'rejected').length;
    status.textContent = loadErrors
      ? `Staging geladen met ${loadErrors} ontbrekende afbeelding(en).`
      : 'Lege sloep en vijf losse personagekandidaten geladen.';
    draw();
  } catch (error) {
    status.textContent = `Preview kon niet laden: ${error.message}`;
  }
}

toggle.addEventListener('click', () => {
  showStations = !showStations;
  toggle.setAttribute('aria-pressed', String(showStations));
  toggle.textContent = showStations ? 'Verberg stationpunten' : 'Toon stationpunten';
  draw();
});
window.addEventListener('resize', draw);
initialize();
