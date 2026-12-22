import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';

const root = new URL('../', import.meta.url);
const read = path => readFileSync(new URL(path, root));
const plan = JSON.parse(read('previews/whaleboat-staging-redesign/geometry-plan-v01.json'));
const measurements = JSON.parse(read('previews/whaleboat-staging-redesign/geometry-measurements-v02.json'));
const legacyLayout = JSON.parse(read('previews/whaleboat-staging-redesign/layout.json'));
const html = read('tools/whaleboat-art-viewer/staging-geometry-plan.html').toString();
const js = read('tools/whaleboat-art-viewer/staging-geometry-plan-preview.js').toString();
const viteConfig = read('tools/whaleboat-art-viewer/svga2d-preview.vite.config.js').toString();

function pngInfo(path) {
  const bytes = read(path);
  assert.equal(bytes.subarray(0, 8).toString('hex'), '89504e470d0a1a0a');
  return [bytes.readUInt32BE(16), bytes.readUInt32BE(20)];
}

test('geometry-first plan records only source-supported mapping and blocks speculative character art', () => {
  assert.equal(plan.status, 'planning_only_no_character_placement_approved');
  assert.deepEqual(pngInfo(plan.reference.boat_plate), [1376, 768]);
  assert.equal(plan.reference.physical_scale, null, 'source plate has no physical calibration');
  assert.equal(plan.reference.camera_intrinsics, null);
  assert.equal(plan.reference.camera_extrinsics, null);
  assert.match(plan.screen_measurements.status, /fresh manual raster remeasurement/);
  assert.equal(plan.screen_measurements.measurement_revision, measurements.revision);
  assert.equal(plan.screen_measurements.source_sha256, measurements.source.sha256);
  assert.equal(measurements.status, 'fresh_raster_survey_manual_edge_trace_not_physical_calibration');
  assert.equal(measurements.source.sha256, '4187adc37806fec6e9d4a88c6dbc260a7365a722aa489213c3b27c82df9c1cc6');
  assert.equal(plan.screen_measurements.row_thwart_landmarks.length, 4);
  assert.deepEqual(plan.screen_measurements.row_thwart_landmarks.map(item => item.center_y_px), [236, 292, 378, 492]);
  assert.deepEqual(plan.screen_measurements.row_thwart_landmarks.map(item => item.span_px), [308, 442, 672, 928]);
  assert.deepEqual(measurements.thwarts.map(item => item.horizontal_span_px), [308, 442, 672, 928]);
  assert.equal(measurements.limits.physical_units, null);
  assert.equal(measurements.limits.camera_intrinsics, null);
  assert.equal(measurements.limits.camera_extrinsics, null);
  assert.equal(measurements.gunwale_and_hull_profiles.edge_uncertainty_px, 5);
  assert.deepEqual(measurements.aft_steering.visible_pivot_center_px, [688, 612]);

  const centerline = plan.screen_measurements.centerline_x_px;
  const stations = plan.screen_measurements.row_thwart_landmarks;
  for (const station of stations) {
    assert.equal(station.x_max_px - station.x_min_px, station.span_px, `${station.station_id} span derives from endpoints`);
    const midpoint = (station.x_min_px + station.x_max_px) / 2;
    assert.ok(Math.abs(midpoint - centerline) <= 0.5, `${station.station_id} aligns with the raster centerline`);
    for (const [u, expectedX] of [[-1, station.x_min_px], [0, centerline], [1, station.x_max_px]]) {
      const halfSpan = station.span_px / 2;
      const projectedX = centerline + u * halfSpan;
      assert.ok(Math.abs(projectedX - expectedX) <= 0.5, `${station.station_id} transverse coordinate round-trip for u=${u}`);
    }
  }
  assert.deepEqual(plan.perspective_mapping.measured_beam_span_px, [928, 672, 442, 308]);
  assert.deepEqual(plan.perspective_mapping.relative_beam_scale_if_constant_world_beam, [1, 0.724, 0.476, 0.332]);
  assert.equal(plan.perspective_mapping.camera_solve_status, 'blocked_missing_camera_and_world_scale');
  assert.equal(plan.coordinate_contract.longitudinal_v.physical_distance, null);
  assert.match(plan.coordinate_contract.longitudinal_v.screen_projection, /do not linearly interpolate into meters/);
  assert.equal(plan.screen_measurements.aft_steering_contact_px.status, 'remeasured visible tiller/pivot point only; not Starbuck seat or reach');

  assert.equal(plan.logical_crew_assignment.length, 6);
  assert.ok(plan.logical_crew_assignment.every(actor => actor.transverse_u === null), 'no character x-position is approved');
  assert.ok(plan.logical_crew_assignment.every(actor => actor.pose_status !== 'approved'), 'no candidate pose is silently accepted');
  assert.equal(plan.camera_decision.selected_option, 'true_player_pov');
  assert.equal(plan.viewpoint_conflict.decision_status, 'resolved_by_user_true_player_pov');
  assert.equal(plan.visibility_contract.full_body_sprites_visible, 4);
  assert.equal(plan.visibility_contract.starbuck, 'behind_camera; full body must not be composited ahead of the player camera');
  assert.equal(plan.render_occlusion_contract.status, 'not built; required before character art approval');
  assert.equal(plan.collision_contract.status, 'not built; sizes intentionally unset');
  assert.equal(plan.asset_generation_gate.new_boat_or_character_art_allowed, false);
  assert.equal(legacyLayout.layout_status, 'legacy_visual_scale_experiment_not_geometry_approved');
  assert.match(legacyLayout.superseded_by, /geometry-plan-v01\.json$/);

  assert.match(html, /geen fysieke schaal of karakterplaatsing goedgekeurd/);
  assert.match(html, /maximaal vier volledige crewfiguren zichtbaar/);
  assert.match(html, /metermaat/);
  assert.match(html, /Nieuwe rastermeting · v02/);
  assert.match(js, /geometry-measurements\.json/);
  assert.match(js, /top_face_polygon_px/);
  assert.match(js, /outer_\$\{side\}_gunwale_px/);
  assert.doesNotMatch(js, /assetForCrew|staging-redesign-preview\.js/);
  assert.match(viteConfig, /geometry-measurements\.json/);
  assert.match(viteConfig, /Location', '\/staging-geometry-plan\.html/);
});
