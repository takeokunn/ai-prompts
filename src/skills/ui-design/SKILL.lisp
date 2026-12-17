(skill "ui-design"
  :description "Use when specifying, designing, implementing, or verifying a user interface: task and object flow, screen boundaries, states, structural exploration, visual hierarchy, and accessibility."
  (section "Task and object model"
    "Settle domain objects and user tasks before choosing screens or layouts, because an object or boundary error forces structural rework."
    (ol
      "Identify who uses the surface, how often, across which viewports and input modes, and whether they arrive with a decided goal."
      "List the domain objects and their relationships, then state in one sentence what the user knows or has completed upon leaving; that sentence selects the primary focal point."
      (item "When the goal is undecided (dashboards, lists, navigation), show objects first and actions second; inside a decided task, give one entry and reveal later steps as reached (" (principle "Progressive disclosure") ", " (principle "Hick's law") ").")))
  (section "Screen boundaries and navigation"
    (ul
      "Cut screen boundaries by a coherent user job from entry to a clean stopping point, never by backend endpoints, tables, or pull-request slices."
      (item "Walk a realistic batch (such as 20 items in sequence) and count screen replacements and values carried in memory (" (principle "Recognition rather than recall") ").")
      (item "When users work across items, keep the list visible via inline expansion or " (principle "List-detail layout") " that collapses to one pane on narrow viewports.")
      "Use a separate screen only for a procedure that must not stop half-applied, a handoff to another person or time, rare setup, or sustained single-item reading."
      (item "Absorb irreducible complexity into system defaults and computed constraints before asking the user to choose (" (principle "Tesler's law") ").")
      "Hide actions the role can never perform, and disable precondition-blocked actions while stating the unmet condition inline."))
  (section "Display and interaction states"
    "Specify what the user sees, can operate, and does next in every display state and every mutation state."
    (ul
      (item "Display states: empty (cause and primary action), loading matched to " (principle "Nielsen's response-time limits") " (0.1 s instant, 1 s pending, 10 s progress and cancel), single-item, many-item (search, sort, pagination), permission-denied, and stress values (long strings, deleted references).")
      (item "Error states explain the cause and recovery step in plain language next to the affected control while keeping entered input on screen (" (principle "Help users recognize, diagnose, and recover from errors") ").")
      (item "Mutation states (create, edit, delete, bulk): block duplicate submission while pending, provide undo instead of confirmation modals for reversible actions (" (principle "User control and freedom") "), require explicit consequence confirmation for destructive actions, and handle partial failure or stale-data conflict.")
      (item "Encode display and mutation states as disjoint sum types rather than independent boolean flags (" (principle "Make illegal states unrepresentable") ") so contradictory states (simultaneous loading and error, or failed submit with cleared input) cannot exist.")
      (item "When the testing skill's " (ref :skill "testing" "Choosing the method") " selects formal checks and a surface coordinates async mutations, optimistic updates, retries, undo, multi-step wizards, or modal focus, model-check its state machine in TLA+ with TLC (`tlc`; " (principle "Temporal logic of actions") ", " (principle "Model checking") "). Prove duplicate-submit blocking, stale-response rejection, input preservation, recovery reachability, and focus-trap freedom, linking the UI reducer via a " (principle "Refinement mapping") ".")))
  (section "Structural exploration"
    "For a new screen or an undecided layout structure, compare two or three structurally distinct candidates differing in screen split, layout model, or disclosure sequence rather than surface palette. Build them via Open Design runs or rendered scratch prototypes, evaluate their captures against the batch walk and principles here, and record rejected candidates with reasons before refining the winner. For a localized edit inside an established screen layout, refine a single candidate.")
  (section "Visual hierarchy and accessibility"
    (ul
      (item "Follow an existing product's tokens, palette, typography, app shell, navigation, and component mappings (" (principle "Conceptual integrity") "), using real domain labels and values instead of placeholders.")
      (item "Group related elements through tighter internal spacing than external spacing (" (principle "Law of proximity") ") rather than wrapping every group in nested bordered cards.")
      (item "Reserve strong visual treatments (saturated fills, heavy weights, badges, motion) for the primary focal point and actionable alerts so routine rows stay quiet (" (principle "Von Restorff effect") "), and remove repeated headers or decorative banners above the focal point.")
      (item "Place frequent controls near the locus of interaction, separate destructive controls, and keep pointer targets at least 24 by 24 CSS pixels or spaced by 24 pixels (" (principle "Fitts's law") ", " (principle "WCAG 2.2 SC 2.5.8") ").")
      (item "Never convey state or role by color alone (" (principle "WCAG 2.2 SC 1.4.1") "); hold text contrast at 4.5:1 (3:1 for large text) and control or focus contrast at 3:1 across themes (" (principle "WCAG 2.2 SC 1.4.3") ", " (principle "WCAG 2.2 SC 1.4.11") ").")
      (item "Reflow without two-dimensional scrolling down to narrow viewports except for inherently two-dimensional tables or diagrams (" (principle "WCAG 2.2 SC 1.4.10") "), and ensure full keyboard operability with visible focus and no focus trap (" (principle "WCAG 2.2 SC 2.1.1") ", " (principle "WCAG 2.2 SC 2.4.7") ").")
      (item "Where the testing skill's " (ref :skill "testing" "Choosing the method") " selects constraint checks and breakpoints, proximity spacing, target sizes, or theme tokens interact across widths (320 to 2560 CSS pixels) or zoom, verify the layout and contrast inequalities with `z3` (" (principle "Satisfiability modulo theories") ").")))
  (section "Rendered verification"
    "Verify every UI change on rendered output rather than source code alone: inspect desktop (1440×900) and narrow (390×844) viewports, every supported color scheme (confirming computed background change), and every changed display or mutation state in viewport-sized slices. Confirm zero horizontal overflow, zero clipped or overlapping text, zero post-load layout growth, zero console errors, and clean keyboard tab order and focus indicators; when interactive browser tools are absent, run headless measurement tools or report the exact uncaptured viewports and states."))
