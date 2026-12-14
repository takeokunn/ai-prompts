(skill "review"
  :description "Use when reviewing a diff or PR, refuting findings, or triaging review threads and automated comments."
  (section "Reviewer brief"
    "Restate the change's intended behavior from the request, commits, and review history. Give each independent reviewer the intent, one lens, the false-positive exclusions below, allowed probes with the scratch directory they may write to, and the required evidence. Supply the exact diff and base. Keep the author's reasoning and other reviewers' reports out of the brief so they do not bias the review. If sources disagree about intent, record the conflict and examine both interpretations.")
  (section "Lenses"
    "Read only the relevant references: "
    (link (:reference "review/correctness") "correctness")
    ", "
    (link (:reference "review/security") "security")
    ", "
    (link (:reference "review/performance") "performance")
    ", "
    (link (:reference "review/tests") "tests")
    ", "
    (link (:reference "review/docs") "docs")
    ", "
    (link (:reference "review/infra") "infrastructure")
    ", and "
    (link (:reference "review/design") "design")
    ". State which lenses were applied and what was outside the review.")
  (section "Proof tiers"
    "Record the strongest evidence for each finding: 1, assertion alone; 2, cited file and line; 3, traced failure path and reachability; 4, executed test or script calling real code; 5, reproduction in a running application. For critical or important correctness, security, and data findings, require tier 4 or higher, with command, output, and intended output. A reviewer that may not run code returns the proof command for its parent to run. If proof is insufficient, record the claim, proposed command, and reason as Unproven (a claim not established by the required evidence); an Unproven claim raises the report status to at most warning, not error. Consistency, design, and documentation findings need at least tier 2 citations for both changed and established behavior.

Identify one or two facts on which the change's safety depends and record their proof or mark them unproven. Record checked concerns and their evidence as Cleared (concerns checked and found not to be defects).")
  (section "What not to flag"
    "Report actionable, evidenced defects in the changed behavior. Separate pre-existing issues; filter correct behavior mistaken for defects, trivial observations, issues already caught by a linter, and explicitly suppressed cases. Omit style and naming preferences. An empty findings list is a valid result.")
  (section "Refutation"
    "For a critical or important finding, give an independent checker the claim, cited primary evidence, and exact proof command. The checker reruns that command and probes whether the observed result contradicts the stated intent. Keep an executable finding when the failure reproduces and violates that intent; otherwise record the counterevidence or the remaining proof gap. Apply the tier 2 standard above to non-executable design and documentation findings.")
  (section "Merging and counting findings"
    "Merge findings with the same root cause and retain their original IDs. For each lens report the number raised, dismissed by refutation, and moved to Unproven. Record zero when no findings remain.")
  (section "Pre-existing versus introduced"
    "Run the proof against head and merge base. An unchanged problem already reachable on base is pre-existing: record it under gaps, and leave it out of the report status. A copied defect or a new path that reaches an existing defect is introduced by the change and belongs in findings.")
  (section "Triage of review threads and bot findings"
    "Classify each unresolved item as fix, dismiss, or ask; a subagent returns the question to its parent. Cite evidence for a dismissal and preserve unresolved uncertainty as a question. Escalate security, privacy, authentication, migrations, schema, idempotency, and concurrency concerns for examination rather than dismissing them.")
  (section "Comment review"
    "Keep license notices, public API explanations, external constraints, and issue links. For a workaround explaining a defect in this code, investigate correcting the cause; retain a constraint that remains necessary to understand behavior.")
  (section "Code tells"
    "Inspect callers and contracts for unreachable guards, catch-and-rethrow blocks, abstractions without a second case or present contract (" (principle "YAGNI") "), restated docstrings, placeholders and hardcoded results, ceremonial steps, casts asserting unproved invariants, and compatibility paths without a consumer. Search implementations and consumers; one implementation does not disprove a boundary or test seam. Compare local conventions. Structural search locates casts and catch-and-rethrow; establish reachability from callers. Keep fail-closed trust-boundary checks (" (principle "Complete mediation") "). Review comments under " (ref :skill "review" "Comment review") " and retain rationale outside the diff.")
  (section "Cleaning a diff before review"
    "Inspect each changed hunk against the merge base for code tells. Fix in-scope defects and report others.")
  (section "Limits of same-model review"
    "A fresh context reduces anchoring but a refuter using the same model can share the original blind spots and show self-enhancement bias (" (principle "LLM-as-a-judge biases") "). Record that limitation as a gap when it applies."))

