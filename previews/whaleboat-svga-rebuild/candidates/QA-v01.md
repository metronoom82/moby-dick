# Candidate QC — v01 (not production assets)

Reviewed the user-selected v01 candidates visually at their native raster size. Five images are RGB with no alpha; `unnamed-rower-03-back-row-v01.png` is sRGBA but its alpha is effectively opaque throughout (minimum alpha 0.988), with the checkerboard still visible.

| Candidate | Raster | QC outcome |
|---|---:|---|
| `boat-plate-v01.png` | 1376×768, RGB | **Fail.** The generation baked the review overlay's header, labels, station annotations, and legend into the scene. It also visibly changes composition/style landmarks. Do not use as the clean boat plate or integrate. Keep only as an archived selected experiment. |
| `queequeg-back-row-v01.png` | 1098×976, RGB | **Fail.** The checkerboard is flattened into the image (no alpha channel); it is not a clean transparent cutout. The seated full-body pose is a useful pose study only, not a separable game asset. |
| `unnamed-rower-01-back-row-v01.png` | 1120×2240, RGB | **Fail.** The background is opaque black and a thwart/seat is baked into the silhouette; not an isolated transparent character asset. Keep as a pose/style study only. |
| `unnamed-rower-02-back-row-v01.png` | 1280×1920, RGB | **Fail for integration.** Full-body pose is visible, but the requested transparent background is opaque white. |
| `unnamed-rower-03-back-row-v01.png` | 2729×1536, RGB | **Fail for integration.** Full-body pose is visible, but the checkerboard remains visible. Although the file has an alpha channel, it is effectively opaque (minimum alpha 0.988), so it is not a useful cutout. |
| `starbuck-aft-steering-v01.png` | 992×2480, RGB | **Fail for integration.** Full-body Starbuck study is visible, but the requested transparent background is opaque white and a steering oar is baked across his hands. Keep the oar as an unacceptable merged prop, not a final reusable character asset. |

These failures do not revoke the approved geometry contract. None of these generated files is authorized as runtime art. The new character candidates may be retained as pose/color studies. Any subsequent edit/regeneration must use plain art references, not the annotated overlay as a visual source, and must return verifiable alpha/separable props. Keep boat, crew, props and occluders as separate assets. Runtime integration remains blocked pending clean separable candidates, 1:1 comparison, and the open oar-sweep/occlusion mapping.
