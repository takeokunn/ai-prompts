---
name: experimentation
description: "Use when comparing conditions by measurement: eval, benchmark, speedup or regression claims, staged rollout, and a long run's metrics against control limits."
---

## Registering the experiment

Record an immutable registration before measuring ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/); edits start a new experiment):

- Hypothesis, predicted result, and falsifying observation ([Falsifiability](https://plato.stanford.edu/entries/popper/)).
- Metric, measurement procedure, and improving direction.
- Decision rule, validity criteria, and threshold above the noise floor from "Measuring the noise floor".
- Single isolated variable under test, sample count or duration, and early-stop rules.

Judge outcomes against the real goal; report metric gaming without lowering thresholds ([Goodhart's law](https://www.rba.gov.au/publications/rdp/1983/pdf/rdp8301.pdf)).

## Agent efficiency experiments

For agent efficiency, prioritize daily accepted original requests with no increase in total operator time. Use 31 complete days for the monthly baseline and compare reset periods separately. Report missing observations, wait for quota recovery before adding optional checks, count overlap once within a timing category, and report p95 and incomplete work.

## Overall adoption

- Before measuring, assign each original request an anonymous ID and register its completion criteria, type and difficulty. Fix the control and trial week order and reverse it in a separately registered repeat ([Preregistration](https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500/)). Count each request once across agents, splits, merges and retries ([Goodhart's law](https://www.rba.gov.au/publications/rdp/1983/pdf/rdp8301.pdf)). Keep withdrawn, failed and unfinished requests in the population. Acceptance requires independent verification and any human approval already required. Do not add approval requirements.
- Use Japan-time calendar days. Match weekdays by request type, difficulty, intake count and reset period, using distinct work in each week. Compare seven days and at least 30 requests per group. Isolate environments and keep each request under its intake condition. Match load by intake date and count results by final acceptance date, allowing acceptance across days within a group. Keep work unfinished at the week boundary in that week. Defer judgment if intake is insufficient, one group alone resets, work carries across conditions or backlog is pushed through. Mark unmeasured when carryover effects cannot be separated.
- Observe reopenings for seven days after the comparison, up to 21 days total. Count reopened requests as rework and exclude their initial acceptances. Use existing records with operator consent to measure attributable active time for review, input, approval, recovery, measurement and maintenance. Split intervals at day boundaries and take the union of concurrent intervals. Treat missing records as unmeasured. Never substitute reply counts or waiting time, or introduce constant monitoring or repeated manual entry.
- Call the change an overall candidate only if average daily acceptances rise by at least 10%, seven-day total operator milliseconds do not increase, and rework rate, required checks, serious defects, time-to-acceptance p95 and the quota budget do not worsen. A rise from 40 to 44 acceptances with p95 rising from 10 to 11 minutes fails this gate. Never treat unknowns as zero. Check the origin of approval requests and available records first. Test one change at the largest source of delay. Findings from local comparisons are local candidates. Report candidates, rejected changes or unmeasured results. Do not automatically apply candidates or send results externally.

## Local throughput and consumption

- Use a Reinloom stream as the unit for auxiliary diagnostics. Record and match the revision, model, reasoning effort, task set, checks and reset period. Vary one factor ([Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt)). Pair tasks by type and reverse the order daily. Measure each condition for at least seven days and 30 tasks. Close as unmeasured at day 14 if observations are insufficient. If an isolated environment is unavailable, record the unmet condition and reject the comparison. Exclude pairs with a reset in only one group and report both exclusion counts.
- Keep independent verification unchanged and withhold expected answers from implementers and independent verifiers ([Holdout scenarios](https://factory.strongdm.ai/)). Record consumption and rework for every task. Reject regressions in verified fraction or rework per task, or an increase over 5% in response-latency p95. Report the comparison as unmeasured and rule it out as a local candidate if either group has zero verified results or lacks required observations, or if the conditions do not match.
- Count all consumption per verified result. A local candidate needs at least 10% more verified results per hour without higher consumption per result, or at least 10% lower consumption per result without lower throughput.
- Separate cached reads, fresh input, cache creation and output over 31 complete days in Japan time. Report reset periods separately. Never infer charges from token totals or sustained capacity from a snapshot. Keep the existing allocation and limit optional verification to observed quota recovery.

## Local elapsed-time comparison

- Measure from first intake to independent acceptance using the same clock in milliseconds. Carry retries forward from first intake and include setup, external waits, approval waits, review and rework. Report time that machines alone could shorten separately. Union overlaps within one category, mark overlaps between different categories as overlapping and gaps as unclassified. Do not sum parallel task durations. Report the count and time waiting for unfinished requests separately from the completed latency sample.
- Compare at least 30 matched tasks per group over 7–14 days and hold judgment if the sample is too small. Take the middle value (mean of the middle two when even) for median and rank ceiling(0.95 × sample size) for p95. Evaluate quality against the registered non-inferiority margin ([Non-inferiority trial](https://en.wikipedia.org/wiki/Non-inferiority_trial)). Report a local speedup only when median time falls by at least 10%, p95 does not rise, completion rate and quality do not decline, consumption per verified task does not rise, and required checks are unchanged. This elapsed-time result has its own criterion, independent of throughput or consumption gains.

## Measuring the noise floor

Run an identical-revision [A/A test](https://exp-platform.com/Documents/puzzlingOutcomesInControlledExperiments.pdf) on the target harness, machine, and workload: differences within it are unmeasured, and an interval excluding 0 flags harness or judge bias.

## Running the groups

Verify rebuilt sources load, fixtures hit target branches, and output signatures match. Record environment, sample size, warmup, topology, and uncertainty. Interleave `base, head, base` against drift, share fixed-seed inputs across arms ([Common random numbers](https://econpapers.repec.org/article/inmormnsc/v_3a38_3ay_3a1992_3ai_3a6_3ap_3a884-908.htm)), serialize global counters, enforce kill-grace timeouts, and report paired median deltas and win counts.

## Choosing the metric

Match metric to decision: wall time for latency, throughput for volume, and deterministic allocation/operation counts when timing is noisy (validating positive finite wait budgets). Profile representative workloads first, bounding gains by hot-path share ([Amdahl's law](https://www3.cs.stonybrook.edu/~rezaul/Spring-2012/CSE613/reading/Amdahl-1967.pdf)) and cross-checking steady concurrency = throughput * latency ([Little's law](https://people.cs.umass.edu/~emery/classes/cmpsci691st/readings/OS/Littles-Law-50-Years-Later.pdf)).

## Deciding

Compute the 95% bootstrap interval of the improving difference against pooled base runs: lower bound > 0 adopts, upper bound < 0 reverts, else inconclusive (treated as unknown). Claim no-regression via a [Non-inferiority trial](https://en.wikipedia.org/wiki/Non-inferiority_trial) (lower bound > registered `-delta`; add samples when <= `-delta` without revert). Pool cases sharing a hypothesis, validate aggregate manifests, and require owner sign-off on blocking tradeoffs.

## Checking a surprising result

Audit harness, fixture, metric definition, and data before trusting extreme results ([Twyman's law](https://exp-platform.com/Documents/TwymansLaw.pdf)), rerunning identical probes first.

## Reusing a holdout

Split holdouts into an observable validation set and a pass-count-only test set capped at three queries by default, regenerating via a fresh subagent when spent and rerunning both sets after final edits ([Reusable holdout](https://arxiv.org/abs/1506.02629)).

## Staging a change

Isolate one change class per stage and measure across registered days so shifts map to one cause ([Method of difference](https://www.gutenberg.org/cache/epub/27942/pg27942.txt)).

## Monitoring a run

Plot per-round metrics via `control-chart.py` against limits fixed from the first 10 rounds of each model interval ([Control chart](https://www.itl.nist.gov/div898/handbook/pmc/section3/pmc31.htm)). On out-of-bounds special causes, halt adoption and queue investigation in `pending.md`.

## Wording the claim

Report workload, versions, representation, environment, sample size, noise floor, uncertainty, and baseline absolute time ([Hoefler and Belli rule 1](https://htor.inf.ethz.ch/publications/img/hoefler-scientific-benchmarking.pdf)). Record negative results with retry evidence, verify effective worker parallelism, and separate slowdown observations from hypotheses.
