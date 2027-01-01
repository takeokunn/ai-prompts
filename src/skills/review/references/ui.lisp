(reference "review/ui"
  :title "UI"
  "Brief with the screen's one-sentence purpose, user and task, product identity, any Open Design contract, rendered captures across 1440×900, 390×844, color schemes, and states, and any live URL. Withhold author rationale and prior review findings (" (principle "LLM-as-a-judge biases") "). Cite capture (viewport, scheme, state), element, task step, and measured value (or `file:line` and solver witness for type and formal findings), applying ui-design and testing's " (ref :skill "testing" "Choosing the method") ":"
  (ul
    (item "Contract or hierarchy failure: undocumented Open Design departure (" (principle "Design by Contract") "), focal point lost to competing chrome, or nested card chrome instead of spacing.")
    (item "Flow or state failure: cross-screen memory, ungrouped choices, missing wait feedback, or missing inline recovery and undo. Flag boolean-flag state tuples and, under " (ref :skill "testing" "Choosing the method") ", async, undo, or focus transitions lacking TLA+ invariants.")
    "Consistency break: off-token colors, fonts, or spacing scale, shell or navigation departure, or placeholder copy."
    (item "Visual floor violation: horizontal overflow or broken narrow reflow, clipped or overlapping content, color-only state, or contrast below 4.5:1 and 3:1. Under " (ref :skill "testing" "Choosing the method") ", flag breakpoint, spacing, target-size, or token-contrast counterexamples.")
    "Interaction floor violation: pointer targets under 24 by 24 CSS pixels without 24-pixel spacing, keyboard traps or missing focus indicators, post-load layout growth, console errors, or uncaptured states."
    (item "Apply " (ref :skill "ui-design" "Focus obscuration") ". For each violation, report the key sequence, focused component, and covering content.")))
