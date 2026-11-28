---
paths:
  - "src/lib/components/LayerStage.svelte"
  - "src/lib/components/showcases/**"
---

# 3D layer showcases

- One shared `LayerStage.svelte`; content via snippets, depth via a `depth`
  prop that sets `--z`. Rest = `translateZ(var(--z))`, hover on `.stage` =
  `translateZ(calc(var(--z) * 2))`.
- `.stage`: 560px (hero) / 520px (app), flex-centered, `perspective: 1800px`.
  `.plane`: 620×440, `preserve-3d`,
  `transform: rotateX(23deg) rotateY(-13deg) rotateZ(9deg) scale(var(--s))`
  in exactly that order. `--s` is fitted to the column by a ResizeObserver
  (max 1.14, i.e. 30% above the original .88; about .53 at 390px) and the stage
  height follows (`--fit-h`). The stage text is `user-select: none`.
  The Wertpapiersuche stage passes `mirror` (rotateY +13°, rotateZ −9°) so it
  leans right instead of left.
- Every layer is a **direct child** of `.plane`. Never put `overflow: hidden`,
  `filter` or `opacity < 1` on `.plane` (flattens 3D).
- Layer 0 = app frame: `inset: 0`, `#0c0c0c`, border `#262626`, radius 16px,
  shadow `0 60px 120px rgba(0,0,0,.7)`.
- Material (all in `LayerStage`, no per-showcase code): filled/bordered layers get
  5px edge faces, a square-dot texture, a cursor glare + specular rim and a drop
  shadow; the plane tilts up to 3° towards the cursor.
- Performance: hover writes only `transform`/`opacity` directly on cached
  elements, batched in one `requestAnimationFrame` per frame; layout reads happen
  once on pointer enter. Never drive hover through inherited custom properties
  (they restyle whole subtrees) and keep `filter`/`opacity < 1` off layers at rest.
- Transition on `.plane` and layers: `transform .7s cubic-bezier(.2,.8,.2,1)`.
  Reduced motion: no transitions, no hover lift.
- Depth levels (rest/hover px): z1 10/20, z2 20/40, z3 30/60, z4 42/85,
  z5 55/110, z6 70/140, z7 85/170. Hero maps its own: sidebar 10, chart 20,
  time bar 30, position1 35, value card 42, position2 48, position3 60,
  position4 72, tooltip 85.
- Layer positions/sizes come from the design draft; inner look comes from the
  matching React component (structure, classes, colors, sizes, icons).
- Illustration only: no `<button>`/`<input>`, no focusable elements,
  `aria-hidden="true"` on layers, `role="img"` + German `aria-label` on stage.
- Mock data only, exactly the values in the brief. Positive `#40d978`,
  negative `#f0508c`.
