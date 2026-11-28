# FinanzQuest Website

Static German landing page for FinanzQuest (web app for economics classes:
learning path + play-money portfolio simulation). Separate project from the
app, which is React/Next.js at https://finanzquest.app.

## Stack
- SvelteKit + Svelte 5 (runes), Tailwind 4, TypeScript, bun
- Output: `@sveltejs/adapter-static`, everything prerendered
  (`adapter-auto` in package.json is a placeholder to replace; ask before
  adding any dependency, e.g. `@fontsource/*` for self-hosted fonts)

## Layout
- `src/routes/` — `+page.svelte`, `+layout.svelte`, `layout.css` (tokens)
- `src/lib/components/` — page sections, `LayerStage.svelte`, `Logo.svelte`
- `src/lib/components/showcases/` — Depot / Lernpfad / Wertpapier showcases
- `static/` — favicon, robots.txt, images

## Commands
- Dev: `bun run dev` · Build: `bun run build` · Type check: `bun run check`
- No tests. Verify with `bun run check` and `bun run build`.
- Deploy: push to `master` → GitHub Actions → NixOS module (`nix/`), see
  `docs/ci-cd.md`. Module VM test: `nix build .#checks.x86_64-linux.module`.

## Reference material (read-only, never edit)
- Design draft: `finanzquest-design-a.html` (repo root). Binding for layout,
  spacing, colors, copy, 3D values. Read it in line ranges, not whole.
- Logos: `/home/johannes/FinanzQuest/frontend/public/` — `logo_accent.svg`
  (two `#40d978` paths in a 62.19 box at x=30.92 y=218.32, plus a white
  background rect to ignore) and `logo_full.svg` (mark + Newsreader 500
  wordmark). Build `Logo.svelte` from the two paths, clipped with
  `rect rx=13`; render the wordmark as HTML text, not the SVG `<text>`.
  Copy `logo.svg` into `static/` for the favicon.
- App source: `/home/johannes/FinanzQuest/frontend/`
  - Depot: `app/(dashboard)/(home)/page.tsx`
  - Lernpfad: `app/(dashboard)/tutorial/page.tsx`
  - Wertpapiersuche: `app/(dashboard)/search/page.tsx`
  - Shared parts: `components/` (sidebar, ui/, charts). Follow imports from
    those pages with Grep, don't read the whole tree.
  - Port markup + styling only. No React, logic, fetching, auth, routing.

## Cross-cutting rules
- Page copy is German and copied 1:1 from the brief. Code, comments and
  file names are English.
- Never invent numbers, stats, testimonials or features. Use `[TODO: …]`
  and keep a running list of TODOs for the final summary.
- Showcases are illustrations: static mock data, no real `<button>`/`<input>`,
  nothing focusable, `aria-hidden` layers, `role="img"` + German `aria-label`
  on the stage.
- No tracking, analytics, cookies or external requests (fonts self-hosted).
- Don't read lockfiles (`bun.lock`), `.svelte-kit/`, `node_modules/`.
- Rules for 3D and styling load from `.claude/rules/` when you touch
  `.svelte`/`.css` files.

## Working efficiently
- Agent roles and model routing: `.claude/agents/` (the main session runs as
  `coordinator`).
- The React pages are large: Grep for class names/structure and read line
  ranges instead of whole files.
