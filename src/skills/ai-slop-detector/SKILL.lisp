(skill "ai-slop-detector"
  :description "Use when auditing written prose or code for slop: filler and banned phrasing, needless abstraction, dead branches, restated docstrings, and cleaning a diff before review."
  (section "Prose tells"
    "Scan the whole file, then judge every hit in context. A lexical match is a lead, and a clean scan cannot show
that each sentence conveys information. Ask what a reader loses when a sentence is cut. For Japanese prose,
use yomiyasu's lint and inspect its hits.

Search case-insensitively for these English candidates:"
    (table :columns ("Tell" "Pattern")
      (row "Announcement or restatement" "`in this (section|article|document)|^overall,|in summary|it is worth noting`")
      (row "Empty quality claim" "`\\b(robust|comprehensive|seamless|successfully|significantly)\\b`")
      (row "Empty hedge" "`\\b(essentially|basically|arguably)\\b`")
      (row "Formulaic contrast" "`not only .* but also|it('s| is) not just .*, it('s| is)`")
      (row "Praise as an opener" "`^(you('re| are) absolutely right|great question|excellent point)`"))
    "Japanese reply candidates: `rg -n '非常に|深掘りする|正面から扱う|効く|壊れる|黙って|について説明します|まとめると|：[[:space:]]*$' <file>`; also run yomiyasu's lint for Japanese documents.
English em dash: `rg -n '\\x{2014}' <file>`; emoji: `rg -n '[\\x{1F300}-\\x{1FAFF}\\x{2600}-\\x{2604}\\x{2606}-\\x{27BF}]' <file>`.
Judge every hit in context: retain en dashes in ranges, technical terms such as robust standard errors, functional status symbols, and the decision-note star.")
  (section "Code tells"
    "Inspect callers and contracts for unreachable guards, catch-and-rethrow blocks, abstractions without a
second case or present contract (" (principle "YAGNI") "), restated docstrings, placeholders and hardcoded results, ceremonial steps,
casts asserting unproved invariants, and compatibility paths without a consumer. Search references for
implementations and consumers; one implementation alone does not disprove a boundary or test seam. Compare
local conventions. Structural search locates casts and catch-and-rethrow; reachability requires reading callers.
Keep fail-closed checks at trust boundaries because another caller can reach them directly (" (principle "Complete mediation") "). Review comments
using the review skill, " (ref :skill "review" "Comment review") ", and retain rationale outside the diff.")
  (section "The false-positive trap"
    "Rules and examples may quote the wording they prohibit. Read the surrounding paragraph to distinguish a claim
from a named example; quotation marks or code fences alone do not settle the distinction.")
  (section "Cleaning a diff before review"
    "Inspect each changed hunk against the merge base for the code tells. Fix in-scope defects and report others.
This focused pass complements the whole-file prose scan and precedes review.")
  (section "Reporting a finding"
    "Cite the file and line, explain the missing fact or incorrect behavior, and propose a concrete replacement.
Apply prose cuts only when they preserve meaning; report changes that need the author's judgment."))
