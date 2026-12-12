---
name: performance-benchmarking
description: "Use when producing or judging performance numbers: benchmarks, speedup or regression claims, noise floor, naming the limiter from a profile, CI gates, and comparing stochastic runs."
---

## Before measuring

State the decision, workload, adoption thresholds, and no-regression conditions before measuring. Run an [A/A test](https://exp-platform.com/Documents/puzzlingOutcomesInControlledExperiments.pdf) (identical code in both arms) to establish the noise floor for this harness, machine, and workload. A difference below that floor is unmeasured, not proof of no effect.

## Protocol

Confirm the benchmark loads rebuilt workspace sources, the fixture reaches the intended branch, and every sample produces the expected output signature. Report median paired differences and win counts. Reset instrumentation and use the build system to load instrumented sources; use one worker when counters are process-global. Use a timeout with a kill grace for processes that can ignore termination.

Use representative inputs. Record versions, machine, sample count, warmup, process topology, ordering, and uncertainty. Alternate paired A/B and B/A runs to reduce drift; reproduce the direction across runs.

## Choosing the metric

When timing is too noisy, report a stable count as the measured outcome and timing as an indicator. Validate any caller-supplied wait budget as finite and positive; cover invalid and non-finite inputs.

Choose the metric that answers the decision: wall-clock time for user latency, throughput for volume, and allocation, subprocess, or operation counts for deterministic contracts. Record tradeoffs rather than converting a faster allocation count into a latency claim.

## Naming the limiter

Profile the representative workload and name the observed limiting resource and hot path before proposing an optimization. For each candidate resource check utilization, saturation, and errors ([USE method](https://www.brendangregg.com/usemethod.html)) before naming it the limiter. A profile shows where time or allocation is spent under that workload; it does not establish performance elsewhere.

## Comparing stochastic arms

Use [Common random numbers](https://econpapers.repec.org/article/inmormnsc/v_3a38_3ay_3a1992_3ai_3a6_3ap_3a884-908.htm): generate scenarios from fixed seeds, run each arm on the same scenarios, and report paired differences, sample count, and uncertainty. Increase the sample when rare events or a heavy tail can change the conclusion; treat an effect obscured by noise as inconclusive.

## Gating

Use advisory status by default unless a gate is explicitly required. Investigate advisory regressions and record their non-blocking status. Record rejected candidates and their measured numbers.

Declare metric direction, threshold, uncertainty policy, and invalid-result behavior in advance. An interval crossing the threshold is inconclusive; a missing required interval is invalid. For aggregate reports validate a manifest of expected nonempty rows before calculating the aggregate. A required gate needs an explicit owner decision for a tradeoff.

## Wording the claim

Report the workload, versions, output representation, environment, samples, noise floor, uncertainty, and known limitations beside the result. State what a speedup is measured against and give the base case's absolute time ([Hoefler and Belli rule 1](https://htor.inf.ethz.ch/publications/img/hoefler-scientific-benchmarking.pdf)). Scope comparisons to the implementations and equivalent work measured. Record negative results with the change, measurement, and evidence needed to retry; identify the mechanism or say it is unknown.

## Reporting a performance issue

For parallel results report requested and effective worker counts and verify the parallel path ran. When the speedup falls short of the worker count, report the serial share before blaming the parallel path ([Amdahl's law](https://www3.cs.stonybrook.edu/~rezaul/Spring-2012/CSE613/reading/Amdahl-1967.pdf)). Compare skewed and even workloads with output equivalence and uncertainty. Preserve required output order by collecting results at original indices. Rate-limit expensive polling separately from cheap probes and defer it until any grace period expires.

Describe the observed slowdown, expected behavior, reproducible workload, environment, measurements, and profiler evidence naming the limiter. Separate observations from hypotheses and identify missing data.
