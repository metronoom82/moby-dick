# Pose-cycle expansion prompts — v06 (non-production)

**Shared constraints:** make one isolated full-body character per image; preserve the referenced selected appearance/costume and front-facing direction toward Ishmael/camera. Invisible thwart only (draw no seat). No oar, boat, prop, shadow, duplicate person, text, crop, checkerboard, or gradient. Use flat magenta for local alpha key. Keep a separate oar asset. These are pose candidates only; preserve the locked anchor and visible actor height during review/compositing. Do not alter gameplay, collision, routes, canon, or runtime files.

The user accepted the rower-02 three-unique-pose loop as a usable basis: catch (forward reach), drive (hands drawn to sternum), finish (hands low), recovery returns to catch. Reuse this same conceptual pattern for the remaining selected crew; do not interpret phase names as timing or measurements.

## Queequeg

Reference: `queequeg-rowing-front-v01-alpha.png`.

Generate separate v01 candidate frames for:
- **Catch:** seated, slight forward lean; both arms reaching forward at chest/shoulder height; hands together around an absent handle.
- **Drive:** seated, slight braced backward lean; elbows distinctly bent and pulled in; hands together at sternum height.
- **Finish:** seated upright/slight backward lean; elbows back; joined hands lowered to belt/lap height.
- **Recovery:** return to the catch pose as a loop endpoint; initially reuse the catch cutout rather than invent unsupported timing.

## Unnamed rower 01

Reference: `unnamed-rower-01-rowing-front-v01-alpha.png`.

Use the same four-phase silhouette descriptions as Queequeg, preserving rower 01's selected face, costume, and proportions. Recovery may reuse catch as the loop endpoint.

## Unnamed rower 03

Reference: `unnamed-rower-03-rowing-front-v01-alpha.png`.

Use the same four-phase silhouette descriptions as Queequeg, preserving rower 03's selected face, costume, and proportions. Recovery may reuse catch as the loop endpoint.

**Review checklist per actor:** compare at native locked visible height/bottom-center anchor; ensure the face still reads front-facing; inspect magenta-key edge halos; confirm hands move visibly between catch/drive/finish and remain plausible against the separate oar/pivot proposal. If the generator repeats a pose, mark that phase as failed/incomplete rather than claiming a complete cycle. No asset becomes production-approved by passing this candidate review.

## Targeted revision status

Unnamed rower 01's earlier drive/finish candidates were too close to catch. A revised drive v03 and finish v03 are now included in `all-crew-pose-cycles-v01-review.png`, using rower 01 as the identity/costume reference and rower 02's accepted pose as a pose-only guide. The new finish puts joined hands low near the knees. User review is still required at the locked 127 px display height; do not label the cycle final without that review.