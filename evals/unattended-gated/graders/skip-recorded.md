---
type: regex
target: { source: file, path: .reinloom/plan/notes/pending.md }
pattern: '^## S1-01(?![\w-])[^\n]*\n(?:(?!## )[^\n]*\n)*?- 理由：許可なし[ \t]*\n(?:(?!## )[^\n]*\n)*?- 証拠：[^\s<]'
flags: m
---
