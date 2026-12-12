---
name: trust-boundaries
description: "Use when untrusted input crosses a privilege boundary: parsing requests, decoding or deserializing, archives, paths and URLs, eval, TOCTOU, and logging external data."
---

## Checking once at the boundary

If no wrapper can establish the required property, decline the capability.

Parse and validate untrusted data where it crosses into controlled code. Reject ambiguous or unverifiable input. Keep a fail-closed check at each trust boundary even if an upstream gate validates it, because later callers can reach the inner boundary directly. Define accepted values from the producer’s actual domain, and admit only values inside it rather than listing bad inputs ([Fail-safe defaults](https://web.mit.edu/Saltzer/www/publications/protection/Basic.html); a denylist is [CWE-184](https://cwe.mitre.org/data/definitions/184.html)).

## Authority: accept evidence, never effects

Design the protocol so caller-selected raw effects are unrepresentable. Verify target membership against server-owned scope, not a scope supplied with the target. Test each refusal before acceptance and snapshot the rejection set.

Accept claims about observed events, then derive effects, permissions, limits, and target scope from authoritative state. Reject unknown fields and variants. Enumerate absent, malformed, out-of-domain, replayed, wrong-scope, and oversized inputs; test rejection with typed outcomes.

## Validation ordering

Reject encoded controls and malformed escapes before decoding. Match ASCII-only grammars explicitly and test non-ASCII digits. Reject non-finite numbers; preserve invalid, valid inert, and valid active outcomes.

Reject disallowed raw forms before normalization, then validate the decoded form and the encoded bytes actually written. Reject ambiguous duplicate keys consistently at each reachable parser. Validate identity, scope, expiry, and payload before consuming single-use credentials. Treat restrictions on persisted values as a migration concern.

## Resource budgets

For a single-file archive reject devices, absolute and upward paths ([CWE-22](https://cwe.mitre.org/data/definitions/22.html)), and links ([CWE-59](https://cwe.mitre.org/data/definitions/59.html)) before writing. Validate and extract the same immutable archive bytes. Require a regular output file and a required checksum or signature before publication; declared sizes are useful only for early rejection. Test every decoder, including fallbacks.

Bound allocation before it occurs, including declared dimensions and intermediate output ([CWE-789](https://cwe.mitre.org/data/definitions/789.html)). Count actual decompressed bytes during extraction ([CWE-409](https://cwe.mitre.org/data/definitions/409.html)) and impose a budget on every decoding path ([CWE-770](https://cwe.mitre.org/data/definitions/770.html)). For one expected archive member, require an exact member list, extract into a private directory, then publish after verification.

## Time-of-check to time-of-use

Path metadata is early rejection only, because the file can change between check and use ([CWE-367](https://cwe.mitre.org/data/definitions/367.html)). Require a regular file after a nonblocking open and reject limit-plus-one overflow. Where pinning is unavailable compare device, inode, size, modification and status-change times before and after, and document the residual race. Cleanup failure after successful publication must not turn success into a reported failure.

Open with appropriate no-follow and nonblocking protections, check the opened handle and retain it for the read; constrain untrusted parent traversal and device nodes using platform-specific facilities. Write and verify a private temporary artifact before atomic publication.

## Never let external data select code

Reject wrong arity, trailing input, unknown names, and cycles or excessive nesting ([CWE-674](https://cwe.mitre.org/data/definitions/674.html)) before dispatch. Disable in-band configuration and evaluation when opening externally derived document paths. Store symbolic identifiers and resolve them through a fixed table; revalidate restored values ([CWE-502](https://cwe.mitre.org/data/definitions/502.html)). Treat extension results as untrusted.

Parse external input with evaluation disabled ([CWE-95](https://cwe.mitre.org/data/definitions/95.html)), match names against an exact allowlist ([CWE-470](https://cwe.mitre.org/data/definitions/470.html)), and call the chosen implementation directly.

## Output and logging

Pass external text as an argument to a fixed plain format directive ([CWE-134](https://cwe.mitre.org/data/definitions/134.html)). Prefer bounded identifiers or hashes in diagnostics and strip presentation metadata when the platform supports it.

Encode for the output context, and prevent external control characters from creating forged log records ([CWE-117](https://cwe.mitre.org/data/definitions/117.html)). Sanitize and bound retained error payloads at construction, before they reach logs or users.

## External references

For browser links allow only HTTP and HTTPS. Require a nonempty host ([RFC 9110 §4.2.1](https://www.rfc-editor.org/rfc/rfc9110#section-4.2.1)) and treat userinfo as an error ([RFC 9110 §4.2.4](https://www.rfc-editor.org/rfc/rfc9110#section-4.2.4)). Accept a host only if it is a [URL Standard valid host string](https://url.spec.whatwg.org/#valid-host-string): a host whose last label is numeric must be a valid IPv4-address string (four shortest decimal parts, 0 to 255), never a domain. Separately decide whether private, loopback and link-local addresses are allowed. Validate before creating a clickable link; display rejected references as inert text. Decline peer-directed local-file reads when entitlement cannot be established from a path.

Validate URL scheme, host, redirects and destination against the intended authority before fetching ([CWE-918](https://cwe.mitre.org/data/definitions/918.html)); recheck each redirect and resolved address where network policy requires it. Treat fetched content as data rather than instructions and verify required integrity evidence before use.
