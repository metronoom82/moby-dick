import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import path from 'node:path';
import test from 'node:test';

const root = process.cwd();
const project = readFileSync(path.join(root, 'project.godot'), 'utf8');
const mainScene = readFileSync(path.join(root, 'godot/main.tscn'), 'utf8');
const runtime = readFileSync(path.join(root, 'godot/main.gd'), 'utf8');
const gitignore = readFileSync(path.join(root, '.gitignore'), 'utf8');

function readJson(relativePath) {
  return JSON.parse(readFileSync(path.join(root, relativePath), 'utf8'));
}

test('Godot project opens the fixed-size port scene and runtime', () => {
  assert.match(project, /run\/main_scene="res:\/\/godot\/main\.tscn"/);
  assert.match(project, /viewport_width=1365/);
  assert.match(project, /viewport_height=768/);
  assert.match(mainScene, /path="res:\/\/godot\/main\.gd"/);
  assert.match(runtime, /const DEFAULT_SCENE := "new-bedford-street"/);
  assert.doesNotMatch(project, /textures\/default_filters\/texture_filter/);
  assert.match(gitignore, /^\/\.godot\/$/m);
});

test('port consumes existing scene sidecars and all their referenced artwork', () => {
  const spriteSheet = readJson('assets/ishmael-spritesheet.json');
  assert.ok(existsSync(path.join(root, 'assets', spriteSheet.file)));
  assert.ok(existsSync(path.join(root, 'assets/journal-entries.json')));

  const sceneFiles = [];
  for (const name of readdirSync(path.join(root, 'assets'))) {
    if (!name.endsWith('.json')) continue;
    const data = readJson(path.join('assets', name));
    if (!data.sceneId || !data.background?.file) continue;
    sceneFiles.push(name);
    assert.ok(existsSync(path.join(root, 'assets', data.background.file)), `${name} background`);
    for (const npc of data.npcs ?? []) {
      assert.ok(existsSync(path.join(root, 'assets', npc.sprite)), `${name} NPC sprite ${npc.id}`);
    }
    for (const object of data.objects ?? []) {
      const transitions = [object.transition, ...(object.choices ?? []).map((choice) => choice.transition)];
      for (const transition of transitions.filter(Boolean)) {
        assert.ok(
          existsSync(path.join(root, 'assets', `${transition.sceneId}.json`)),
          `${name} transition target ${transition.sceneId}`,
        );
      }
    }
  }
  assert.ok(sceneFiles.length >= 10, 'expected the existing scene collection to be present');
});

test('runtime retains the source sidecar movement, interaction, depth and journal systems', () => {
  for (const feature of [
    'walkablePolygon',
    'solidPolygon',
    'occlusionPolygon',
    'interactionRadius',
    'depthScale',
    'objectiveByState',
    'journalEntry',
    'animationLayers',
    'moby-dick-progress-v1.json',
  ]) {
    assert.ok(runtime.includes(feature), `missing port support for ${feature}`);
  }
});
