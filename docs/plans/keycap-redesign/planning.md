# Planning: keycap visual redesign of the profile page

Status: agreed (2026-12-20), revision 2. Next phase: `refining`.
Copy draft below is a proposal: the user reviews it in refining or in the PR.

## Problem

Rebuild the personal profile page (`index.html`) with a new "keycap" design system
(flat palette, 3px black borders, hard downward shadows, Space Grotesk / Space Mono)
and rewrite its copy in English with a short, dry, brutalist tone. The résumé
supplied by the user (`andre-castro.pdf`, not stored in the repo) is the source of
truth for facts.

## Decisions

| # | Decision | Answer |
|---|----------|--------|
| 1 | Where the new version lives | Separate Git branch. `index.html` is replaced there; `master` is not touched until approved. |
| 2 | Page structure | Lean profile: header, hero, black band, 3 focus cards, final call block, footer. No career list. |
| 3 | Final call-to-action form | No form. Do not implement any form. |
| 4 | Font loading | Google Fonts (Space Grotesk 500/700, Space Mono 400/700). |
| 5 | Language and tone | English, short sentences, dry brutalist humour. Copy may be rewritten. (Replaces revision 1: "keep current copy".) |
| 6 | Positioning | Engineering Management, Product Leadership, Forward Deployed Engineering (FDE), as in the résumé headline. |
| 7 | Numbers | Keep "20+ years in software" and "10+ years leading teams". |

## Current state (source evidence)

- `index.html` (~10.7 KB): one `section.profile` with avatar, `h1` "Andre Castro",
  `ul.role` (3 chips), 3 summary paragraphs, `section.focus` with 3 `article.focus-item`
  cards, `nav.links` with LinkedIn and GitHub. `lang="en"`. No header, footer or script.
- Font: self-hosted `fonts/manrope-variable.ttf`, preloaded.
- CSP meta tag at `index.html:7`; no external font hosts allowed today.
- `scripts/validate_site.rb` locks the current design and copy: requires `#14532d`
  and `#052e16`, forbids Google Fonts hosts and `<script>`, asserts the exact summary,
  focus cards and meta description, avatar attributes, LinkedIn URL, icon size `22px`,
  and forbids "Let’s connect", "View GitHub", "Selected impact", "opens in a new tab".
- Static site on GitHub Pages; no backend.

## Scope

### In scope

Design system:

- Palette only: `#FFFFFF`, `#111111`, `#2563EB`, `#D7FF00`, `#FF2FA3`, `#F2F2F2`.
  Black text on lime and pink, white text on blue. Contrast at least 4.5:1.
- Typography: Space Grotesk for headings and body; Space Mono for labels, metadata
  and navigation. `h1` `clamp(56px, 9vw, 140px)`, line-height 0.9, letter-spacing
  -0.045em. `h2` `clamp(40px, 5vw, 76px)`, letter-spacing -0.04em. Body 18–21px,
  line-height 1.5.
- Shapes: 3px `#111111` borders; radii 12–16px buttons, 24px cards, 32px large blocks,
  999px pills; hard shadows without blur (`0 5px 0`, `0 8px 0`, `0 10px 0`,
  `0 14px 0`). No gradients, soft shadows, emoji or side-only coloured borders.
- Layout: max width 1376px, 32px side margins, sections with 96px vertical padding,
  alternating white / `#F2F2F2`, separated by 3px black borders. One column on mobile;
  nav and button groups wrap. Touch targets at least 44px.

Components:

| Component | Content |
|-----------|---------|
| Header | Logo `andre.castro` (pink dot); Space Mono underlined anchors `/work`, `/contact`; lime keycap button to LinkedIn. |
| Hero | Pill, `h1` with lime rotated badge, summary, avatar, blue LinkedIn + pink GitHub buttons. |
| Black band | Lime uppercase Space Mono roles separated by ✱. |
| Card grid | 3 cards, white / lime / blue, ⌘1–⌘3. |
| Final call block | Blue, 3-line title, LinkedIn/GitHub keycap buttons. |
| Footer | Top border, Space Mono line. |

### Out of scope

- Any form, input or data collection.
- Comparison/career list, education, certifications.
- Phone number or e-mail on the page (the résumé has them; the page does not need them).
- Cards 4–6 of the colour sequence.
- Merging to `master` or publishing.

## Copy draft (proposal, English)

Facts come from the résumé. Tone: short, dry, no buzzword stacking.

- **Pill:** `20+ YEARS IN SOFTWARE`
- **h1:** `Andre Castro` — badge on `Castro`.
- **Summary:**
  - "20+ years in software. 10+ years leading teams. Still close to the code."
  - "I run engineering and product as one job. Today that means five Forward Deployed
    Engineers removing manual work at Lemon Energia."
  - "Teams get clarity and ownership. The business gets outcomes. Nobody gets a
    40-slide deck."
- **Band:** `ENGINEERING MANAGEMENT ✱ PRODUCT LEADERSHIP ✱ FORWARD DEPLOYED ENGINEERING`
- **Cards `h2`:** "Lead. Ship. Fix."
  - ⌘1 **Lead teams** — "Clear goals. Real ownership. Fewer status meetings."
  - ⌘2 **Ship platforms** — "Payments, e-commerce, IoT, design systems. Built to
    survive production, not the demo."
  - ⌘3 **Deploy forward** — "Engineers sit with the people who have the problem.
    Then the problem goes away."
- **Final block title (3 lines):** "Hard problem? / Good. / Talk to me."
- **Buttons:** `LinkedIn`, `GitHub`.
- **Footer:** `andre.castro ✱ São Paulo, Brazil ✱ 2026`
- **Meta description:** "Engineering manager and product leader. 20+ years in
  software, 10+ leading teams. Forward Deployed Engineering, platforms, outcomes."

## Acceptance criteria

1. Work is on a new branch; `master` is unchanged.
2. Only the six palette colours appear in the CSS (plus transparent / `currentColor`).
3. No white text on lime or pink; all text/background pairs at least 4.5:1.
4. Fonts load from Google Fonts; CSP allows `fonts.googleapis.com` (style) and
   `fonts.gstatic.com` (font) and nothing broader.
5. Copy matches the approved version of the draft above; every fact is supported by
   the résumé; `lang="en"`; LinkedIn and GitHub URLs unchanged.
6. No phone number or e-mail address in the page.
7. No `<script>`, no `<form>`, no gradients, no blurred shadows, no emoji.
8. One column on mobile; no horizontal scroll at 320px.
9. Every link and button has a target of at least 44px and a visible
   `:focus-visible` outline.
10. `scripts/validate_site.rb` is updated to the new design and copy and passes.

## Assumptions

- The validator is rewritten: old colour, font and copy assertions are replaced by
  assertions for the new system and the approved copy.
- ✱ is a typographic separator, not an emoji.
- The focus articles keep semantic markup (`article`, `h3`); the `h2` becomes visible.
- `fonts/manrope-variable.ttf` and its preload are removed if unused.
- `manifest.json` and social meta tags are updated to the new description.

## Risks and constraints

- Google Fonts sends visitor IPs to Google and adds a render dependency; use
  `display=swap` and `preconnect`.
- "Five FDEs at Lemon Energia" names the current employer and team size; it ages
  when the role changes.
- Dry humour can read as arrogance to recruiters; keep jokes to titles and one line
  per section.
- A very large `h1` with a rotated badge may overflow on narrow screens.

## Questions for refinement

1. Final approval of each copy line above.
2. Avatar placement and treatment in the hero.
3. Mobile breakpoint and exact section order.
4. Branch name and the list of validator assertions to add, change or drop.

## Proposed verification (not run)

- `ruby scripts/validate_site.rb`
- Manual check at 320px, 768px and 1440px widths.
- Contrast check of each text/background pair.
