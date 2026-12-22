# Foreground occlusion draft — v06 (not runtime-ready)

- `boat-foreground-occlusion-mask-v01.png` is a separate grayscale draft mask, white = opaque foreground. It uses the close-layout map's estimated port/starboard gunwale bands and bow-stem bounds plus the four locked thwart bands.
- `boat-foreground-art-v01.png` copies only source-raster pixels inside that mask into a transparent 1376×768 layer. `boat-foreground-mask-preview-v01.png` is its magenta 35% visual review overlay.
- The existing close source is baked RGB. This polygon extraction is an estimate, not pixel-exact segmentation; inspect edges and holes before use. The mask is strictly visual occlusion—not collision and not an Area2D shape.
- `whaleboat-svga-rebuild-layer-contract-v01.json` preserves layer order and the open oar/hand contract. Oarlocks, hand landmarks and sweep envelopes remain blocked until all four front-facing selected poses exist and are reviewed together; rower 02 has no selected asset.
- No gameplay, canonical route, collision shape, or runtime scene was modified.
