# Scene preproduction sheet

Fill this in **before commissioning or generating background art**. Use one copy per new/reworked scene. This is a gameplay-layout contract, not a post-art collision retrofit. Keep the scope proportionate, but do not omit hotspots, walkable routes, or collision.

## 1. Story and route

- **Scene ID / title:**
- **Beat and player goal:**
- **Previous scene / entry spawn:**
- **Next scene / exit condition:**
- **Existing systems and characters only:**

## 2. Canvas and actor scale

- **Canvas / camera:** (project default: fixed 1365 × 768)
- **Player start and facing:**
- **Player visible-height reference / collision radius:**
- **NPC foot anchors and visible heights:**
- **Pixel contract:** use integer background-pixel coordinates on the exact 1365 × 768 canvas for every final anchor, radius, polygon vertex, and bound. Mark each value **measured**, **derived**, or **assumed**; keep assumptions explicit during preproduction and resolve them to checked pixel coordinates before calling the layout final.

## 3. Hotspots and approach space — decide before art

For every approved interaction, specify:

| ID / function | Anchor | Shape and radius | Required state | Safe stand zone | Walk route to stand zone |
|---|---:|---|---|---|---|
| | | | | | |

- Keep the hotspot distinct from the visible object bounds.
- Confirm the standing point is on the walkable surface and the player collision circle can reach it.
- Note overlaps with other hotspots and which interaction should win; runtime selection should be deterministic.
- Do not add an interaction, exit, prop, or narrative beat just to fill space.

## 4. Walkable layout and collision — decide before art

Sketch a coordinate-space plan or overlay and record:

- **Walkable polygon(s):** list vertices, boundaries, and intended width of each route.
- **Required paths:** entry to each hotspot/exit, and around blockers where relevant.
- **Solid floor footprints:** one polygon per obstacle, limited to the floor area that blocks the actor. Do not use a whole painted silhouette as a collider by default.
- **Clearance:** test with the player's depth-scaled collision radius, not only a point-sized center.
- **Foreground occlusion:** separate masks and depth rules from solid collision.
- **Actor/object scale references:** anchors, relevant bounds, and visible height comparisons.

| Object | Planned visible silhouette | Solid floor footprint | Occlusion mask / depth | Status and evidence |
|---|---|---|---|---|
| | | | | |

## 5. Pre-art checks and art brief

Before image generation:

- Verify the player start and every spawn have a clear floor position.
- Do a coarse grid/connectivity check from each start to every required exit and hotspot stand zone, using the actor radius and planned collision.
- Inspect a plan overlay on the blank 1365 × 768 canvas; label uncertainty rather than implying precision.
- Turn the plan into a short image brief: focal point, perspective, empty walk lanes, exact placement of approved scenery, and exclusions. Background art contains no character sprites or unapproved interactables.

After generation:

- Compare the candidate to the pre-art plan at native 1:1 canvas resolution with a coordinate overlay. Measure landmark offsets in pixels; re-prompt/regenerate or precisely edit the art when a key landmark or walk lane contradicts the plan. Do not call the result pixel-perfect based on a resized preview or an unverified generated image.
- If a deliberate design change is approved, record what changed and why; then update the art brief, all dependent geometry, and the overlay together.
- Never silently move or broaden collision/hotspots simply to fit an art mismatch.
- Only copy the candidate into `assets/` once the comparison passes; then run scene validation, topology/reachability checks, and a browser playtest where available.

## 6. Decision record

- **Accepted plan version/date:**
- **Unresolved assumptions:**
- **Plan changes after art review:**
- **Validation and playtest results:**
