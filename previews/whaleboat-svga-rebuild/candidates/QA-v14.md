# Phase-specific oar/hand registration — v01

- The user accepted the all-crew pose candidate batch as a basis. This next art-only study places the separate keyed oar sprite with each actor's catch, drive, finish, and recovery pose.
- Summary board: `oar-hand-registration-v01-review.png` (2×2 half-scale overview). Full-size 1376×768 phase renders: `oar-hand-registration-catch-v01.png`, `...-drive-v01.png`, `...-finish-v01.png`, and `...-recovery-v01.png`.
- Cyan Queequeg, amber unnamed 01, red unnamed 02, and green unnamed 03 markers identify estimated hand centers and assumed pivots. The oar axis joins each hand-center estimate to its fixed pivot and extends to the screen edge. The user-approved side assignment is retained. Thwart lips overlay the oars/crew for this visual study.
- Source map and numerical estimates: `oar-hand-registration-map-v01.json`. Catch hand centers reuse the earlier hand-map estimates; drive/finish centers were manually estimated from the accepted pose board. Oar lengths are screen-edge fits; they are not physical lengths. Recovery reuses catch.
- The full scenes show visible crossings/overlaps and large oar blades; this is intentional review material, not proof of acceptable clearance. Ask the user to judge attachment, blade scale, overlaps, and whether the phase-specific hand dots align at 1:1 before further refinement.
- No timing, animation runtime, hitbox, collision, aim, route, canon, or gameplay change was made. Locked pixel geometry and actor anchors remain unchanged.

**Review outcome:** the user accepted this registration proposal as an art-only basis. The estimated hand centers, pivots, lengths, and blade overlaps remain provisional and are not physical or collision data. This acceptance does not authorize gameplay/collision or runtime integration; that requires separate explicit approval.
