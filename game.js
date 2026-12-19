// ===== FIXED-SCREEN 2D WORLD =====
/** Runtime for JSON-authored fixed-screen scenes and their transitions. */
class HarborAdventure {
  constructor() {
    this.canvas = document.getElementById('scene-canvas');
    this.ctx = this.canvas.getContext('2d', { alpha: false });
    this.background = new Image();
    this.spriteSheet = new Image();
    this.scene = null;
    this.sprite = null;
    this.keys = new Set();
    this.mode = 'prologue';
    this.dialogueOpen = false;
    this.lastFrame = 0;
    this.assetError = null;
    this.pendingTransition = null;
    const savedProgress = this.restoreProgress();
    this.state = savedProgress.flags;
    this.journalEntryIds = savedProgress.journalEntries;
    this.journalEntries = new Map();
    this.journalOpen = false;
    this.imageCache = new Map();
    this.animationLayers = new Map();
    this.animationTime = 0;
    this.ui = this.collectUI();
    this.player = { x: 0, y: 0, facing: 'down', moving: false, running: false, pose: 0, poseClock: 0 };
    this.background.addEventListener('load', () => this.draw());
    this.bindUI();
    this.loadSceneData();
    requestAnimationFrame(time => this.animate(time));
  }

  collectUI() {
    const ids = ['prologue', 'begin-button', 'scene-heading', 'heading-kicker', 'objective', 'controls-note', 'journal-toggle', 'journal-count', 'journal-panel', 'journal-title', 'journal-intro', 'journal-list', 'close-journal', 'interaction-hint', 'dialogue', 'dialogue-kicker', 'dialogue-text', 'dialogue-choices', 'close-dialogue', 'scene-credit'];
    return Object.fromEntries(ids.map(id => [id, document.getElementById(id)]));
  }

  async loadSceneData() {
    try {
      const response = await fetch('assets/ishmael-spritesheet.json');
      if (!response.ok) throw new Error('Ishmael-spritesheetmetadata ontbreekt.');
      this.sprite = await response.json();
      const journalResponse = await fetch('assets/journal-entries.json');
      if (!journalResponse.ok) throw new Error('De gegevens voor Ishmaels logboek ontbreken.');
      const journalData = await journalResponse.json();
      this.journalEntries = new Map(journalData.entries.map(entry => [entry.id, entry]));
      this.spriteSheet.src = `assets/${this.sprite.file}`;
      this.spriteSheet.addEventListener('load', () => this.draw());
      this.renderJournal();
      this.updateJournalCount();
      // Allow direct, non-flow scene QA with ?scene=<sceneId>; never accept path separators.
      const requestedScene = new URLSearchParams(window.location.search).get('scene');
      const hasExplicitScene = /^[a-z0-9-]+$/.test(requestedScene || '');
      const initialScene = hasExplicitScene ? requestedScene : 'new-bedford-street';
      await this.loadScene(initialScene);
      if (hasExplicitScene && this.scene?.sceneId === initialScene) this.beginAdventure();
    } catch (error) {
      this.assetError = error.message;
      console.error('Could not load scene data:', error);
      this.showAssetError('De scènegegevens konden niet worden geladen.');
    }
  }

  async loadScene(sceneId, spawnId = null) {
    try {
      const response = await fetch(`assets/${sceneId}.json`, { cache: 'no-store' });
      if (!response.ok) throw new Error(`Scènebestand ontbreekt: ${sceneId}.json`);
      const nextScene = await response.json();
      const image = new Image();
      await new Promise((resolve, reject) => {
        image.onload = resolve;
        image.onerror = () => reject(new Error(`Achtergrond ontbreekt: ${nextScene.background.file}`));
        image.src = `assets/${nextScene.background.file}`;
      });
      this.scene = nextScene;
      this.background = image;
      this.animationLayers = this.loadAnimationLayers(nextScene);
      this.assetError = null;
      this.canvas.width = nextScene.background.width;
      this.canvas.height = nextScene.background.height;
      const start = (spawnId && nextScene.spawns?.[spawnId]) || nextScene.player.start;
      this.player.x = start.x;
      this.player.y = start.y;
      this.player.facing = nextScene.player.startFacing || this.player.facing;
      this.player.moving = false;
      this.player.pose = 0;
      this.player.poseClock = 0;
      this.keys.clear();
      this.ui['heading-kicker'].textContent = nextScene.heading || nextScene.title || nextScene.sceneId;
      const contextualObjective = (nextScene.objectiveByState || []).find(item => this.state[item.flag]);
      this.ui.objective.textContent = contextualObjective?.text || nextScene.objective || '';
      this.ui['scene-credit'].textContent = (nextScene.title || nextScene.sceneId).toUpperCase();
      this.ui['interaction-hint'].classList.add('hidden');
      this.draw();
    } catch (error) {
      this.assetError = error.message;
      console.error('Could not load scene:', error);
      this.showAssetError('Deze scène kon niet worden geladen.');
    }
  }

  loadAnimationLayers(scene) {
    const layers = new Map();
    for (const [id, config] of Object.entries(scene.animationLayers || {})) {
      if (!config.enabled || !config.maskFile || config.type !== 'water-shimmer') continue;
      const mask = new Image();
      mask.addEventListener('load', () => this.draw());
      mask.addEventListener('error', () => console.error(`Could not load animation mask: ${config.maskFile}`));
      mask.src = `assets/${config.maskFile}`;
      const canvas = document.createElement('canvas');
      canvas.width = scene.background.width;
      canvas.height = scene.background.height;
      layers.set(id, { config, mask, canvas });
    }
    return layers;
  }

  bindUI() {
    this.ui['begin-button'].addEventListener('click', () => this.beginAdventure());
    this.ui['close-dialogue'].addEventListener('click', () => this.closeDialogue());
    this.ui['journal-toggle'].addEventListener('click', () => this.toggleJournal());
    this.ui['close-journal'].addEventListener('click', () => this.closeJournal());
    window.addEventListener('keydown', event => {
      const key = event.key.toLowerCase();
      const choiceButtonFocused = event.target?.classList?.contains('dialogue-choice');
      if (key === 'j' && this.mode === 'play') {
        event.preventDefault();
        this.toggleJournal();
        return;
      }
      if (['arrowup', 'arrowdown', 'arrowleft', 'arrowright'].includes(key) || (key === ' ' && !choiceButtonFocused)) event.preventDefault();
      if (key === 'escape' || (key === 'enter' && !choiceButtonFocused)) {
        if (this.journalOpen) this.closeJournal();
        else if (this.dialogueOpen) this.closeDialogue();
        return;
      }
      if ((key === 'e' || key === ' ') && !event.repeat && this.mode === 'play' && !this.dialogueOpen) {
        this.interact();
        return;
      }
      if (this.mode === 'play' && !this.dialogueOpen) this.keys.add(key);
    });
    window.addEventListener('keyup', event => this.keys.delete(event.key.toLowerCase()));
    window.addEventListener('blur', () => this.keys.clear());
  }

  beginAdventure() {
    this.mode = 'play';
    this.ui.prologue.classList.add('hidden');
    this.ui['scene-heading'].classList.remove('hidden');
    this.ui['controls-note'].classList.remove('hidden');
    this.ui['journal-toggle'].classList.remove('hidden');
    this.draw();
  }

  animate(time) {
    requestAnimationFrame(next => this.animate(next));
    const delta = Math.min((time - (this.lastFrame || time)) / 1000, 0.05);
    this.lastFrame = time;
    this.animationTime += delta;
    if (this.scene && this.mode === 'play' && !this.dialogueOpen && !this.journalOpen) this.updatePlayer(delta);
    this.draw();
  }

  updatePlayer(delta) {
    const dx = Number(this.keys.has('d') || this.keys.has('arrowright')) - Number(this.keys.has('a') || this.keys.has('arrowleft'));
    const dy = Number(this.keys.has('s') || this.keys.has('arrowdown')) - Number(this.keys.has('w') || this.keys.has('arrowup'));
    this.player.moving = dx !== 0 || dy !== 0;
    this.player.running = this.keys.has('shift');
    if (this.player.moving) {
      const length = Math.hypot(dx, dy);
      const speed = this.player.running ? this.scene.player.runSpeed : this.scene.player.walkSpeed;
      const distance = speed * delta;
      const steps = Math.max(1, Math.ceil(distance / 7));
      for (let i = 0; i < steps; i++) {
        this.tryMove(dx / length * distance / steps, 0);
        this.tryMove(0, dy / length * distance / steps);
      }
      if (Math.abs(dx) > Math.abs(dy)) this.player.facing = dx < 0 ? 'left' : 'right';
      else this.player.facing = dy < 0 ? 'up' : 'down';
      this.player.poseClock += delta;
      const frameMs = this.player.running ? this.sprite?.animation.runFrameDurationMs : this.sprite?.animation.walkFrameDurationMs;
      const frameDuration = (frameMs || 150) / 1000;
      while (this.player.poseClock >= frameDuration) {
        this.player.poseClock -= frameDuration;
        this.player.pose = (this.player.pose + 1) % (this.sprite?.walkColumns.length || 6);
      }
    } else {
      this.player.pose = 0;
      this.player.poseClock = 0;
    }
    const target = this.nearbyInteraction();
    this.ui['interaction-hint'].classList.toggle('hidden', !target);
    if (target) this.ui['interaction-hint'].querySelector('span').textContent = target.prompt || `Onderzoek ${target.label}`;
  }

  tryMove(dx, dy) {
    const candidate = { x: this.player.x + dx, y: this.player.y + dy };
    const radius = this.playerRadius();
    if (!circleOnWalkableGround(candidate, radius, this.scene.ground.walkablePolygon)) return false;
    if (this.scene.props.some(prop => Array.isArray(prop.solidPolygon)
      && prop.solidPolygon.length >= 3
      && circleTouchesPolygon(candidate, radius, prop.solidPolygon))) return false;
    this.player.x = candidate.x;
    this.player.y = candidate.y;
    return true;
  }

  playerRadius() {
    const { far, near } = this.scene.player.collisionRadius;
    return far + this.depth() * (near - far);
  }

  depth(y = this.player.y) {
    const { farY, nearY } = this.scene.player.depthScale;
    return clamp((y - farY) / (nearY - farY), 0, 1);
  }

  perspectiveScale(y = this.player.y, x = this.player.x) {
    const config = this.scene.player.depthScale;
    const scaleAtY = sampleY => {
      const depth = this.depth(sampleY);
      const preserve = config.curve.preserveNearFraction;
      const breakpointScale = config.curve.preservedBreakpointScale;
      const easedFarSegment = Math.pow(depth / preserve, config.curve.farEaseExponent);
      return depth >= preserve
        ? breakpointScale + ((depth - preserve) / (1 - preserve)) * (config.nearScale - breakpointScale)
        : config.farScale + easedFarSegment * (breakpointScale - config.farScale);
    };
    let baseScale = scaleAtY(y);
    for (const zone of config.scaleZones || []) {
      if (x < zone.xMin || y < zone.yMin || y >= zone.referenceY) continue;
      const progress = clamp((x - zone.xMin) / (zone.xMax - zone.xMin), 0, 1);
      const blend = progress * progress * (3 - 2 * progress);
      baseScale += (scaleAtY(zone.referenceY) - baseScale) * blend;
    }
    const multiplier = Number.isFinite(this.scene.player.renderScaleMultiplier) ? this.scene.player.renderScaleMultiplier : 1;
    return baseScale * multiplier;
  }

  draw() {
    const ctx = this.ctx;
    ctx.clearRect(0, 0, this.canvas.width, this.canvas.height);
    if (this.assetError) {
      this.paintAssetError(this.assetError);
      return;
    }
    if (!this.scene || !this.background.complete || this.background.naturalWidth === 0) {
      ctx.fillStyle = '#273334';
      ctx.fillRect(0, 0, this.canvas.width, this.canvas.height);
      return;
    }
    ctx.imageSmoothingEnabled = false;
    ctx.drawImage(this.background, 0, 0, this.scene.background.width, this.scene.background.height);
    this.drawAnimationLayers(ctx, this.animationTime);
    if (this.mode !== 'play') return;
    const actors = this.visibleNpcs().map(npc => ({ y: npc.anchor.y, occlusionPropIds: npc.occlusionPropIds, draw: () => this.drawNpc(ctx, npc) }));
    actors.push({ y: this.player.y, draw: () => this.drawIshmael(ctx) });
    actors.sort((a, b) => a.y - b.y);
    for (const actor of actors) {
      actor.draw();
      this.drawForegroundProps(ctx, actor.y, actor.occlusionPropIds);
    }
  }

  drawAnimationLayers(ctx, timeSeconds = 0) {
    if (!this.animationLayers?.size) return;
    const width = this.scene.background.width;
    const height = this.scene.background.height;
    for (const layer of this.animationLayers.values()) {
      const { config, mask, canvas } = layer;
      if (!mask.complete || mask.naturalWidth === 0) continue;
      const bounds = config.bounds || { x: 0, y: 0, width, height };
      const layerCtx = canvas.getContext('2d');
      layerCtx.clearRect(0, 0, width, height);
      layerCtx.save();
      layerCtx.beginPath();
      layerCtx.rect(bounds.x, bounds.y, bounds.width, bounds.height);
      layerCtx.clip();

      // Low-contrast, short wavelets drift slowly over the sea; the alpha matte keeps
      // the horizon, mast, rigging, and cross-trees from moving with them.
      const phase = timeSeconds * (config.speed || 0.22);
      const drift = phase * (config.driftPxPerSecond || 5.5);
      const rowGap = config.rowGapPx || 22;
      const segmentGap = config.segmentGapPx || 93;
      for (let row = 0, y = bounds.y + 12; y < bounds.y + bounds.height - 4; row++, y += rowGap) {
        for (let segment = -2; segment < Math.ceil(bounds.width / segmentGap) + 2; segment++) {
          const rawX = segment * segmentGap - drift + 2 * segmentGap;
          const x = ((rawX % (bounds.width + 2 * segmentGap)) + bounds.width + 2 * segmentGap) % (bounds.width + 2 * segmentGap) - segmentGap;
          const seed = (row * 37 + segment * 19 + 10000) % 47;
          const length = 20 + seed * 1.05;
          const waveY = y + Math.sin((x + phase * 9) / 64 + row) * 1.25;
          layerCtx.beginPath();
          layerCtx.moveTo(x, waveY);
          layerCtx.quadraticCurveTo(x + length * 0.48, waveY - 1.4, x + length, waveY + 0.3);
          layerCtx.strokeStyle = row % 3 === 0 ? 'rgba(213,231,227,0.065)' : 'rgba(164,197,197,0.045)';
          layerCtx.lineWidth = row % 4 === 0 ? 1.4 : 1;
          layerCtx.stroke();
        }
      }
      layerCtx.restore();
      layerCtx.save();
      layerCtx.globalCompositeOperation = 'destination-in';
      layerCtx.drawImage(mask, 0, 0, width, height);
      layerCtx.restore();
      ctx.drawImage(canvas, 0, 0, width, height);
    }
  }

  drawIshmael(ctx) {
    if (!this.sprite || !this.spriteSheet.complete || this.spriteSheet.naturalWidth === 0) return;
    const row = this.sprite.directionsByRow.indexOf(this.player.facing);
    const column = this.player.moving ? this.sprite.walkColumns[this.player.pose] : this.sprite.idleColumn;
    const { width: frameWidth, height: frameHeight } = this.sprite.frameSize;
    const sourceX = column * frameWidth;
    const sourceY = row * frameHeight;
    const scale = this.perspectiveScale();
    const anchor = { x: this.sprite.frameAnchor.x, y: this.sprite.footAnchorYByFrame?.[row]?.[column] ?? this.sprite.frameAnchor.y };
    ctx.save();
    ctx.imageSmoothingEnabled = false;
    ctx.fillStyle = 'rgba(14,19,19,.35)';
    ctx.beginPath();
    ctx.ellipse(this.player.x, this.player.y - 2 * scale, 14 * scale, 3 * scale, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.drawImage(this.spriteSheet, sourceX, sourceY, frameWidth, frameHeight, this.player.x - anchor.x * scale, this.player.y - anchor.y * scale, frameWidth * scale, frameHeight * scale);
    ctx.restore();
  }

  visibleNpcs() {
    return (this.scene.npcs || []).filter(npc => npc.visibleWhen === 'always' || this.state[npc.visibleWhen]);
  }

  drawNpc(ctx, npc) {
    const image = this.getImage(npc.sprite);
    if (!image.complete || image.naturalWidth === 0) return;
    const height = npc.heightPx || 160;
    const width = height * image.naturalWidth / image.naturalHeight;
    ctx.save();
    ctx.imageSmoothingEnabled = false;
    ctx.drawImage(image, npc.anchor.x - width / 2, npc.anchor.y - height, width, height);
    ctx.restore();
  }

  getImage(file) {
    if (!this.imageCache.has(file)) {
      const image = new Image();
      image.src = `assets/${file}`;
      image.addEventListener('load', () => this.draw());
      image.addEventListener('error', () => console.error(`Could not load NPC image: ${file}`));
      this.imageCache.set(file, image);
    }
    return this.imageCache.get(file);
  }

  drawForegroundProps(ctx, actorY, explicitPropIds = null) {
    for (const prop of this.scene.props) {
      const shouldOcclude = Array.isArray(explicitPropIds) ? explicitPropIds.includes(prop.id) : actorY < prop.depthY;
      if (!shouldOcclude) continue;
      ctx.save();
      ctx.beginPath();
      prop.occlusionPolygon.forEach((point, index) => index ? ctx.lineTo(point.x, point.y) : ctx.moveTo(point.x, point.y));
      ctx.closePath();
      ctx.clip();
      ctx.drawImage(this.background, 0, 0, this.scene.background.width, this.scene.background.height);
      ctx.restore();
    }
  }

  isObjectAvailable(object) {
    if (object.availableWhen && !this.state[object.availableWhen]) return false;
    if (object.unavailableWhen && this.state[object.unavailableWhen]) return false;
    return true;
  }

  nearbyInteraction() {
    if (!this.scene) return null;
    return this.scene.objects
      .map((object, index) => ({
        object,
        index,
        distance: Math.hypot(this.player.x - object.anchor.x, this.player.y - object.anchor.y),
      }))
      .filter(({ object, distance }) => (object.dialogue || object.transition || object.action || object.choices?.length)
        && this.isObjectAvailable(object)
        && distance <= object.interactionRadius)
      .sort((a, b) => a.distance - b.distance || a.index - b.index)[0]?.object || null;
  }

  interact() {
    const object = this.nearbyInteraction();
    if (!object) return;
    this.ui['interaction-hint'].classList.add('hidden');
    if (object.action === 'queequeg-arrives') this.state.queequegArrived = true;
    if (object.setFlag) this.state[object.setFlag] = true;
    if (object.journalEntry) this.addJournalEntry(object.journalEntry);
    this.saveProgress();
    this.pendingTransition = object.transition || null;
    if (!object.dialogue && this.pendingTransition) {
      this.closeDialogue();
      return;
    }
    this.dialogueOpen = true;
    this.ui['dialogue-kicker'].textContent = object.dialogueKicker || object.label;
    this.ui['dialogue-text'].textContent = object.dialogue || '';
    this.populateDialogueChoices(object.choices || []);
    this.ui.dialogue.classList.remove('hidden');
    this.draw();
  }

  populateDialogueChoices(choices) {
    const container = this.ui['dialogue-choices'];
    container.replaceChildren();
    container.classList.toggle('hidden', choices.length === 0);
    for (const choice of choices) {
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'dialogue-choice';
      button.textContent = choice.label;
      button.addEventListener('click', () => this.chooseDialogueOption(choice));
      container.appendChild(button);
    }
  }

  chooseDialogueOption(choice) {
    if (choice.availableWhen && !this.state[choice.availableWhen]) {
      this.ui['dialogue-text'].textContent = choice.lockedResponse || 'Ik weet nog niet genoeg om dit schip te kiezen.';
      return;
    }
    if (choice.setFlag) this.state[choice.setFlag] = true;
    if (choice.journalEntry) this.addJournalEntry(choice.journalEntry);
    this.saveProgress();
    this.ui['dialogue-text'].textContent = choice.response || '';
    this.pendingTransition = choice.transition || null;
    if (choice.transition) this.populateDialogueChoices([]);
  }

  closeDialogue() {
    this.dialogueOpen = false;
    this.ui.dialogue.classList.add('hidden');
    this.populateDialogueChoices([]);
    const transition = this.pendingTransition;
    this.pendingTransition = null;
    if (transition) this.loadScene(transition.sceneId, transition.spawnId);
    this.draw();
  }

  restoreProgress() {
    try {
      const saved = JSON.parse(window.localStorage.getItem('the-pequod-progress-v1') || '{}');
      return {
        flags: saved.flags && typeof saved.flags === 'object' ? saved.flags : {},
        journalEntries: Array.isArray(saved.journalEntries) ? [...new Set(saved.journalEntries)] : [],
      };
    } catch {
      return { flags: {}, journalEntries: [] };
    }
  }

  saveProgress() {
    try {
      window.localStorage.setItem('the-pequod-progress-v1', JSON.stringify({
        flags: this.state,
        journalEntries: this.journalEntryIds,
      }));
    } catch {
      // The game remains playable if browser storage is disabled or full.
    }
  }

  addJournalEntry(entryId) {
    this.journalEntryIds ||= [];
    if (!entryId || this.journalEntryIds.includes(entryId)) return;
    this.journalEntryIds.push(entryId);
    this.saveProgress();
    this.renderJournal();
    this.updateJournalCount();
  }

  renderJournal() {
    const list = this.ui['journal-list'];
    if (!list) return;
    list.replaceChildren();
    const entries = this.journalEntryIds.map(id => this.journalEntries.get(id)).filter(Boolean);
    if (!entries.length) {
      const empty = document.createElement('p');
      empty.className = 'journal-empty';
      empty.textContent = 'Mijn notities zijn nog leeg. Wat ik opmerk, kan ik hier bewaren.';
      list.appendChild(empty);
      return;
    }
    for (const entry of entries) {
      const article = document.createElement('article');
      article.className = 'journal-entry';
      const category = document.createElement('p');
      category.className = 'journal-entry-meta';
      category.textContent = entry.category;
      const title = document.createElement('h3');
      title.textContent = entry.title;
      const summary = document.createElement('p');
      summary.textContent = entry.summary;
      article.append(category, title, summary);
      list.appendChild(article);
    }
  }

  updateJournalCount() {
    if (this.ui['journal-count']) this.ui['journal-count'].textContent = String(this.journalEntryIds.length);
  }

  toggleJournal() {
    if (this.mode !== 'play') return;
    this.journalOpen = !this.journalOpen;
    this.ui['journal-panel'].classList.toggle('hidden', !this.journalOpen);
    this.ui['journal-toggle'].setAttribute('aria-expanded', String(this.journalOpen));
    this.keys.clear();
    if (this.journalOpen) {
      this.renderJournal();
      this.ui['close-journal'].focus();
    } else {
      this.ui['journal-toggle'].focus();
    }
    this.draw();
  }

  closeJournal() {
    if (!this.journalOpen) return;
    this.journalOpen = false;
    this.ui['journal-panel'].classList.add('hidden');
    this.ui['journal-toggle'].setAttribute('aria-expanded', 'false');
    this.keys.clear();
    this.ui['journal-toggle'].focus();
    this.draw();
  }

  showAssetError(message) {
    this.assetError = message;
    this.paintAssetError(message);
  }

  paintAssetError(message) {
    const ctx = this.ctx;
    ctx.fillStyle = '#1d2523';
    ctx.fillRect(0, 0, this.canvas.width, this.canvas.height);
    ctx.fillStyle = '#e6ddc8';
    ctx.font = '24px Georgia';
    ctx.fillText(message, 48, 72);
    ctx.font = '18px monospace';
    ctx.fillText('Controleer de scene-JSON en bijbehorende assets in assets/.', 48, 104);
  }
}

function pointInPolygon(point, polygon) {
  let inside = false;
  for (let i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
    const a = polygon[i]; const b = polygon[j];
    const crosses = ((a.y > point.y) !== (b.y > point.y)) && (point.x < (b.x - a.x) * (point.y - a.y) / (b.y - a.y) + a.x);
    if (crosses) inside = !inside;
  }
  return inside;
}

function pointSegmentDistance(point, a, b) {
  const dx = b.x - a.x; const dy = b.y - a.y;
  const lengthSquared = dx * dx + dy * dy;
  const t = lengthSquared ? clamp(((point.x - a.x) * dx + (point.y - a.y) * dy) / lengthSquared, 0, 1) : 0;
  return Math.hypot(point.x - (a.x + t * dx), point.y - (a.y + t * dy));
}

function circleTouchesPolygon(center, radius, polygon) {
  if (pointInPolygon(center, polygon)) return true;
  return polygon.some((point, i) => pointSegmentDistance(center, point, polygon[(i + 1) % polygon.length]) < radius);
}

function circleOnWalkableGround(center, radius, polygon) {
  if (!pointInPolygon(center, polygon)) return false;
  return polygon.every((point, i) => pointSegmentDistance(center, point, polygon[(i + 1) % polygon.length]) >= radius);
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(max, value));
}

function startGame() {
  try {
    return new HarborAdventure();
  } catch (error) {
    console.error('Pequod opening scene failed:', error);
    return null;
  }
}

window.pequodGame = startGame();
