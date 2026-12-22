import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const root = new URL('../', import.meta.url);
const read = path => readFileSync(new URL(path, root));
const layout = JSON.parse(read('previews/whaleboat-svga-rebuild-geometry-v01.json'));
const plan = read('previews/whaleboat-svga-rebuild-plan-v01.md').toString();

test('SVGA 2D pre-art layout preserves measured source facts and labels proposed placements as assumptions', () => {
  const source = read('previews/whaleboat-concept-close.png');
  const hash = createHash('sha256').update(source).digest('hex');
  assert.equal(layout.source.source_sha256, hash);
  assert.deepEqual(layout.target.canvas_px, [1376, 768]);
  assert.equal(layout.target.runtime, 'Godot 2D Node2D with real-time hunt behavior');
  assert.match(layout.target.art_direction, /SVGA/);
  assert.equal(layout.target.camera, 'true Ishmael POV, aft looking toward bow');
  assert.deepEqual(layout.target.visible_full_body_roster_at_opening, ['queequeg', 'unnamed_1', 'unnamed_2', 'unnamed_3']);
  assert.equal(layout.proposed_actor_envelopes.starbuck_opening_full_body, false);
  assert.equal(layout.proposed_actor_envelopes.ishmael_opening_full_body, false);

  const [portA, portB] = layout.derived_hull_inside_edges.port_line_px;
  const [starboardA, starboardB] = layout.derived_hull_inside_edges.starboard_line_px;
  const portXAt = y => portA[0] + (y - portA[1]) * (portB[0] - portA[0]) / (portB[1] - portA[1]);
  const starboardXAt = y => starboardA[0] + (y - starboardA[1]) * (starboardB[0] - starboardA[0]) / (starboardB[1] - starboardA[1]);
  for (const station of layout.proposed_thwart_stations) {
    assert.match(station.status, /ASSUMED station depth; span DERIVED/);
    assert.equal((station.top_face_y_bounds_px[0] + station.top_face_y_bounds_px[1]) / 2, station.center_y_px);
    const xMin = Math.round(portXAt(station.center_y_px));
    const xMax = Math.round(starboardXAt(station.center_y_px));
    assert.deepEqual(station.inside_x_span_px, [xMin, xMax]);
    assert.equal(station.span_px, xMax - xMin);
  }

  const reference = layout.proposed_actor_envelopes.height_reference_px;
  const nearest = layout.proposed_thwart_stations.at(-1).span_px;
  for (const actor of layout.proposed_actor_envelopes.actors) {
    const station = layout.proposed_thwart_stations.find(item => item.station_id === actor.station_id);
    assert.ok(station, `${actor.actor} maps to a proposed seat station`);
    assert.match(actor.status, /ASSUMED visual anchor\/height/);
    assert.equal(actor.visible_height_px, Math.round(reference * station.span_px / nearest));
  }
  assert.equal(layout.art_gate.image_generation_allowed, true);
  assert.equal(layout.art_gate.allowed_generation_scope, 'isolated, separate character pose candidates facing Ishmael; do not generate another full boat composition');
  assert.equal(layout.art_gate.boat_plate_generation_allowed, false);
  assert.equal(layout.art_gate.controlled_2d_editing_allowed, true);
  assert.equal(layout.art_gate.runtime_integration_allowed, false);
  assert.equal(layout.art_gate.status, 'geometry_locked; fit_basis_user_accepted; faces_toward_camera_confirmed; four_pose_candidates_selected; runtime_blocked');
  assert.deepEqual(layout.art_gate.front_facing_pose_candidates_selected, ['queequeg', 'unnamed_1', 'unnamed_2', 'unnamed_3']);
  assert.equal(layout.art_gate.front_facing_pose_candidate_missing, null);
  assert.match(layout.target.crew_facing_direction, /USER CONFIRMED/);
  assert.match(layout.status, /geometry_locked_by_user/);
  assert.match(plan, /GEOMETRY_LOCKED_BY_USER/);
  assert.match(plan, /260 px near-actor height reference/);
  assert.match(plan, /Do not alter hunt behavior, canon, or routes/);
});
