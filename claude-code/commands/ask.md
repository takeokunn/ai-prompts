---
argument-hint: [question]
description: Answer a question about the repository or diagnose a reported failure from evidence. Use when the user asks how or why something works or wants a root cause; read-only.
---

Answer the user's question from evidence. Leave files, version control, and memory unchanged; return memory
candidates instead.

## Choose the method

Classify each part of the question and follow the matching section of the investigation skill, at the depth its
"Rigor tiers" sets:

- How the code or configuration behaves now: "Explaining how code works", from the current source.
- Why it was built this way: "Answering why from history", from commits, pull requests, and review threads.
- Why something failed: "Diagnosing a failure", plus the steps below.
- Whether to adopt, release, or choose something, or how much it changes: state the criteria first, judge the
  status quo and at least one alternative against them, and test the leading answer as "Attacking the premise" describes.
  Report the strongest counter-argument that survived and each constraint the answer assumes (speed,
  compatibility, cost, deadline), so the user can overrule it.

Separate information a source states from assumptions and judgments ([ICD 203 analytic standards](https://archive.dni.gov/files/documents/ICD/ICD-203.pdf)). A claim
about runtime behavior that was only read stays inferred: run it in a scratch directory when that is cheap, and
otherwise name the run that would confirm it. Before saying something is absent or unused, follow "Tracing registration before concluding absence". For a library
or external contract, follow "Checking external claims".

## Diagnosis

1. Identify what actually ran (module or binary path, build identity, timestamp or hash) and compare it with the
   current source, including caches, install prefixes, and containers. When they differ, report the mismatch and
   stop.
2. Reproduce in a scratch directory outside the repository, and state whether the failure reproduced and how.
   Call a cause established only when changing that cause alone flips the outcome ([Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt));
   otherwise name the missing reproduction.
3. When several causes fit, list what each predicts, run the probe whose outcome separates them, and state which prediction could have failed ([Strong inference](https://pages.cs.wisc.edu/~markhill/science64_strong_inference.pdf), [Falsifiability](https://plato.stanford.edu/entries/popper/)).
4. Name every other site of the same mechanism. Recommend a fix and its risks without applying it.

A delegated question that returned no usable result is a gap, not a negative finding.
