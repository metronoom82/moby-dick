# Candidate QC — v03 correction pass (not production assets)

This pass followed the user's instruction to keep the approved station/actor pixel geometry fixed and correct art to it. It used explicit canvas rows and a clean composition reference, not the annotated review overlay.

| Candidate | QC outcome |
|---|---|
| `boat-plate-v03.png` | Still returned at 2752×1536 rather than native 1376×768. The generated bench planes do not resolve into the four approved station rows at native 1:1, and the wider scene is not guaranteed pixel-identical outside the boat. **Fail.** |
| `queequeg-back-row-v03.png` | Full-body figure is clipped at the lower edge; **fail**. Retain v02 only as pose study. |
| `unnamed-rower-01-back-row-v03.png` | Magenta key can isolate the subject, but a brown timber-like seated surface remains merged behind/under the character. **Fail**. Retain v02 alpha as pose study. |
| `layout-candidate-v04-review.png` | Geometry-fit illustration uses the frozen close plate, the approved actor anchors/heights, and four plank strips sampled/rescaled from its existing timber. It demonstrates the locked screen-space rows, but the resampled planks are visibly crude and the image is not production art or runtime-ready. It confirms that the exact y/spans can be represented as a review overlay; it does not validate the seated poses, final occlusion, or collision. |

The user's instruction was applied: **keep the approved geometry**. Do not move the station rows/actor anchors or alter gameplay. Since this image-generation correction pass still does not honor the fixed pixel contract, further AI art generation is paused rather than repeated blindly. Next work needs controlled 2D art editing/painting against the approved geometry; maintain the four rows at y=450/470/500/540 px and the approved station spans. Runtime remains blocked until clean final-layer art, masks, seat/hip/foot registration, and oar sweeps are reviewed.
