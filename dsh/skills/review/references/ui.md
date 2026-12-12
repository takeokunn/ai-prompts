# UI

The author briefs the reviewer with the screen's purpose sentence, the reader and the job they come to do, and what is fixed
(brand identity, existing navigation). The brief also gives the captures named by width, scheme, and slice, the states that were captured,
and the URL of the running page. Withhold the code, the author's rationale, and earlier rounds' findings, so the
reviewer judges what a reader sees. Use a new reviewer for each round.

The reviewer judges layout and visual hierarchy from the captures only: what is visible, its size and position, and
what repeats at the same width. A claim about how a screen feels needs the visible feature behind it. A finding
names the capture (width, scheme, slice), the element, the reader's job it affects, and a proposed change.

Classify each finding:

- Defeats the purpose: the hero is not what the eye reaches first, the reader cannot tell what to do next, or the
  place split makes the job carry values between screens.
- Breaks consistency: departs from the product's tokens, components, navigation, or role-to-look mapping.
- Below the floor: horizontal overflow, clipped or overlapping content, text contrast below 4.5:1, or 3:1 for large text ([WCAG 2.2 SC 1.4.3](https://www.w3.org/TR/WCAG22/#contrast-minimum)), control or focus-indicator contrast below 3:1 ([WCAG 2.2 SC 1.4.11](https://www.w3.org/TR/WCAG22/#non-text-contrast)), growth after load,
  console errors, a state from the brief with no capture.

Repeat the capture and review while findings that defeat the purpose or fall below the floor remain.

The same reviewer opens the URL with the Playwright MCP tools and checks the accessibility tree, keyboard operability ([WCAG 2.2 SC 2.1.1](https://www.w3.org/TR/WCAG22/#keyboard)),
visible focus ([WCAG 2.2 SC 2.4.7](https://www.w3.org/TR/WCAG22/#focus-visible)), and accessible names against WCAG 2.2 AA unless the product names another standard.
