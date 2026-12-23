'use strict';
/* Proefspelen: één slag over de deining, met de maten uit het werk.
   De meetkant blijft in Python (zet_riemen.cyclus geeft de drie houdingen); dit tekent en beweegt.
   Er wordt niets geschreven: wat hier te zien is, is wat de tool zou zetten als hij mocht. */
const $ = id => document.getElementById(id);
const doek = $('doek'), pen = doek.getContext('2d');
const B = 1365, H = 768;
const zee = document.createElement('canvas'); zee.width = B; zee.height = H;   // de zeelaag, apart gestanst
const zpen = zee.getContext('2d');
const MANNEN = [['queequeg', 'Queequeg', 'queequeg'], ['roeier-1', 'roeier 1', 'bakboord-voor'],
                ['roeier-2', 'roeier 2', 'stuurboord-achter'], ['roeier-3', 'roeier 3', 'roeier-3']];
const TIJD = [0, .45, .8, 1];          // vooruit → trek → einde → weer vooruit
const GRENS = .06, DOL = 16;           // dezelfde grenzen als het programma meet

let n = 1, data = null, playing = true, spoor = false, lijnen = true;
let p = { tempo: 24, trappen: 1, golf: 40, golfl: 900, stroom: 120 };
let tijd = 0, vorige = performance.now(), waterlijn = H - 60;

const platen = {};
function plaat(url) {
  if (!platen[url]) {
    const q = platen[url] = { img: new Image(), klaar: false };
    q.img.onload = () => { q.klaar = true; teken(); };
    q.img.src = url;
  }
  return platen[url];
}

// ---------- de slag: twee poses en een deel ertussen
function fase() { return ((tijd * p.tempo / 60) % 1 + 1) % 1; }
function deel(f) {
  let k = 0;
  while (k < 2 && f >= TIJD[k + 1]) k++;
  const breed = TIJD[k + 1] - TIJD[k], t = (f - TIJD[k]) / breed;
  if (p.trappen > 1) return [k, (k + 1) % 3, Math.round(t * p.trappen) / p.trappen];
  return [k, (k + 1) % 3, t < .5 ? 0 : 1];       // stop-motion: de pose zelf, geen zweven ertussen
}
const sn = (a, b, k) => a + (b - a) * k;
const meng = (A, Bp, k) => A.map((q, i) => [sn(q[0], Bp[i][0], k), sn(q[1], Bp[i][1], k)]);

/** Alle stukken van dit moment. Punten gemengd, art opgelost van de ene pose naar de andere. */
function moment(f) {
  const [i, j, k] = deel(f), uit = {};
  for (const id in data.fasen[0].stukken) {
    const a = data.fasen[i].stukken[id], b = data.fasen[j].stukken[id];
    if (!a || !b) continue;
    uit[id] = { id, laag: a.laag, soort: a.soort, punten: meng(a.punten, b.punten, k),
                breed: sn(a.extra.breed || 0, b.extra.breed || 0, k),
                hand: a.extra.hand && b.extra.hand ? [sn(a.extra.hand[0], b.extra.hand[0], k),
                                                      sn(a.extra.hand[1], b.extra.hand[1], k)] : a.extra.hand,
                Kunst: a.beeld === b.beeld ? [[a.beeld, 1]] : [[a.beeld, 1 - k], [b.beeld, k]] };
  }
  return uit;
}

// ---------- deining: de boot stut en kantelt, het water blijft waar het is
let proef = null;                            // een vaste plek op de golf, voor de meting
const wig = () => proef === null ? tijd * p.stroom : proef;
const hoog = x => waterlijn - (p.golf / 2) * Math.cos(2 * Math.PI * (x - wig()) / p.golfl);
const helling = x => (p.golf / 2) * (2 * Math.PI / p.golfl) * Math.sin(2 * Math.PI * (x - wig()) / p.golfl);
function draai(P, c, dy, hoek) {
  const [cx, cy] = c, k = Math.cos(hoek), s = Math.sin(hoek);
  return P.map(([x, y]) => [cx + (x - cx) * k - (y + dy - cy) * s, cy + (x - cx) * s + (y + dy - cy) * k]);
}
/** Alles wat aan de boot vastzit gaat mee: banken, mannen, riemen, dolken. */
let Groep = null;
function opdeining(m) {
  if (!m.boot) return m;
  const [[x0, y0], [x1, y1]] = m.boot.punten, c = [(x0 + x1) / 2, (y0 + y1) / 2];
  const dy = hoog(c[0]) - waterlijn, hoek = Math.atan(helling(c[0]));
  Groep = [c[0], c[1], dy, hoek];
  const uit = {};
  for (const id in m) uit[id] = { ...m[id], punten: draai(m[id].punten, c, dy, hoek) };
  for (const id in data.meer || {}) {        // wie niet roeit (beeld 4: de werp) gaat wel mee over de golven
    const v = data.meer[id];
    uit[id] = { ...v, meer: 1, Kunst: [[v.beeld, 1]], punten: draai(v.punten, c, dy, hoek) };
  }
  return uit;
}

// ---------- meten op dit moment, met dezelfde matstaf als het programma
function meter(m) {
  const rij = [];
  for (const [id, naam, dol] of MANNEN) {
    const man = m[id], riem = m['riem-' + id], d = m['dol-' + dol];
    if (!riem || man && man.meer || riem.meer) continue;   // zijn werparm meet geen roei-greep
    let greep = null, dolaf = null;
    if (man && man.hand) {
      const [[x0, y0], [x1, y1]] = man.punten, h = y1 - y0;
      const [gx, gy] = riem.punten[0], [dx, dy] = riem.punten[1];
      const hx = x0 + man.hand[0] * (x1 - x0), hy = y0 + man.hand[1] * (y1 - y0);
      const l2 = Math.max(1, (dx - gx) ** 2 + (dy - gy) ** 2);
      const t = Math.max(0, Math.min(1, ((hx - gx) * (dx - gx) + (hy - gy) * (dy - gy)) / l2));
      greep = Math.hypot(gx + t * (dx - gx) - hx, gy + t * (dy - gy) - hy) / h;
    }
    if (d) {
      const p = d.punten, cx = (p[0][0] + p[p.length - 1][0]) / 2, cy = (p[0][1] + p[p.length - 1][1]) / 2;
      dolaf = Math.hypot(riem.punten[1][0] - cx, riem.punten[1][1] - cy);
    }
    rij.push({ id, naam, greep, dolaf, droog: hoog(riem.punten[2][0]) - riem.punten[2][1] });
  }
  return rij;
}

/** Slag én deining doorrekenen: hoeveel van de tijd ligt een blad boven water?
    De deining duurt seconden, een slag tweeënhalve — beide meetellen is de eerlijke vraag. */
let steek = "", geteld = null;
function slag() {
  const bak = data.fasen[0].stukken.boot, cx = (bak.punten[0][0] + bak.punten[1][0]) / 2;
  const sleutel = [p.golf, p.golfl, p.trappen, n].join("|");
  if (sleutel === steek) return geteld;
  steek = sleutel;
  const uit = {};
  const T = 72, W = 8;                      // 72 stippen per slag, 8 plaatsen op de golf
  for (let w = 0; w < W; w++) {
    proef = cx - p.golfl * w / W;
    for (let s = 0; s < T; s++) {
      for (const x of meter(opdeining(moment(s / T)))) {
        const u = uit[x.id] || (uit[x.id] = { droog: 0, diep: 0, greep: 0, dol: 0, proef: T * W });
        if (x.droog > 0) { u.droog++; u.diep = Math.max(u.diep, x.droog); }
        if (x.greep !== null && x.greep >= GRENS) u.greep++;
        if (x.dolaf !== null && x.dolaf >= DOL) u.dol++;
      }
    }
  }
  proef = null;
  return (geteld = uit);
}

// ---------- tekenen
function kunst(s) {
  for (const [beeld, alfa] of s.Kunst) {
    if (!beeld || !alfa) continue;
    const q = plaat(`art/${beeld}.png`);
    if (!q.klaar) continue;
    pen.save(); if (alfa < 1) pen.globalAlpha = alfa;
    if (s.soort === 'riem') {
      const [g, , b] = s.punten, l = Math.hypot(b[0] - g[0], b[1] - g[1]), br = s.breed || 20;
      pen.translate(g[0], g[1]); pen.rotate(Math.atan2(b[1] - g[1], b[0] - g[0]) - Math.PI / 2);
      pen.drawImage(q.img, -br / 2, 0, br, l);
    } else {
      const [[x0, y0], [x1, y1]] = s.punten;
      pen.drawImage(q.img, x0, y0, x1 - x0, y1 - y0);
    }
    pen.restore();
  }
}
function omtrek(punten, soort, kleur, dik, stippel) {
  pen.strokeStyle = kleur; pen.lineWidth = dik || 1.4; pen.lineJoin = 'round'; pen.setLineDash(stippel || []);
  pen.beginPath();
  punten.forEach((q, i) => i ? pen.lineTo(q[0], q[1]) : pen.moveTo(q[0], q[1]));
  if (soort === 'vlak' || soort === 'beeld') pen.closePath();
  pen.stroke();
}
function spoorVan() {
  for (const [id] of MANNEN) {
    pen.beginPath(); let begun = false;
    for (let s = 0; s <= 72; s++) {
      const t = opdeining(moment(s / 72))['riem-' + id];
      if (!t) continue;
      const q = t.punten[2];
      begun ? pen.lineTo(q[0], q[1]) : (pen.moveTo(q[0], q[1]), begun = true);
    }
    if (!begun) continue;
    pen.strokeStyle = 'rgba(240,198,73,.8)'; pen.lineWidth = 1.6; pen.setLineDash([6, 5]); pen.stroke(); pen.setLineDash([]);
  }
}
function water() {
  /* De zee als één laag vóór de boot, met de romp eruit gestanst: zo loopt de waterlijn achter
     het boord langs en niet dwars door de bankers, en verdwijnen de bladen eronder in het water. */
  const q = data.fasen[0].stukken.boot, b = q && q.beeld && plaat(`art/${q.beeld}.png`);
  zpen.clearRect(0, 0, B, H);
  zpen.beginPath(); zpen.moveTo(0, hoog(0));
  for (let x = 0; x <= B; x += 10) zpen.lineTo(x, hoog(x));
  zpen.lineTo(B, H + 60); zpen.lineTo(0, H + 60); zpen.closePath();
  zpen.fillStyle = 'rgba(16,62,72,.4)'; zpen.fill();
  zpen.beginPath(); zpen.moveTo(0, hoog(0));
  for (let x = 0; x <= B; x += 10) zpen.lineTo(x, hoog(x));
  zpen.strokeStyle = 'rgba(232,244,240,.8)'; zpen.lineWidth = 2; zpen.stroke();
  if (b && b.klaar && Groep && q) {
    const [[x0, y0], [x1, y1]] = q.punten;
    zpen.save(); zpen.globalCompositeOperation = 'destination-out';
    zpen.translate(Groep[0], Groep[1] + Groep[2]); zpen.rotate(Groep[3]); zpen.translate(-Groep[0], -Groep[1]);
    zpen.drawImage(b.img, x0, y0, x1 - x0, y1 - y0);
    zpen.restore();
  }
  pen.drawImage(zee, 0, 0);
}
function teken() {
  if (!data) return;
  pen.clearRect(0, 0, B, H);
  const bg = plaat(`frame/${n}.png`);
  if (bg.klaar) pen.drawImage(bg.img, 0, 0);
  const m = opdeining(moment(fase()));
  if (data.vast.walvis) kunst({ ...data.vast.walvis, Kunst: [[data.vast.walvis.beeld, 1]] });
  /* Achtereens, zoals `bouw` ze geeft: boot, dan per man van ver naar dichtbij — bank, lijf, riem.
     Zo verdwijnt een verre roeispan achter de roeier die dichterbij zit, in plaats van ervóór. */
  const rang = id => id === 'boot' ? 0 : (data.meer && id in data.meer ? 1 : 2);
  for (const id of Object.keys(m).sort((a, b) => rang(a) - rang(b))) kunst(m[id]);
  water();
  for (const id in m) if (m[id].laag === 'Golven') kunst(m[id]);
  const r = meter(m);
  if (spoor) spoorVan();
  if (lijnen) {
    for (const id in data.lijnen) {
      const l = data.lijnen[id];                    // een beginwaarde is geen meting: die mag gestippeld staan
      omtrek(l.punten, l.soort, l.status === 'later' ? '#62b4ff' : '#67d08a', 1.2, l.status === 'later' ? [7, 6] : null);
    }
    for (const id in m) if (m[id].soort === 'riem') omtrek(m[id].punten, 'lijn', '#f0c649');
    for (const id in m) if (m[id].soort === 'beeld' && id.startsWith('dol-')) omtrek(m[id].punten, 'beeld', '#f0c649');
    for (const s of r) {
      const q = m['riem-' + s.id].punten[2];
      pen.fillStyle = s.droog > 0 ? '#ef6a5e' : '#67d08a';
      pen.beginPath(); pen.arc(q[0], q[1], 5, 0, 7); pen.fill();
    }
  }
  toon(r, slag());
}
function toon(r, u) {
  const noem = x => (x.droog ? Math.round(x.droog / x.proef * 100) : 0);
  $('meter').innerHTML = r.map(s => {
    const x = u[s.id] || { droog: 0, diep: 0, greep: 0, dol: 0, proef: 1 };
    const g = s.greep === null ? '<td class="a">—</td>'
      : `<td class="a ${x.greep ? 'fout' : 'goed'}">${(s.greep * 100).toFixed(1)}%</td>`;
    const b = x.droog ? `<td class="a fout">${noem(x)}% droog · ${x.diep.toFixed(0)} px</td>`
                      : '<td class="a goed">altijd nat</td>';
    return `<tr><td>${s.naam}</td>${g}${b}</tr>`;
  }).join('');
  const droog = r.filter(s => (u[s.id] || {}).droog), los = r.filter(s => (u[s.id] || {}).greep),
        uit = r.filter(s => (u[s.id] || {}).dol);
  const z = [];
  if (!p.golf) z.push('Deining uit: alleen de slag, dus elk blad blijft zoals het gemeten is.');
  else if (droog.length) z.push(`Bij <b>${p.golf} px</b> deining over <b>${p.golfl} px</b> golflengte, slag en golf doorgetheren, `
      + `komt het blad van `
    + `${droog.map(s => `${s.naam} (${Math.round(u[s.id].droog / u[s.id].proef * 100)}%)`).join(', ')} boven water.`);
  else z.push(`Bij <b>${p.golf} px</b> deining blijft elk blad de hele slag, op elke plek in de golf, in het water.`);
  if (los.length) z.push(`De greep zit buiten de handen van ${los.map(s => s.naam).join(', ')}.`);
  if (uit.length) z.push(`De riem ligt naast zijn dol bij ${uit.map(s => s.naam).join(', ')} — dan ligt hij niet in zijn dol.`);
  $('oordeel').innerHTML = z.join(' ');
  const kantel = p.golf ? Math.atan(p.golf / 2 * 2 * Math.PI / p.golfl) * 180 / Math.PI : 0;
  const lb = data.fasen[0].stukken.boot ? data.fasen[0].stukken.boot.punten[1][0] - data.fasen[0].stukken.boot.punten[0][0] : 0;
  $('golf-hoek').textContent = p.golf
    ? `De boot kantelt damit ${kantel.toFixed(1)}° mee, over een boot van ${lb.toFixed(0)} px: een golf van `
      + `${p.golfl} px is ${p.golfl < lb ? 'korter' : 'langer'} dan de sloep zelf.`
    : 'Geen deining: de sloep ligt plat.';
  $('status').innerHTML = `${data.naam || 'beeld ' + n} · ${p.tempo} slagen/min · waterlijn y = ${waterlijn.toFixed(0)} px`
    + ` · fase ${(fase() * 100).toFixed(0)}% (${data.fasen[deel(fase())[0]].houding})`;
}

// ---------- lus
function tik(t) {
  const dt = Math.min(.064, (t - vorige) / 1000); vorige = t;
  if (playing) { tijd += dt; if (!$('fase').matches(':active')) {
    const f = fase(); $('fase').value = Math.round(f * 1000); $('fase-waarde').textContent = `${Math.round(f * 100)}%`;
  } teken(); }
  requestAnimationFrame(tik);
}

// ---------- laden
function waterlijn_bepalen() {
  const tips = data.fasen.flatMap(f => Object.values(f.stukken)).filter(s => s.soort === 'riem')
    .map(s => s.punten[2][1]).filter(y => y < H + 400);
  return tips.length ? Math.min(...tips) - 8 : H - 60;   // net boven het hoogste blad: bij nul is elk blad nat
}
function golflijn() {
  /* Een gemeten golflijn in dit beeld is de *muur* van een brekende golf, niet de deining waar de
     sloep op stut. Die twee mogen niet door elkaar lopen: deze hoogte is daarom altijd een proef. */
  const br = Object.entries(data.lijnen || {}).filter(([id, l]) => l.status !== 'later' && id !== 'horizon');
  if (!br.length) return null;
  const y = br.flatMap(([, l]) => l.punten.map(q => q[1]));
  return { names: br.map(([id]) => id).join(', '), top: Math.min(...y) };
}
async function laal(newn) {
  n = newn; data = null; teken();
  const f = await fetch(`api/roeicyclus?n=${n}`);
  const v = await f.json();
  if (!f.ok) { $('status').textContent = `Beeld ${n}: ${v.fout}`; $('meter').innerHTML = ''; $('oordeel').textContent = ''; return; }
  data = v;
  waterlijn = waterlijn_bepalen();
  p.golf = 40; $('golf').value = p.golf; $('golf-waarde').textContent = p.golf + ' px';
  const g = golflijn();
  $('golf-maat').textContent = g
    ? `De gemeten lijnen van dit beeld (${g.names}, top op y = ${g.top.toFixed(0)}) zijn de muur van een `
      + 'brekende golf, niet de deining. Deze hoogte is daarom een proefwaarde, geen meting.'
    : 'Dit beeld heeft nog geen gemeten golflijn (de blauwe liggen er als beginwaarde). Deze hoogte is een proef.';
  data.fasen.forEach(f => Object.values(f.stukken).forEach(s => s.beeld && plaat(`art/${s.beeld}.png`)));
  for (const s of Object.values(data.meer || {})) if (s.beeld) plaat(`art/${s.beeld}.png`);
  for (const s of Object.values(data.vast)) if (s.beeld) plaat(`art/${s.beeld}.png`);
  teken();
}

// ---------- knoppen
function knop(id, om) {
  const b = $(id);
  b.addEventListener('click', () => {
    const a = b.getAttribute('aria-pressed') !== 'true';
    b.setAttribute('aria-pressed', String(a)); om(a); teken();
  });
}
function schuif(id, sleutel, eenheid) {
  const el = $(id), uit = $(id + '-waarde');
  const zet = () => { p[sleutel] = +el.value; uit.textContent = el.value + eenheid; };
  el.addEventListener('input', () => { zet(); teken(); });
  zet();                                  // de knop staat al op zijn waarde: ook in de cifers
}
for (let k = 1; k <= 7; k++) {
  const b = document.createElement('button');
  b.textContent = k;
  if (k === 5) { b.disabled = true; b.title = 'Beeld 5: de sloep ligt om, er wordt niet geroeid'; }
  b.setAttribute('aria-pressed', k === 1 ? 'true' : 'false');
  b.addEventListener('click', () => {
    [...$('beelden').children].forEach(x => x.setAttribute('aria-pressed', String(x === b)));
    laal(k);
  });
  $('beelden').append(b);
}
knop('speel', a => { playing = a; $('speel').textContent = a ? 'pauze' : 'speel'; });
knop('spoor', a => { spoor = a; });
knop('lijnen', a => { lijnen = a; });
schuif('tempo', 'tempo', '/min'); schuif('trappen', 'trappen', ''); schuif('golf', 'golf', ' px');
schuif('golf-l', 'golfl', ' px'); schuif('stroom', 'stroom', ' px/s');
$('fase').addEventListener('input', () => {
  playing = false; $('speel').setAttribute('aria-pressed', 'false'); $('speel').textContent = 'speel';
  const f = +$('fase').value / 1000;
  tijd = f * 60 / p.tempo; $('fase-waarde').textContent = `${Math.round(f * 100)}%`; teken();
});
laal(1); requestAnimationFrame(tik);
