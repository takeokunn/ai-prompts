---
name: ui-design
description: "Use when specifying, designing, implementing, or verifying a user interface: task and object flow, screen boundaries, states, structural exploration, visual hierarchy, and accessibility."
---

## Task and object model

Settle domain objects and user tasks before choosing screens or layouts, because an object or boundary error forces structural rework.

1. Identify who uses the surface, how often, across which viewports and input modes, and whether they arrive with a decided goal.
2. List the domain objects and their relationships, then state in one sentence what the user knows or has completed upon leaving; that sentence selects the primary focal point.
3. When the goal is undecided (dashboards, lists, navigation), show objects first and actions second; inside a decided task, give one entry and reveal later steps as reached ([Progressive disclosure](https://www.nngroup.com/articles/progressive-disclosure/), [Hick's law](https://en.wikipedia.org/wiki/Hick%27s_law)).

## Screen boundaries and navigation

- Cut screen boundaries by a coherent user job from entry to a clean stopping point, never by backend endpoints, tables, or pull-request slices.
- Walk a realistic batch (such as 20 items in sequence) and count screen replacements and values carried in memory ([Recognition rather than recall](https://www.nngroup.com/articles/ten-usability-heuristics/)).
- When users work across items, keep the list visible via inline expansion or [List-detail layout](https://developer.android.com/develop/ui/compose/layouts/adaptive/list-detail) that collapses to one pane on narrow viewports.
- Use a separate screen only for a procedure that must not stop half-applied, a handoff to another person or time, rare setup, or sustained single-item reading.
- Absorb irreducible complexity into system defaults and computed constraints before asking the user to choose ([Tesler's law](https://www.nomodes.com/larry-tesler-consulting/complexity-law)).
- Hide actions the role can never perform, and disable precondition-blocked actions while stating the unmet condition inline.

## Display and interaction states

Specify what the user sees, can operate, and does next in every display state and every mutation state.

- Display states: empty (cause and primary action), loading matched to [Nielsen's response-time limits](https://www.nngroup.com/articles/response-times-3-important-limits/) (0.1 s instant, 1 s pending, 10 s progress and cancel), single-item, many-item (search, sort, pagination), permission-denied, and stress values (long strings, deleted references).
- Error states explain the cause and recovery step in plain language next to the affected control while keeping entered input on screen ([Help users recognize, diagnose, and recover from errors](https://www.nngroup.com/articles/ten-usability-heuristics/)).
- Mutation states (create, edit, delete, bulk): block duplicate submission while pending, provide undo instead of confirmation modals for reversible actions ([User control and freedom](https://www.nngroup.com/articles/ten-usability-heuristics/)), require explicit consequence confirmation for destructive actions, and handle partial failure or stale-data conflict.
- Encode display and mutation states as disjoint sum types rather than independent boolean flags ([Make illegal states unrepresentable](https://blog.janestreet.com/effective-ml-revisited/)) so contradictory states (simultaneous loading and error, or failed submit with cleared input) cannot exist.
- When the testing skill's "Choosing the method" selects formal checks and a surface coordinates async mutations, optimistic updates, retries, undo, multi-step wizards, or modal focus, model-check its state machine in TLA+ with TLC (`tlc`; [Temporal logic of actions](https://lamport.azurewebsites.net/pubs/lamport-actions.pdf), [Model checking](https://www.cs.cmu.edu/~emc/papers/Books%20and%20Edited%20Volumes/Model%20Checking.pdf)). Prove duplicate-submit blocking, stale-response rejection, input preservation, recovery reachability, and focus-trap freedom, linking the UI reducer via a [Refinement mapping](https://lamport.azurewebsites.net/pubs/refinement.pdf).

## Structural exploration

For a new screen or an undecided layout structure, compare two or three structurally distinct candidates differing in screen split, layout model, or disclosure sequence rather than surface palette. Build them via Open Design runs or rendered scratch prototypes, evaluate their captures against the batch walk and principles here, and record rejected candidates with reasons before refining the winner. For a localized edit inside an established screen layout, refine a single candidate.

## Visual hierarchy and accessibility

- Follow an existing product's tokens, palette, typography, app shell, navigation, and component mappings ([Conceptual integrity](https://warwick.ac.uk/fac/sci/dcs/research/em/teaching/overview/summarymythmanmonth.pdf)), using real domain labels and values instead of placeholders.
- Group related elements through tighter internal spacing than external spacing ([Law of proximity](https://www.nngroup.com/articles/gestalt-proximity/)) rather than wrapping every group in nested bordered cards.
- Reserve strong visual treatments (saturated fills, heavy weights, badges, motion) for the primary focal point and actionable alerts so routine rows stay quiet ([Von Restorff effect](https://en.wikipedia.org/wiki/Von_Restorff_effect)), and remove repeated headers or decorative banners above the focal point.
- Place frequent controls near the locus of interaction, separate destructive controls, and keep pointer targets at least 24 by 24 CSS pixels or spaced by 24 pixels ([Fitts's law](https://www.nngroup.com/articles/fitts-law/), [WCAG 2.2 SC 2.5.8](https://www.w3.org/TR/WCAG22/#target-size-minimum)).
- Never convey state or role by color alone ([WCAG 2.2 SC 1.4.1](https://www.w3.org/TR/WCAG22/#use-of-color)); hold text contrast at 4.5:1 (3:1 for large text) and control or focus contrast at 3:1 across themes ([WCAG 2.2 SC 1.4.3](https://www.w3.org/TR/WCAG22/#contrast-minimum), [WCAG 2.2 SC 1.4.11](https://www.w3.org/TR/WCAG22/#non-text-contrast)).
- Reflow without two-dimensional scrolling down to narrow viewports except for inherently two-dimensional tables or diagrams ([WCAG 2.2 SC 1.4.10](https://www.w3.org/TR/WCAG22/#reflow)), and ensure full keyboard operability with visible focus and no focus trap ([WCAG 2.2 SC 2.1.1](https://www.w3.org/TR/WCAG22/#keyboard), [WCAG 2.2 SC 2.4.7](https://www.w3.org/TR/WCAG22/#focus-visible)).
- Where the testing skill's "Choosing the method" selects constraint checks and breakpoints, proximity spacing, target sizes, or theme tokens interact across widths (320 to 2560 CSS pixels) or zoom, verify the layout and contrast inequalities with `z3` ([Satisfiability modulo theories](https://en.wikipedia.org/wiki/Satisfiability_modulo_theories)).

## Rendered verification

Verify every UI change on rendered output rather than source code alone: inspect desktop (1440×900) and narrow (390×844) viewports, every supported color scheme (confirming computed background change), and every changed display or mutation state in viewport-sized slices. Confirm zero horizontal overflow, zero clipped or overlapping text, zero post-load layout growth, zero console errors, and clean keyboard tab order and focus indicators; when interactive browser tools are absent, run headless measurement tools or report the exact uncaptured viewports and states.
