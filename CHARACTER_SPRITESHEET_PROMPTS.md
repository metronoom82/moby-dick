# Character spritesheet prompts

Prompts for the established Moby-Dick cast in the project roadmap. Ishmael already has a reference sheet; Queequeg’s tailored prompt was provided separately. This document covers the other planned characters. Each character is an NPC unless the game design is explicitly changed; Ishmael remains the only playable character for now.

## How to use

For each character, attach `assets/ishmael-sprite-sheet.png` to ChatGPT as a **style / pixel-density reference only**. Paste the **Shared production prompt** followed by exactly one **Character design prompt**. Generate one character sheet at a time. Do not put multiple characters on one sheet.

The shared 576 × 512, 9 × 4 output spec follows the requested Queequeg production prompt. Treat the Ishmael image as an art-style reference, not as a requirement to copy its current grid or character design.

## Shared production prompt

```text
Create ONE production 2D character spritesheet for the named Moby-Dick character described below.

REFERENCE IMAGE:
Use the attached Ishmael spritesheet ONLY as a reference for the game’s visual style, pixel density, detail level, lighting, palette, and overall rendering quality. Do not copy Ishmael’s face, body, clothing, or poses. Do not place Ishmael in the output.

ART STYLE:
Mature, literary 1990s point-and-click adventure pixel art; carefully painted pixel clusters; muted historical colors; restrained detail; consistent, readable lighting; clean pixel edges. Hand-crafted-looking 2D pixel art, not 3D, not vector art, not glossy, not generic 8-bit noise. Match the reference’s apparent character scale and pixel density.

EXACT SHEET LAYOUT:
- One transparent RGBA PNG, exactly 576 × 512 pixels.
- A perfectly regular grid of 9 columns × 4 rows; each cell exactly 64 × 128 pixels.
- Row order: SOUTH/front, NORTH/back, WEST/left-facing profile, EAST/right-facing profile.
- Column 1 is a neutral idle pose. Columns 2–9 are eight distinct, consecutive frames of a seamless walk cycle.
- One complete figure in every cell; never cross cell boundaries. No extra figures, inset portraits, or alternate costumes.
- Character height approximately 108 pixels in every cell. Center at x = 32 within each cell. Align the feet to y = 120 within each cell. Keep apparent height, proportions, camera, lighting, and pixel density consistent throughout.
- No gaps, gutters, margins, borders, grid lines, labels, or text.
- Truly transparent background with no backdrop, scenery, ground plane, or drop shadow.

DIRECTIONS:
Row 1 faces directly toward the viewer. Row 2 faces directly away from the viewer. Row 3 faces toward screen-left in a true left-facing profile. Row 4 faces toward screen-right in a true right-facing profile. Make all four directions unmistakably correct.

ANIMATION:
Column 1 is the neutral idle pose, standing naturally with feet planted and arms relaxed. Columns 2–9 are eight unique sequential walk poses. Use this order: left-foot contact; left-foot loading; right foot passing beneath the body; right-foot lift; right-foot contact; right-foot loading; left foot passing beneath the body; left-foot lift. Arms swing naturally in opposition to the legs. Do not repeat, duplicate, or freeze poses. Keep head and torso stable and the foot baseline consistent, avoiding visible bouncing or sliding. Adapt the same coherent gait to each view direction.

CHARACTER CONTINUITY:
Keep the same face, age, build, hairstyle, clothing, colors, and distinguishing features in all 36 frames. Preserve costume and anatomy across all directions. Do not add props unless the character-specific description explicitly requires one. Avoid caricature, fantasy embellishments, and invented accessories.

Before output, verify the dimensions, alpha channel, grid, direction order, unique walk poses, and that no body parts are clipped. Output only the spritesheet.
```

## Character design prompts

Append exactly one block below to the shared production prompt.

### Peter Coffin — Spouter-Inn keeper

```text
CHARACTER DESIGN — PETER COFFIN:
Depict Peter Coffin, the middle-aged-to-older Nantucket keeper of the Spouter-Inn. If an approved Peter Coffin reference sheet is attached, use it as the source of truth for his identity and preserve its recognizable features: sturdy build, weathered bearded face, cap, layered waistcoat, shirt, trousers, boots, and muted working clothes. He should read as a practical local innkeeper in a whaling town, not as a ship's officer or an anonymous deckhand. Keep his expression watchful and wry, and the design historically restrained and human. No keys, bottles, signs, or inn interior. Do not make him sinister or supernatural; the surname is not a visual instruction.
```

### Father Mapple — Whaleman’s Chapel

```text
CHARACTER DESIGN — FATHER MAPPLE:
Depict Father Mapple as an elderly former whaleman turned preacher: tall, spare, weather-beaten, with a deeply lined face, receding grey hair, and a grave but compassionate presence. His clothes should suggest a modest 19th-century preacher while retaining a subtle, practical seaman’s austerity; use dark, muted wool and worn neutral tones. Make his age and former life at sea legible through posture and weathering, not exaggerated scars or theatrical costume. No pulpit, book, chapel, or background.
```

### Captain Peleg — Pequod co-owner

```text
CHARACTER DESIGN — CAPTAIN PELEG:
Depict Captain Peleg as a robust, broad-built, weathered retired whaling captain and Nantucket ship-owner. Give him a forceful, lively face and confident stance, visually distinct from Captain Bildad. Dress him in plain, respectable early-19th-century Quaker-influenced Nantucket clothing: practical dark coat, waistcoat, shirt, trousers, and sturdy shoes; restrained, muted colors. He is an experienced shore-side captain, not dressed in ornate naval uniform. No ship, papers, props, or background.
```

### Captain Bildad — Pequod co-owner

```text
CHARACTER DESIGN — CAPTAIN BILDAD:
Depict Captain Bildad as an elderly, lean, austere retired whaling captain and Nantucket ship-owner. Make his silhouette and expression clearly different from the broad, animated Captain Peleg: narrow frame, reserved posture, composed and stern face. Dress him in plain, modest early-19th-century Quaker-influenced clothing, with a dark coat and restrained, worn neutral colors. Avoid caricaturing Quaker dress or making him a fantasy religious figure. No ship, papers, props, or background.
```

### Captain Ahab — Pequod captain

```text
CHARACTER DESIGN — CAPTAIN AHAB:
Depict Ahab as an older, tall, gaunt, commanding whaling captain, with a severe weathered face and a clearly visible pale scar running down one side of his face and neck. He has one lower leg replaced by a simple, functional ivory prosthetic made from a whale’s jawbone; show it clearly and anatomically, without gore or decorative embellishment. Give him a dark, worn captain’s coat and practical 19th-century seafaring clothes. His expression should convey forceful control and contained obsession, not a supernatural monster. No harpoon, ship, whale, or background.
```

### Starbuck — Pequod’s first mate

```text
CHARACTER DESIGN — STARBUCK:
Depict Starbuck as a lean, capable Nantucket first mate: an adult man with a thoughtful, restrained, morally serious expression and a disciplined, practical posture. Use plain, well-kept 19th-century whaling-ship clothing in subdued navy, brown, and grey tones, with a simple mate’s coat rather than a formal naval uniform. His design should read as cautious, experienced, and steady, distinct from Ahab’s gaunt severity and Stubb’s easygoing manner. No weapon, pipe, ship, or background.
```

### Stubb — Pequod’s second mate

```text
CHARACTER DESIGN — STUBB:
Depict Stubb as the Pequod’s adult second mate, sturdy and comfortably built, with an easygoing, wry expression and relaxed, balanced posture. Dress him in practical, slightly worn 19th-century whaling-ship clothes: simple coat or jacket, shirt, trousers, and sturdy boots, in muted earth and sea-worn colors. His silhouette and demeanor should contrast with Starbuck’s lean reserve and Flask’s shorter, stockier build. Keep him credible as a working officer, not a comic caricature. No pipe, weapon, ship, or background.
```

### Flask — Pequod’s third mate

```text
CHARACTER DESIGN — FLASK:
Depict Flask as the Pequod’s adult third mate: short, compact, broad-shouldered, and sturdy, with a blunt, energetic expression and a forward, determined stance. Give him practical early-19th-century whaling-ship clothes, worn and functional, with muted colors. Make his proportions distinct from the taller, leaner Starbuck and the broader but more relaxed Stubb; do not exaggerate him into a cartoon. No weapon, ship, or background.
```

### Pip — cabin boy

```text
CHARACTER DESIGN — PIP:
Depict Pip as a young Black cabin boy from Alabama, slight and youthful, with a bright, expressive face and alert, open demeanor. Keep him clearly younger and smaller than the adult sailors, but not infant-like. Give him simple, practical 19th-century shipboard clothing, modest and well-worn, in muted tones. Treat him with dignity and individuality; avoid racial caricature, stereotyped features, or exaggerated comic behavior. This is his ordinary, pre-crisis appearance. No instrument, ship, or background.
```

### Fedallah — harpooneer

```text
CHARACTER DESIGN — FEDALLAH:
Depict Fedallah as an adult Parsee harpooneer and experienced sailor, tall and lean, with a composed, watchful expression and reserved posture. Use historically restrained, practical seafaring clothing with a simple pale head-wrap consistent with the character’s description in the novel; keep the silhouette distinctive but plausible and dignified. Avoid exoticizing, mystical symbols, fantasy robes, or stereotyped features. No harpoon, weapons, ship, or background.
```

## Cast covered

Ishmael and Queequeg have separate prompts/reference work. The prompts above cover Peter Coffin and the planned canonical cast named in the roadmap: Father Mapple, Peleg, Bildad, Ahab, Starbuck, Stubb, Flask, Pip, and Fedallah. They are individual NPC art assets, not a request to add new scenes, interactions, or playable characters.
