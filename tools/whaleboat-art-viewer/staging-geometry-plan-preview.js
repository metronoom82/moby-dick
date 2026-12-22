const canvas = document.querySelector('#plan');
const ctx = canvas.getContext('2d');
const status = document.querySelector('#status');
const table = document.querySelector('#measurements');
const toggle = document.querySelector('#toggle');
const W = 1376;
const H = 768;
const boat = new Image();
let plan = null;
let measurements = null;
let showOverlay = true;

function trace(points, color, width = 2, dashed = true) {
  if (!points?.length) return;
  ctx.save();
  ctx.strokeStyle = color;
  ctx.lineWidth = width;
  ctx.setLineDash(dashed ? [8, 6] : []);
  ctx.beginPath();
  points.forEach(([x, y], index) => index ? ctx.lineTo(x, y) : ctx.moveTo(x, y));
  ctx.stroke();
  ctx.restore();
}

function draw() {
  if (!boat.complete || !boat.naturalWidth || !plan || !measurements) return;
  ctx.clearRect(0, 0, W, H);
  ctx.drawImage(boat, 0, 0, W, H);
  if (!showOverlay) return;

  const measures = plan.screen_measurements;
  ctx.save();
  ctx.lineWidth = 3;
  ctx.setLineDash([9, 6]);
  ctx.strokeStyle = '#69e0cb';
  ctx.beginPath();
  ctx.moveTo(measures.centerline_x_px, 120);
  ctx.lineTo(measures.centerline_x_px, 670);
  ctx.stroke();
  ctx.setLineDash([]);
  ctx.font = '600 14px ui-monospace, monospace';
  ctx.textAlign = 'left';
  ctx.textBaseline = 'middle';
  ctx.fillStyle = '#b4fff1';
  ctx.fillText('as x=688', measures.centerline_x_px + 12, 555);

  const hull = measurements.gunwale_and_hull_profiles;
  for (const side of ['port', 'starboard']) {
    trace(hull[`outer_${side}_gunwale_px`], '#54cbd0', 2, true);
    trace(hull[`inner_${side}_hull_edge_px`], '#90a8ff', 2, true);
  }

  measures.row_thwart_landmarks.forEach((item, index) => {
    const points = item.top_face_polygon_px;
    ctx.beginPath();
    points.forEach(([x, y], pointIndex) => pointIndex ? ctx.lineTo(x, y) : ctx.moveTo(x, y));
    ctx.closePath();
    ctx.fillStyle = 'rgba(255, 198, 105, 0.16)';
    ctx.fill();
    ctx.strokeStyle = '#ffd27c';
    ctx.lineWidth = 3;
    ctx.stroke();
    ctx.fillStyle = '#17201f';
    ctx.beginPath();
    ctx.arc(measures.centerline_x_px, item.center_y_px, 14, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = '#ffd27c';
    ctx.lineWidth = 2;
    ctx.stroke();
    ctx.fillStyle = '#fff0d1';
    ctx.font = '700 12px ui-monospace, monospace';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(String(index + 1), measures.centerline_x_px, item.center_y_px);
    const label = `${item.span_px}px · ±${item.edge_uncertainty_px}px`;
    ctx.font = '600 12px ui-monospace, monospace';
    ctx.textAlign = 'left';
    ctx.fillStyle = '#101918';
    ctx.fillRect(item.x_min_px + 6, item.center_y_px - 24, 156, 20);
    ctx.fillStyle = '#f5ddb0';
    ctx.fillText(label, item.x_min_px + 11, item.center_y_px - 14);
  });

  const aft = measurements.aft_steering.visible_pivot_center_px;
  ctx.strokeStyle = '#ff7f79';
  ctx.lineWidth = 4;
  ctx.beginPath();
  ctx.moveTo(aft[0] - 18, aft[1]);
  ctx.lineTo(aft[0] + 18, aft[1]);
  ctx.moveTo(aft[0], aft[1] - 18);
  ctx.lineTo(aft[0], aft[1] + 18);
  ctx.stroke();
  ctx.fillStyle = '#ffe0dc';
  ctx.font = '600 12px ui-monospace, monospace';
  ctx.fillText('tiller pivot only', aft[0] + 22, aft[1] + 4);
  ctx.restore();
}

async function initialize() {
  try {
    const [planResponse, measurementResponse] = await Promise.all([
      fetch('/redesign/geometry-plan.json', { cache: 'no-store' }),
      fetch('/redesign/geometry-measurements.json', { cache: 'no-store' })
    ]);
    if (!planResponse.ok) throw new Error(`geometry plan fetch failed: ${planResponse.status}`);
    if (!measurementResponse.ok) throw new Error(`raster measurements fetch failed: ${measurementResponse.status}`);
    [plan, measurements] = await Promise.all([planResponse.json(), measurementResponse.json()]);
    table.innerHTML = plan.screen_measurements.row_thwart_landmarks.map(item => `
      <tr><td>${item.station_id.replaceAll('_', ' ')}</td><td>${item.center_y_px}</td><td>${item.x_min_px}–${item.x_max_px}</td><td>${item.span_px} ±${item.edge_uncertainty_px}</td></tr>
    `).join('');
    await new Promise((resolve, reject) => {
      boat.onload = resolve;
      boat.onerror = reject;
      boat.src = '/redesign/boat.png';
    });
    status.textContent = 'Bronplaat · rastermeting v02 · handgetraceerde randen met onzekerheid · geen bemanning';
    draw();
  } catch (error) {
    status.textContent = `Meetpreview kon niet laden: ${error.message}`;
  }
}

toggle.addEventListener('click', () => {
  showOverlay = !showOverlay;
  toggle.setAttribute('aria-pressed', String(showOverlay));
  toggle.textContent = showOverlay ? 'Verberg meetoverlay' : 'Toon meetoverlay';
  draw();
});
window.addEventListener('resize', draw);
initialize();
