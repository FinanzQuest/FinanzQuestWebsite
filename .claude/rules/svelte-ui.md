---
paths:
  - "src/**/*.svelte"
  - "src/**/*.css"
---

# Svelte & styling

- Svelte 5 runes only (`$props`, `$state`, `$derived`, snippets). No legacy
  `export let`, `<slot>`, or stores unless unavoidable.
- Colors, fonts and container width come from the design tokens as CSS custom
  properties in `src/routes/layout.css`. No ad-hoc hex values in components
  except inside showcases, where the React app's exact colors win.
- Tailwind for layout/spacing/typography. Scoped `<style>` for 3D transforms,
  transitions and anything Tailwind would make unreadable.
- Breakpoint 820px (single column below). Container: max 1200px, 32px side
  padding. `overflow-x: clip` on the page root.
- Fonts: Newsreader (headings, 500), Inter (body and small labels), Space
  Grotesk (display numbers, 700); JetBrains Mono only inside showcases where
  the app uses it. All self-hosted. Never link Google Fonts.
- Semantic HTML, one `<h1>`, visible focus on real links/buttons, `lang`
  per locale (`hooks.server.ts`). External CTAs go to `https://finanzquest.app`.
- Respect `prefers-reduced-motion`.
