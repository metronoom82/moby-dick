# Next-batch plan — crew rowing pose candidates

**Status:** pose/oar art bases accepted; requested bulk items 1–4 and conditional style QA are completed in `review-batch-v02/`. Tests pass. Production/runtime integration remains unapproved.

## Purpose
Complete one consolidated, reviewable pose-candidate pass for all four forward crew without changing the locked station geometry, boat composition, gameplay, collision, routes, canon, or runtime.

## User-approved basis
- Fixed close framing, four stations, and actor heights/anchors remain locked.
- All four characters face aft toward Ishmael/camera in the opening pose.
- Oar-side assignment and the estimated pivot/sweep proposal are approved only as visual staging guides.
- The isolated rower-02 three-pose loop (catch, drive, finish, then recovery returning to catch) is an accepted basis.
- Queequeg and unnamed rower 03 pose direction is accepted as a useful candidate direction. The user later accepted the all-crew batch, including unnamed rower 01's revised v03 drive/finish candidates, as a basis.

## Batch checklist (executed)
1. Generated stronger unnamed-rower-01 drive and finish candidates, preserving its selected appearance and keeping the oar separate. Recovery returns to its catch frame.
2. Assembled selected catch, drive, and finish candidates for Queequeg and unnamed rowers 01/02/03. Phase names are descriptive only; no timing or motion-capture claim is made.
3. Keyed candidate backgrounds, trimmed transparent bounds, and created `all-crew-pose-cycles-v01-review.png` with four actor rows and four phase columns. Each row uses its locked visible height and common bottom-center baseline; recovery deliberately reuses catch.
4. Documented per-actor candidate/uncertainty status in `QA-v13.md`; the user accepted the full board as an art-only basis.
5. JSON validation, image-size inspection, focused layout test, and whitespace/diff checks passed. The larger curation/mask/phase-selector batch is recorded in `QA-v15.md`.

## Current review package and boundary
- The four-crew pose board and separate phase-specific oar/hand registration study were accepted as **art-only bases**. The subsequent curated batch, split mask candidates, and phase-selector page are at `review-batch-v02/`; conditional style QA follows the user's selected recent-design line, with no zombies or ultra-realistic shift.
- The user visually reviewed the v02 phase selector/mask presentation and said it looks good. Treat the curated package as an accepted **art-only review basis**; this is not final production-art approval. Mask boundaries remain screen-space estimates for visual review only.
- Runtime animation, timing, collision, or gameplay remains blocked. Any code-facing integration requires separate explicit approval.
