---
name: prompt-engineering
description: Use when authoring or revising project instructions, skills, commands, agents, or descriptions, or turning recurring mistakes into checks.
---

## Correct: repeated mistakes into checks

Classify recurring mistakes from commits, reverts, or review comments and choose the highest practical prevention layer: architecture, types, lint, tests, then documentation. Demonstrate that a new check fails on an actual historical mistake and passes on the corrected artifact.

## Reflect: session lessons into candidates

Review corrections, discovered procedures, and missed checks. Keep lessons likely to remain useful six months later; identify the destination skill and section for each. Present candidates with their evidence.

## No-prose: enforceable claims into checks

For each proposed rule, identify its consumer and the observable failure it prevents. Put mechanically decidable properties in the normal test, formatter, linter, or boundary checker. When generated output can be executed, scan its behavior: a whole-file regex may match an example or comment rather than a violation. Demonstrate a failing counterexample and a passing control. For judgment-based rules, name the decision and evidence a reviewer needs instead of claiming automation enforces it.

## Eval: blind comparison

Before the first authorized comparison, write down the metric, the predicted direction of its change, the per-case run count, and the decision rule, and do not change them after seeing results ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)). Also fix the cases and rubric. Include a representative failure and an unaffected control. Use an [A/A test](https://exp-platform.com/Documents/puzzlingOutcomesInControlledExperiments.pdf) with identical revisions across the two arms to measure the noise floor; set the threshold above it and call differences below the noise floor inconclusive. Count a difference only if it clears both. Follow "Running the groups" for the comparison. Hide arm identities from the grader and vary their order to reduce [LLM-as-a-judge biases](https://arxiv.org/abs/2306.05685). Hold runtime, model, and tools constant; report confounders and unmeasured claims.

## Authoring a skill, command, or agent

1. Read the request, current artifact, callers, and applicable runtime adapters. State the observed problem and the reader's desired action; preserve the existing interface and authorization boundaries.
2. Choose the narrowest location: always-loaded rules for universal, non-mechanical requirements; a skill for conditional procedures; a command for an explicit entry point; an agent for a distinct responsibility. Confirm the runtime supports each frontmatter field and tool before naming it.
3. Write concrete affirmative instructions, each naming what to do ([Tell Claude what to do instead of what not to do](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)); a manner you want to prevent gets the wording to use in its place. Write each rule as a named principle: declare it in the project's principle list with its name, what it demands, and why, then cite it with `(principle ...)`. State a rule that has no source as the user's preference. Give the reason where it changes a decision, state the triggering condition, and order steps where sequence matters. Fix the exact steps only where the operation is fragile, and give the goal and constraints where several approaches are valid ([Degrees of freedom](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)). Define inputs, expected output, and failure or stop conditions. Separate task data from instructions, and mark data that came from outside as untrusted ([OWASP LLM01 prompt injection](https://genai.owasp.org/llmrisk/llm01-prompt-injection/)).
4. Start a description with when to use the artifact and distinguish neighboring scopes. Keep a skill description within 200 bytes and its SKILL.md under 500 lines. Put conditional detail in linked references and say when to read each; a link alone does not load its contents. Link each reference directly from SKILL.md; a file reached only through another reference may be read partially ([References one level deep](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices)).
5. Use a small number of relevant examples only when they clarify a decision or output ([Use examples effectively](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)). For a rule about how to write, add a pair of a bad example and its corrected version. Mark examples as examples and cover a meaningful boundary without turning an example into a universal rule.
6. Check that Claude Code, Codex, and pi can follow the procedure through their adapters. Avoid depending on one runtime's tool name where an equivalent operation suffices. Inspect generated artifacts as well as source when packaging changes.
7. Reread the complete diff. Remove repeated rules, generic praise, placeholders, unsupported claims, and instructions that do not change a decision. Check references, names, byte and line budgets, and the repository's relevant validation; report what those checks cannot establish.

When the output should be prose, write the prompt as prose ([Match your prompt style to the output you want](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)). Apply model-specific advice to other runtimes only after checking it there.

## Writing always-loaded rules

Keep rules that apply across tasks and cannot be reliably enforced by a check. For each line ask what mistake would follow from removing it; remove lines that change no decision. Move conditional procedures into the skill that owns them, and reference resident contracts without duplicating them.

## When two rules appear to contradict

Read both rules and their governing authority. First check whether their actual conditions or scopes differ; preserve both when those conditions resolve the conflict. Otherwise apply the higher-priority instruction and report the remaining conflict. Change a rule only with authority to edit its owner; avoid inventing a distinction unsupported by the material.
