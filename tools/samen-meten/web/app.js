'use strict';
const B = 1365, H = 768;
const KLEUR = { gemeten: '#67d08a', voorstel: '#f0c649', jij: '#62b4ff' };
const LAGEN = ['Boot', 'Bemanning', 'Riemen', 'Walvis', 'Golven', 'Harpoen', 'Lijn', 'Vragen'];
const $ = id => document.getElementById(id);
const doek = $('doek'), pen = doek.getContext('2d');
const kunst = document.createElement('canvas'); kunst.width = B; kunst.height = H;
const kpen = kunst.getContext('2d');

let n = 1, doc = null, gekozen = null, boven = null, sleep = null, schuif = null;
let schaal = 1, ox = 0, oy = 0, eigenZoom = false, lijnen = true, vraagstand = false, spatie = false, bezig = 0;
let terug = [], flits = {}, wacht = Promise.resolve();

// ---------- plaatjes en hun randen
const plaatjes = {};
function plaatje(url) {
  if (!plaatjes[url]) {
    const p = plaatjes[url] = { img: new Image(), klaar: false };
    p.img.onload = () => { p.klaar = true; meetRand(p); teken(); };
    p.img.src = url;
  }
  return plaatjes[url];
}
/** Volgt de zichtbare rand van een tekening pixel voor pixel. */
function meetRand(p) {
  const w = p.img.width, h = p.img.height, c = document.createElement('canvas');
  c.width = w; c.height = h;
  const g = c.getContext('2d', { willReadFrequently: true });
  g.drawImage(p.img, 0, 0);
  const d = g.getImageData(0, 0, w, h).data, vol = p.vol = new Uint8Array(w * h), pad = p.rand = new Path2D();
  for (let i = 0; i < vol.length; i++) vol[i] = d[i * 4 + 3] > 40 ? 1 : 0;
  const v = (x, y) => x >= 0 && y >= 0 && x < w && y < h ? vol[y * w + x] : 0;
  for (let y = 0; y <= h; y++) for (let x = 0, s = -1; x <= w; x++) {
    const r = x < w && v(x, y) !== v(x, y - 1);
    if (r && s < 0) s = x; else if (!r && s >= 0) { pad.moveTo(s, y); pad.lineTo(x, y); s = -1; }
  }
  for (let x = 0; x <= w; x++) for (let y = 0, s = -1; y <= h; y++) {
    const r = y < h && v(x, y) !== v(x - 1, y);
    if (r && s < 0) s = y; else if (!r && s >= 0) { pad.moveTo(x, s); pad.lineTo(x, y); s = -1; }
  }
}

// ---------- tekenen
const item = id => doc && doc.items.find(i => i.id === id);
const kleinste = p => [Math.min(...p.map(q => q[0])), Math.min(...p.map(q => q[1]))];
function tekenKunst() {
  kpen.clearRect(0, 0, B, H);
  const bg = plaatje(n === 1 ? 'art/zee-1.png' : `frame/${n}.png`);
  if (bg.klaar) kpen.drawImage(bg.img, 0, 0);
  kpen.imageSmoothingQuality = 'high';
  for (const i of doc.items) {
    if (!i.beeld) continue;
    const p = plaatje(`art/${i.beeld}.png`);
    if (!p.klaar) continue;
    if (i.soort === 'riem') {
      const [g, , b] = i.punten, l = Math.hypot(b[0] - g[0], b[1] - g[1]), br = i.extra.breed;
      kpen.save(); kpen.translate(g[0], g[1]); kpen.rotate(Math.atan2(b[1] - g[1], b[0] - g[0]) - Math.PI / 2);
      kpen.drawImage(p.img, -br / 2, 0, br, l); kpen.restore();
    } else if (i.soort === 'beeld') {
      const [[x0, y0], [x1, y1]] = i.punten;
      kpen.drawImage(p.img, x0, y0, x1 - x0, y1 - y0);
    }
  }
}
function vorm(i, punten, dash) {
  pen.strokeStyle = KLEUR[i.herkomst]; pen.setLineDash(dash || []);
  const px = 1 / schaal, p = punten;
  const dik = i.id === gekozen ? 2.6 : i.id === boven ? 2.2 : 1.2;
  pen.lineWidth = dik * px; pen.lineJoin = 'round';
  if (i.soort === 'beeld') {
    const [[x0, y0], [x1, y1]] = p, t = i.beeld && plaatje(`art/${i.beeld}.png`);
    if (t && t.klaar) {
      const sx = (x1 - x0) / t.img.width, sy = (y1 - y0) / t.img.height;
      pen.save(); pen.translate(x0, y0); pen.scale(sx, sy); pen.lineWidth = dik * px / Math.max(sx, sy); pen.stroke(t.rand); pen.restore();
    } else pen.strokeRect(x0, y0, x1 - x0, y1 - y0);
  } else if (i.soort === 'punt') {
    const r = 9 * px;
    pen.beginPath(); pen.arc(p[0][0], p[0][1], r, 0, 7); pen.stroke();
    if (i.laag === 'Vragen') { pen.fillStyle = KLEUR[i.herkomst]; pen.font = `600 ${15 * px}px system-ui`; pen.textAlign = 'center'; pen.textBaseline = 'middle'; pen.fillText('?', p[0][0], p[0][1]); }
  } else {
    pen.beginPath(); p.forEach((q, k) => k ? pen.lineTo(q[0], q[1]) : pen.moveTo(q[0], q[1]));
    if (i.soort === 'vlak') { pen.closePath(); pen.fillStyle = KLEUR[i.herkomst] + '1c'; pen.fill(); }
    pen.stroke();
  }
  pen.setLineDash([]);
}
function grepen(i) {
  if (i.soort === 'beeld') return i.beeld ? [[i.punten[1][0], i.punten[1][1], 1]] : i.punten.map((p, k) => [...p, k]);
  return i.soort === 'punt' ? [] : i.punten.map((p, k) => [...p, k]);
}
let gepland = false;
function teken() { if (!gepland) { gepland = true; requestAnimationFrame(() => { gepland = false; if (doc) nu(); }); } }
function nu() {
  const r = window.devicePixelRatio || 1, w = doek.clientWidth, h = doek.clientHeight;
  if (doek.width !== Math.round(w * r) || doek.height !== Math.round(h * r)) { doek.width = Math.round(w * r); doek.height = Math.round(h * r); }
  if (!eigenZoom) { schaal = Math.min((w - 24) / B, (h - 24) / H); ox = (w - B * schaal) / 2; oy = (h - H * schaal) / 2; }
  tekenKunst();
  pen.setTransform(r, 0, 0, r, 0, 0); pen.clearRect(0, 0, w, h);
  pen.translate(ox, oy); pen.scale(schaal, schaal);
  pen.imageSmoothingEnabled = schaal < 1; pen.imageSmoothingQuality = 'high';
  pen.drawImage(kunst, 0, 0);
  const t = performance.now();
  let door = false;
  for (const i of doc.items) {
    const net = flits[i.id] > t;
    if (net) door = true;
    if (lijnen || i.id === gekozen || i.id === boven || net) vorm(i, i.punten);
    if (net) { pen.save(); pen.globalAlpha = (flits[i.id] - t) / 1800; pen.shadowColor = KLEUR[i.herkomst]; pen.shadowBlur = 22; vorm(i, i.punten); vorm(i, i.punten); pen.restore(); }
    if (i.strijd) vorm({ ...i, herkomst: i.strijd.door === 'jij' ? 'jij' : 'voorstel' }, i.strijd.punten, [9 / schaal, 6 / schaal]);
  }
  const g = item(gekozen);
  if (g) for (const [x, y] of grepen(g)) {
    const s = 5 / schaal; pen.fillStyle = '#fff'; pen.strokeStyle = '#000'; pen.lineWidth = 1 / schaal;
    pen.fillRect(x - s, y - s, 2 * s, 2 * s); pen.strokeRect(x - s, y - s, 2 * s, 2 * s);
  }
  if (door) teken();
}

// ---------- aanwijzen
const wereld = e => { const r = doek.getBoundingClientRect(); return [(e.clientX - r.left - ox) / schaal, (e.clientY - r.top - oy) / schaal]; };
function totLijn(x, y, a, b) {
  const dx = b[0] - a[0], dy = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy || 1)));
  return Math.hypot(a[0] + t * dx - x, a[1] + t * dy - y);
}
function raak(x, y) {
  const m = 7 / schaal, alle = [...doc.items].reverse();
  const dun = alle.find(i => i.soort === 'punt' ? Math.hypot(i.punten[0][0] - x, i.punten[0][1] - y) < 11 / schaal
    : (i.soort === 'lijn' || i.soort === 'vlak') && (lijnen || i.id === gekozen) && i.punten.some((p, k) => (k || i.soort === 'vlak') && totLijn(x, y, i.punten[(k || i.punten.length) - 1], p) < m));
  if (dun) return dun;
  return alle.find(i => {
    if (i.soort === 'riem') return totLijn(x, y, i.punten[0], i.punten[2]) < Math.max(m, i.extra.breed / 4);
    if (i.soort !== 'beeld') return false;
    const [[x0, y0], [x1, y1]] = i.punten;
    if (x < x0 || y < y0 || x >= x1 || y >= y1) return false;
    const p = i.beeld && plaatjes[`art/${i.beeld}.png`];
    if (!i.beeld) return lijnen;
    return p && p.klaar && p.vol[Math.floor((y - y0) / (y1 - y0) * p.img.height) * p.img.width + Math.floor((x - x0) / (x1 - x0) * p.img.width)];
  }) || null;
}
const kind = id => doc.items.filter(i => i.extra && i.extra.bij === id);
const kopie = p => p.map(q => [...q]);
const rond = p => p.map(q => [Math.round(q[0] * 10) / 10, Math.round(q[1] * 10) / 10]);

function pasToe(x, y) {
  const s = sleep, dx = x - s.x, dy = y - s.y, i = item(s.id);
  if (!i) return;
  const o = s.oud.get(i.id);
  let nieuw;
  if (s.greep === null) nieuw = o.map(p => [p[0] + dx, p[1] + dy]);
  else if (i.soort === 'riem') nieuw = riemVan(o, s.greep, [o[s.greep][0] + dx, o[s.greep][1] + dy]);
  else if (i.soort === 'beeld' && i.beeld) {
    const w = o[1][0] - o[0][0], h = o[1][1] - o[0][1], f = Math.max(.1, ((w + dx) * w + (h + dy) * h) / (w * w + h * h));
    nieuw = [o[0], [o[0][0] + w * f, o[0][1] + h * f]];
  } else { nieuw = kopie(o); nieuw[s.greep] = [o[s.greep][0] + dx, o[s.greep][1] + dy]; }
  if (i.soort === 'beeld' && !i.beeld) nieuw = [kleinste(nieuw), [Math.max(nieuw[0][0], nieuw[1][0]), Math.max(nieuw[0][1], nieuw[1][1])]];
  zetPunten(i, nieuw, s.oud);
}
/** Een riem blijft recht en even lang; hij draait om zijn dol. */
function riemVan(o, k, q) {
  const L = Math.hypot(o[2][0] - o[0][0], o[2][1] - o[0][1]);
  let [g, p, b] = kopie(o);
  if (k === 0) g = q; else if (k === 1) p = q; else b = q;
  const van = k === 2 ? b : g, d = Math.hypot(p[0] - van[0], p[1] - van[1]) || 1;
  const eind = [van[0] + (p[0] - van[0]) / d * L, van[1] + (p[1] - van[1]) / d * L];
  return k === 2 ? [eind, p, b] : [g, p, eind];
}
/** Wat bij een onderdeel hoort (banken, dollen, bemanning) schuift en groeit mee. */
function zetPunten(i, nieuw, oud) {
  i.punten = nieuw;
  const o = oud.get(i.id), f = i.soort === 'beeld' ? (nieuw[1][0] - nieuw[0][0]) / (o[1][0] - o[0][0]) : 1;
  for (const k of oud.keys()) if (k !== i.id) {
    const c = item(k);
    if (c) c.punten = oud.get(k).map(p => [nieuw[0][0] + (p[0] - o[0][0]) * f, nieuw[0][1] + (p[1] - o[0][1]) * f]);
  }
}
function begin(i, greep, x, y) {
  const oud = new Map([[i.id, kopie(i.punten)]]);
  for (const c of kind(i.id)) oud.set(c.id, kopie(c.punten));
  return { id: i.id, greep, x, y, oud, rev: doc.rev, bewogen: false };
}
function klaar(s) {
  const acties = [], keer = [];
  for (const [id, o] of s.oud) {
    const i = item(id); if (!i) continue;
    const p = i.punten = rond(i.punten);
    if (JSON.stringify(p) !== JSON.stringify(rond(o))) { const mee = id !== s.id; acties.push({ wat: 'zet', id, punten: p, rev: s.rev, mee }); keer.push({ id, punten: rond(o), mee }); }
  }
  if (!acties.length) return;
  terug.push({ n, keer }); $('terug').disabled = false;
  stuur(acties);
}

doek.addEventListener('pointerdown', e => {
  if (!doc) return;
  doek.focus({ preventScroll: true });
  const [x, y] = wereld(e);
  if (e.button === 1 || spatie) { schuif = { x: e.clientX - ox, y: e.clientY - oy }; doek.setPointerCapture(e.pointerId); e.preventDefault(); return; }
  if (e.button) return;
  if (vraagstand) { nieuweVraag(x, y); return; }
  const g = item(gekozen), h = g && grepen(g).find(q => Math.hypot(q[0] - x, q[1] - y) < 10 / schaal);
  if (h) sleep = begin(g, h[2], x, y);
  else {
    const i = raak(x, y);
    kies(i ? i.id : null);
    if (i) sleep = begin(i, null, x, y);
    else if (eigenZoom) schuif = { x: e.clientX - ox, y: e.clientY - oy };
  }
  if (sleep || schuif) doek.setPointerCapture(e.pointerId);
});
doek.addEventListener('pointermove', e => {
  if (!doc) return;
  if (schuif) { eigenZoom = true; ox = e.clientX - schuif.x; oy = e.clientY - schuif.y; return teken(); }
  const [x, y] = wereld(e);
  if (sleep) {
    if (!sleep.bewogen && Math.hypot(x - sleep.x, y - sleep.y) < 3 / schaal) return;
    sleep.bewogen = true; pasToe(x, y); return teken();
  }
  const i = raak(x, y), id = i ? i.id : null;
  doek.style.cursor = vraagstand ? 'crosshair' : i ? 'move' : 'default';
  if (id !== boven) { boven = id; wenk(); teken(); }
});
function loslaten() {
  schuif = null;
  const s = sleep; sleep = null;
  if (s && s.bewogen) klaar(s);
}
doek.addEventListener('pointerup', loslaten);
doek.addEventListener('pointercancel', () => {
  if (sleep) for (const [id, p] of sleep.oud) { const i = item(id); if (i) i.punten = p; }
  sleep = schuif = null; teken();
});
doek.addEventListener('pointerleave', () => { if (!sleep) { boven = null; wenk(); teken(); } });
function zoom(f, cx = doek.clientWidth / 2, cy = doek.clientHeight / 2) {
  const s = Math.max(.2, Math.min(8, schaal * f)); f = s / schaal; eigenZoom = true;
  ox = cx - (cx - ox) * f; oy = cy - (cy - oy) * f; schaal = s; teken();
}
doek.addEventListener('wheel', e => { e.preventDefault(); const r = doek.getBoundingClientRect(); zoom(Math.exp(-e.deltaY * .0015), e.clientX - r.left, e.clientY - r.top); }, { passive: false });
let duw = null, duwTijd = 0;
function duwKlaar() { clearTimeout(duwTijd); const s = duw; duw = null; if (s) klaar(s); }
doek.addEventListener('keydown', e => {
  if (e.key === ' ') { spatie = true; e.preventDefault(); return; }
  const p = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[e.key], i = item(gekozen);
  if (!p || !i || sleep) return;
  e.preventDefault();
  if (duw && duw.id !== i.id) duwKlaar();
  duw = duw || Object.assign(begin(i, null, 0, 0), { dx: 0, dy: 0 });
  duw.dx += p[0] * (e.shiftKey ? 10 : 1); duw.dy += p[1] * (e.shiftKey ? 10 : 1);
  zetPunten(i, duw.oud.get(i.id).map(q => [q[0] + duw.dx, q[1] + duw.dy]), duw.oud);
  clearTimeout(duwTijd); duwTijd = setTimeout(duwKlaar, 500); teken();
});
addEventListener('keyup', e => { if (e.key === ' ') spatie = false; });
addEventListener('keydown', e => {
  if (e.target.tagName === 'TEXTAREA') return;
  if ((e.ctrlKey || e.metaKey) && e.key === 'z') { e.preventDefault(); ongedaan(); }
  if (e.key === 'Escape') { zetVraagstand(false); kies(null); }
});
function ongedaan() {
  duwKlaar();
  const t = terug.pop(); $('terug').disabled = !terug.length;
  if (!t) return;
  if (t.n !== n) { wissel(t.n).then(() => { terug.push(t); ongedaan(); }); return; }
  wacht.then(() => stuur(t.keer.filter(k => item(k.id)).map(k => ({ wat: 'zet', ...k, rev: doc.rev }))));
}

// ---------- praten met de server
function meld(t) { $('melding').textContent = t; $('melding').hidden = false; clearTimeout(meld.t); meld.t = setTimeout(() => { $('melding').hidden = true; }, 5000); }
function stuur(acties) {
  if (!acties.length) return wacht;
  const voor = n; bezig++;
  wacht = wacht.then(async () => {
    try {
      const r = await fetch('api/doe', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ n: voor, acties }) });
      const d = await r.json();
      if (!r.ok) throw new Error(d.fout || 'Opslaan lukte niet');
      if (voor === n) neem(d, false);
      verbinding(true);
    } catch (f) { meld(f instanceof TypeError ? 'Geen verbinding. Je laatste wijziging is niet opgeslagen.' : f.message); if (doc) doc.rev = -1; }
    finally { bezig--; }
  });
  return wacht;
}
function neem(d, laatZien) {
  if (doc && d.beeld === doc.beeld && laatZien) for (const i of d.items) {
    const o = item(i.id);
    if (!o || JSON.stringify(o.punten) !== JSON.stringify(i.punten) || o.status !== i.status) flits[i.id] = performance.now() + 1800;
  }
  const s = sleep || duw;
  if (s && doc) for (const id of s.oud.keys()) { const a = d.items.find(i => i.id === id), b = item(id); if (a && b) a.punten = b.punten; }
  doc = d;
  if (gekozen && !item(gekozen)) gekozen = null;
  paneel(); teken();
}
function verbinding(ok) { const v = $('verbinding'); v.className = ok ? '' : 'weg'; v.textContent = ok ? 'Alles is opgeslagen' : 'Geen verbinding, ik probeer het opnieuw'; }
async function haal() {
  if (bezig) return;
  const voor = n;
  try {
    const r = await fetch(`api/beeld?n=${voor}&rev=${doc && doc.beeld === voor ? doc.rev : ''}`);
    const d = await r.json();
    if (!r.ok) throw new Error(d.fout);
    verbinding(true);
    if (voor === n && !d.zelfde && !bezig) neem(d, true);
  } catch { verbinding(false); }
}
(async function lus() { if (!document.hidden) await haal(); setTimeout(lus, 1000); })();
async function wissel(k) { duwKlaar(); n = k; gekozen = boven = null; doc = null; eigenZoom = false; wenk(); await wacht; await haal(); }

// ---------- paneel
function maak(tag, eig = {}, ...kids) { const e = document.createElement(tag); for (const k in eig) k in e ? e[k] = eig[k] : e.setAttribute(k, eig[k]); e.append(...kids); return e; }
const knop = (t, f, klas = '') => maak('button', { type: 'button', className: klas, onclick: f }, t);
const STAND = i => i.beslis || i.strijd ? 'kies jij' : i.opmerking ? 'terug naar mij' : i.laag === 'Vragen' ? (i.antwoord_agent ? 'beantwoord' : 'voor mij')
  : i.status === 'later' ? 'na proefspelen' : i.status === 'akkoord' ? (i.status_door === 'jij' ? '✓ door jou' : '✓ door mij') : 'open';
function kies(id) { if (id !== gekozen) { gekozen = id; detail(); lijst(); teken(); } }
function wenk() {
  const i = item(boven);
  $('wenk').textContent = vraagstand ? 'Klik op de plek waar je vraag over gaat' : i ? (i.laag === 'Vragen' ? i.reden : i.naam) : doc && n > 1 && !doc.items.length ? 'Dit beeld is nog niet gemeten. Je kunt er al wel vragen in zetten.' : '';
}
function paneel() { jouw(); detail(); lijst(); controles(); logboek(); wenk(); scenes(); }
function scenes() {
  $('scenes').replaceChildren(...doc.scenes.map((s, k) => maak('button', { type: 'button', 'aria-current': String(k + 1 === n), onclick: () => wissel(k + 1) }, `${k + 1}. ${s}`)));
}
function jouw() {
  const uit = [];
  for (const i of doc.items) {
    if (i.strijd) {
      const ikNu = i.strijd.door === 'jij';
      uit.push(maak('div', { className: 'vraag' }, maak('p', {}, `${i.naam}: we hebben hem allebei ergens anders gezet. De stippellijn is de tweede plek.`),
        maak('div', { className: 'rij' }, knop('Jouw plek', () => stuur([{ wat: 'kies', id: i.id, keuze: ikNu ? 'ander' : 'huidig' }]), 'hoofd'),
          knop('Mijn plek', () => stuur([{ wat: 'kies', id: i.id, keuze: ikNu ? 'huidig' : 'ander' }])))));
    }
    if (i.beslis) uit.push(maak('div', { className: 'vraag' }, maak('p', {}, i.beslis.vraag),
      maak('div', { className: 'rij' }, ...i.beslis.opties.map((o, k) => knop(o, () => stuur([{ wat: 'antwoord', id: i.id, keuze: k }]), k ? '' : 'hoofd')))));
  }
  $('jouw').replaceChildren(maak('h2', {}, 'Voor jou'), ...(uit.length ? uit : [maak('p', { className: 'zacht' }, 'Niets. Je hoeft nu niets te kiezen.')]));
}
let detailVan = '';
function detail() {
  const d = $('detail'), i = item(gekozen);
  const vlag = i ? JSON.stringify([i.id, i.reden, i.status, i.status_door, i.status_reden, i.opmerking, i.antwoord_agent, i.besloten, !!i.beslis, !!i.strijd, i.herkomst]) : '';
  if (vlag === detailVan) return;        // laat half getypte tekst staan
  detailVan = vlag;
  if (!i) return d.replaceChildren();
  const uit = [maak('h2', {}, i.naam)];
  if (i.reden) uit.push(maak('p', {}, i.reden));
  if (i.besloten) uit.push(maak('p', { className: 'zacht' }, `Jouw keuze: ${i.besloten.antwoord}`));
  if (i.status_reden && i.status !== 'open') uit.push(maak('p', { className: 'zacht' }, `${i.status_door === 'jij' ? 'Door jou' : 'Door mij'}: ${i.status_reden}`));
  if (i.antwoord_agent) uit.push(maak('p', {}, `Mijn antwoord: ${i.antwoord_agent}`));
  if (i.opmerking) uit.push(maak('p', {}, `Jij: ${i.opmerking}`));
  if (i.laag === 'Vragen') uit.push(knop('Vraag weghalen', () => stuur([{ wat: 'weg', id: i.id }])));
  else {
    const t = maak('textarea', { rows: 2, maxLength: 500, placeholder: 'Wat moet er anders?', 'aria-label': 'Wat moet er anders?' });
    const rij = maak('div', { className: 'rij' });
    if (!i.beslis && !i.strijd && !(i.status === 'akkoord' && i.status_door === 'jij')) rij.append(knop('Akkoord', () => stuur([{ wat: 'status', id: i.id, status: 'akkoord' }])));
    rij.append(knop('Stuur terug', () => { if (!t.value.trim()) { t.focus(); return meld('Schrijf kort op wat er anders moet.'); } stuur([{ wat: 'opmerking', id: i.id, tekst: t.value }]); }));
    uit.push(t, rij);
  }
  d.replaceChildren(...uit);
}
function lijst() {
  const uit = [];
  for (const l of LAGEN) {
    const its = doc.items.filter(i => i.laag === l);
    if (its.length) uit.push(maak('h3', {}, l), ...its.map(i => maak('button', { type: 'button', className: `item ${i.herkomst}`, 'aria-current': String(i.id === gekozen), onclick: () => kies(i.id) }, i.laag === 'Vragen' ? i.reden : i.naam, maak('span', {}, STAND(i)))));
  }
  $('lijst').replaceChildren(...(uit.length ? uit : [maak('p', { className: 'zacht' }, 'Nog niets gemeten in dit beeld.')]));
}
function controles() {
  const mis = doc.controles.filter(c => !c.ok), goed = doc.controles.length - mis.length;
  $('controles').replaceChildren(...mis.map(c => maak('li', { className: 'mis' }, 'Klopt niet: ' + c.tekst)), maak('li', { className: 'zacht' }, doc.controles.length ? `${goed} van ${doc.controles.length} kloppen` : 'Nog geen controles'));
}
function logboek() {
  $('log').replaceChildren(...doc.log.slice(-40).reverse().map(r => maak('li', {}, maak('span', { className: 'zacht' }, `${r.wie === 'jij' ? 'Jij' : 'Ik'}, ${new Date(r.tijd).toLocaleTimeString('nl-NL', { hour: '2-digit', minute: '2-digit' })}  `), r.tekst)));
}

// ---------- vragen en knoppen
function zetVraagstand(aan) { vraagstand = aan; $('stel').setAttribute('aria-pressed', String(aan)); wenk(); }
function nieuweVraag(x, y) {
  zetVraagstand(false); gekozen = null; detailVan = 'nieuw';
  const t = maak('textarea', { rows: 3, maxLength: 500, 'aria-label': 'Je vraag', placeholder: 'Bijvoorbeeld: mag de golf hier hoger?' });
  $('detail').replaceChildren(maak('h2', {}, 'Vraag op deze plek'), t, maak('div', { className: 'rij' },
    knop('Vraag achterlaten', () => {
      if (!t.value.trim()) return t.focus();
      stuur([{ wat: 'nieuw', id: `vraag-${Date.now().toString(36)}`, naam: 'Vraag', laag: 'Vragen', soort: 'punt', punten: rond([[x, y]]), reden: t.value }]); detailVan = '-'; detail();
    }, 'hoofd'), knop('Annuleren', () => { detailVan = '-'; detail(); })));
  $('detail').scrollIntoView({ block: 'nearest' }); t.focus();
}
$('lijnen').onclick = () => { lijnen = !lijnen; $('lijnen').setAttribute('aria-pressed', String(lijnen)); teken(); };
$('stel').onclick = () => zetVraagstand(!vraagstand);
$('terug').onclick = ongedaan;
$('in').onclick = () => zoom(1.25); $('uit').onclick = () => zoom(.8);
$('passend').onclick = () => { eigenZoom = false; teken(); };
new ResizeObserver(teken).observe(doek);
