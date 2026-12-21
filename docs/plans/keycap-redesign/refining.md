# Refining: keycap visual redesign of the profile page

Status: agreed (2026-12-20). Next phase: `implementing`.
Plan: [planning.md](planning.md) (revision 2).

## Decisions taken in refining

| # | Decision | Answer |
|---|----------|--------|
| R1 | Copy | Plan draft approved, except the Lemon line: no employer name, no team size. |
| R2 | Avatar | Keycap card beside the title on desktop, above it on mobile. 212px, 3px border, 24px radius, `0 10px 0 #111111`. |
| R3 | Branch | `redesign/keycap` from `master` (default; not asked). |
| R4 | Breakpoint | Reuse existing `@media (max-width: 720px)`. |
| R5 | Fonts | One Google Fonts CSS request; `preconnect` to both hosts; `display=swap`. Remove `fonts/manrope-variable.ttf`, its preload and `fonts/OFL.txt` if nothing else uses them. |

No architecture decision is open. The page stays one static file with inline CSS.

## Final copy

- `<title>` / `og:title` / `twitter:title` / manifest `name`: `Andre Castro | Engineering Manager`
- Meta, `og:`, `twitter:` and manifest description:
  `Engineering manager and product leader. 20+ years in software, 10+ leading teams. Forward Deployed Engineering, platforms, outcomes.`
- Header: logo `andre` + pink `.` + `castro`; nav `/work` (→ `#work`), `/contact` (→ `#contact`); lime button `LinkedIn`.
- Hero pill: `20+ years in software`
- `h1`: `Andre <span class="mark">Castro</span>`
- Summary:
  1. `20+ years in software. 10+ years leading teams. Still close to the code.`
  2. `I run engineering and product as one job. Today that means a team of Forward Deployed Engineers removing manual work.`
  3. `Teams get clarity and ownership. The business gets outcomes. Nobody gets a 40-slide deck.`
- Hero buttons: blue `LinkedIn`, pink `GitHub`.
- Band (`ul.role`, visible text uppercase via CSS): `Engineering Management`, `Product Leadership`, `Forward Deployed Engineering`, separators ✱ via CSS `::before`.
- Section `#work`, `h2#focus-title`: `Lead. Ship. Fix.`
  - ⌘1 `Lead teams` — `Clear goals. Real ownership. Fewer status meetings.`
  - ⌘2 `Ship platforms` — `Payments, e-commerce, IoT, design systems. Built to survive production, not the demo.`
  - ⌘3 `Deploy forward` — `Engineers sit with the people who have the problem. Then the problem goes away.`
- Section `#contact`, `h2`: three lines `Hard problem?` / `Good.` / `Talk to me.`; buttons `LinkedIn` (lime), `GitHub` (white).
- Footer: `andre.castro ✱ São Paulo, Brazil ✱ 2026`

## Affected paths

| Path | Change |
|------|--------|
| `index.html` | Rewrite head meta, CSP, font links, inline CSS and body. |
| `manifest.json` | `name`, `description`, `theme_color` `#111111`, `background_color` `#FFFFFF`. |
| `scripts/validate_site.rb` | Replace design and copy assertions (below). |
| `fonts/manrope-variable.ttf`, `fonts/OFL.txt` | Delete. |
| `README.md` | No change needed (commands stay). |

Unchanged: avatar and social images, `favicon.ico`, `robots.txt`, `sitemap.xml`, `PROFILE-README.md`.

## Contracts

### CSP (`index.html:7`)

```
default-src 'self'; script-src 'none'; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; img-src 'self' data:; font-src https://fonts.gstatic.com; connect-src 'none'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-src 'none'; manifest-src 'self'
```

Only change: Google hosts added to `style-src` and `font-src`. `form-action 'none'` stays (no form).

### Font link

```html
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;700&family=Space+Mono:wght@400;700&display=swap" />
```

### Design tokens (CSS custom properties)

```css
--white: #FFFFFF; --ink: #111111; --blue: #2563EB;
--lime: #D7FF00; --pink: #FF2FA3; --gray: #F2F2F2;
--border: 3px solid var(--ink);
```

Contrast (computed, WCAG): ink on white 18.9:1, ink on lime 17.0:1, ink on pink 6.4:1, white on blue 5.2:1, ink on gray 17.3:1, lime on ink 17.0:1. All pass 4.5:1. White on lime/pink is never used.

### Page structure

```
header.site-header   logo, nav, lime button
main
  section.hero  (white)      pill, h1, summary, avatar card, button group
  section.band  (ink)        ul.role
  section#work.focus (gray)  h2, grid of 3 article.focus-item
  section#contact.cta-block-wrap (white)  div blue block: h2, buttons
footer.site-footer
```

Keep: `<ul class="role">`, `section.focus aria-labelledby="focus-title"`, three `<article class="focus-item">` each with `<h3>`, `focusable="false"` on SVG icons, 22px icons, `outline: 3px solid` focus style, external links with `rel="noopener noreferrer" target="_blank"`.

Do not use names forbidden by the validator: `availability`, `cta-row`, `button-link`, `impact-title`. Use `.keys` for button groups and `.key` for buttons.

### Component rules

- Buttons `.key`: min-height 44px (large 56px), radius 14px, border 3px, shadow `0 5px 0` small / `0 8px 0` large; `:active` → `translateY(5px)` and shadow 0 (pressed key). Variants `.key--blue` (white text), `.key--pink`, `.key--lime`, `.key--white` (ink text).
- Cards: radius 24px, shadow `0 10px 0 var(--ink)`; backgrounds white / lime / blue (blue card: white text, shortcut label white on ink pill). Shortcut label `⌘1–⌘3`, Space Mono, top-right corner, `aria-hidden="true"`.
- Mark: `.mark` lime, border 3px, radius 20px, `rotate(-2deg)`, `display: inline-block`, padding `0 .12em`.
- Contact block: blue, radius 32px, border 3px, shadow `0 14px 0 var(--ink)`, white text.
- Nav links underlined, Space Mono, min-height 44px via padding.
- Mobile (≤720px): header wraps, grids one column, avatar above title, `.keys` wraps. Side margin stays 32px; reduce to 16px at ≤720px only if 320px overflows, and report it.

## Validator changes (`scripts/validate_site.rb`)

Remove:
- Required `#14532d`, `#052e16`; the retired-colour list stays (still not used).
- Forbidden `fonts.googleapis.com` / `fonts.gstatic.com`.
- Old `expected_summary`, `expected_focus_items`, `expected_meta_description`.
- `sr-only` heading assertion `<h2 id="focus-title" class="sr-only">What I do</h2>`.

Add:
- Each palette colour is present; no other hex colour in `index.html` (scan `#[0-9a-fA-F]{3,8}\b` and compare case-insensitively against the six).
- No `linear-gradient`, `radial-gradient`, `<form`, `<input`.
- No `box-shadow` with blur: every `box-shadow` value matches `0 \d+px 0`.
- Google Fonts link present with `Space+Grotesk` and `Space+Mono`; CSP `font-src` includes `https://fonts.gstatic.com`.
- New approved summary, focus cards and description strings (from Final copy).
- `<h2 id="focus-title">Lead. Ship. Fix.</h2>`.
- No `@` e-mail pattern and no phone pattern `\+55`.
- No `Lemon` in `index.html`.
- Manifest description equals the new description.

Keep: everything else (CSP directives, avatar attributes, icons, links, README, sitemap, size < 50 KB, no `<script>`, forbidden texts and classes).

## Ordered steps

1. `git switch -c redesign/keycap`.
2. Update `scripts/validate_site.rb` first; run it and confirm it fails on the old page (red).
3. Rewrite `index.html` head: title, meta, CSP, font links; remove Manrope preload and `@font-face`.
4. Rewrite inline CSS with tokens and components.
5. Rewrite body with final copy and structure.
6. Update `manifest.json`.
7. Delete `fonts/manrope-variable.ttf` and `fonts/OFL.txt` after `grep -r manrope` returns nothing.
8. Run validator (green).
9. Serve locally and check 320px, 720px, 1440px; keyboard tab order; focus outlines; pressed-key state.
10. Commit on the branch. No push or merge without user approval.

## Checks per acceptance criterion

| Plan AC | Check |
|---------|-------|
| 1 branch | `git branch --show-current` = `redesign/keycap`; `master` untouched. |
| 2 palette | Validator hex scan. |
| 3 contrast | Table above; manual spot check in browser. |
| 4 fonts/CSP | Validator; browser console shows no CSP violation. |
| 5 copy | Validator strings. |
| 6 no contact data | Validator patterns. |
| 7 no script/form/gradient/blur/emoji | Validator; manual emoji review. |
| 8 mobile | Browser at 320px: no horizontal scroll. |
| 9 targets/focus | Inspect min-height ≥ 44px; tab through page. |
| 10 validator | `ruby scripts/validate_site.rb` prints `site validation ok`. |

## Risks and controls

- Ruby may be missing locally (Python was missing). Control: check `ruby -v` before step 2; if missing, report and ask.
- Rotated `.mark` at `9vw` overflowing 320px. Control: `overflow-wrap: anywhere` off; test; reduce clamp minimum only if needed and report.
- Google Fonts offline or blocked: fallback stack `system-ui, sans-serif` / `ui-monospace, monospace`.
- `⌘` glyph is decorative and macOS-flavoured; it is `aria-hidden`.
- Rollback: delete the branch; `master` unchanged.

## Not verified yet

- No command from the steps has run. Contrast values are computed from the hex codes, not measured in the browser.
