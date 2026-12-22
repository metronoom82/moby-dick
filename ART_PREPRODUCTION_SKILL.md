# Mandatory Art Preproduction Skill

**Status: standing project rule.** Use this workflow before making, commissioning, generating, revising, or integrating visual art anywhere in this project: the main game, scene rebuilds, staging/look-dev previews, graybox companion views, and experimental candidates. A preview or concept label is not an exemption. Keep this skill and `AGENTS.md` as durable project instructions; do not silently skip or relax the gates. Only the user can explicitly approve an exception, and any exception must remain labeled non-production.

## Core rule

**Measure and plan first; make art second.** Do not use newly generated art as the source of truth for gameplay geometry. Inspect and measure approved source assets, project specifications, and the current game/graybox before writing an art prompt. If the required geometry or reference is missing, stop at a documented plan and identify the missing evidence rather than guessing and generating.

## Required sequence

### 1. Establish scope and authority

- Read `AGENTS.md`, this skill, `SCENE_LAYOUT_AGENT_PROMPT.md`, and the applicable scene/gameplay documents before art work.
- Inspect the current route, scene data, relevant neighboring scenes, approved references, source assets, and existing preview/processes before editing or starting a replacement.
- Record what must remain unchanged: canon, camera decision, gameplay, scene transitions, style, asset source, and user-approved exclusions. Do not turn an art task into an unrequested gameplay or story change.
- Distinguish an approved reference, a graybox, a selected concept candidate, an experimental derivative, and production art. Selection or prior generation is not production approval.

### 2. Define the view and measurement basis

- Fix the intended camera/viewpoint, direction, projection, canvas or viewport, aspect ratio, and coordinate convention before measuring placements.
- Measure from the highest-authority usable source: explicit approved project specification or approved, calibrated graybox/source asset. Preserve the source path, dimensions, version/hash when useful, coordinate origin, and overlay.
- Label every value **MEASURED**, **DERIVED**, or **ASSUMED** and give its evidence. Keep pixel measurements separate from world units; image pixels do not establish meters, physical dimensions, or human scale without calibration.
- For 2D, record native-canvas landmarks, station/prop/actor anchors, visible bounds, and appropriate masks. For 3D, record boat/world-local axes, dimensions, camera calibration, and projections. Use the representation appropriate to the scene; do not force a 3D reconstruction for a simple 2D task.
- Record uncertainty. Soft, occluded, antialiased, or perspective-distorted boundaries are ranges or uncertain traces, not exact facts. If the scale, camera, or critical landmarks cannot be resolved, mark the plan blocked and do not fabricate precise placements.

### 3. Complete the geometry contract before art

For gameplay-connected environments, explicitly map the following separately wherever they apply:

- walkable/usable surface and required routes;
- stations, seats, anchor points, actor footprints, scale references, and approach/clearance envelopes;
- visible object/character bounds;
- solid collision footprints;
- interaction/hotspot bounds and safe approach points;
- foreground occlusion masks and depth/layer order;
- relevant motion/sweep envelopes (for example, oars, hands, doors, or tools);
- spawns, exits, and transition interfaces.

For a non-interactive illustration or isolated character asset, keep the contract proportionate, but still record the target view, frame, pose/silhouette bounds, scale/registration reference, exclusions, and uncertainty. Do not invent gameplay geometry that the art does not need.

Use `SCENE_PREPRODUCTION_TEMPLATE.md` for fixed 2D scenes, or an equally explicit plan for other asset types. **Current whaleboat target:** a real-time 2D game in the established SVGA-style art direction; no 3D production assets. Treat old 3D graybox meshes and world-unit assumptions as historical technical references, not as the art scale or composition authority. For the whaleboat, use this order: approved 2D view/layout → measured source-pixel geometry and separate visual/collision/interaction/occlusion contracts → placeholder staging and visual review → only after the applicable review gate, production 2D art. Existing user decisions remain binding: true Ishmael POV for both requested views, Starbuck behind the camera in the forward view, five separate crew assets with no extra visible full body in that opening view, unchanged hunt behavior/routes, and preserving both concepts.

### 4. Review the pre-art plan

- Render a coordinate/landmark overlay at native resolution on the relevant source or blank canvas. For 3D, use a labeled blockout/measurement view and document how it corresponds to the game camera.
- Check station/anchor mapping, perspective and relative scale, reachable/clear space, collision, motion envelopes, and occlusion independently. Tests are useful but do not replace visual inspection.
- Resolve the assumptions that could materially change the art. Obtain user approval for composition, camera, canon, or production-direction decisions that are not already approved.
- Do not write or submit the image-generation prompt until the required plan has passed its review gate. The prompt must derive from the approved plan and include the required placements, exclusions, view, and style without treating uncertain dimensions as facts.

### 5. Generate, compare, and only then promote

- Keep generated results as separate, versioned candidates. Record the prompt/brief, reference roles, native dimensions, status, known defects, and unresolved uncertainties. Never silently overwrite a prior candidate or approved source.
- Compare at native 1:1 resolution with the coordinate overlay. Measure landmark offsets against the pre-art contract; resized previews and automated tests alone cannot establish pixel-perfect alignment.
- If art conflicts with the contract, correct/regenerate the art or explicitly revise the approved plan and every dependent map/mask together. Never silently move collision, interaction, or camera geometry just to accommodate a bad image.
- Promote into production/runtime only after the measured comparison, required visual review, relevant geometry/gameplay checks, and user approval. Keep concept art and experimental cutouts out of production paths until then.

## Stop conditions

Stop before art generation when the camera/projection, reference scale, critical measurements, mask boundaries, or approval authority is unclear. Produce a short blocked-plan note naming the missing evidence and the next decision needed. Do not replace a blocked gate with repeated visual guessing, arbitrary scaling, or a green test result.

## Required report

At the end of each art-preproduction task, state: plan/source used; measured, derived, and assumed values; what remains uncertain; whether art generation was allowed or blocked; files changed; visual review performed; and tests run. A passing test is not visual or production approval.
