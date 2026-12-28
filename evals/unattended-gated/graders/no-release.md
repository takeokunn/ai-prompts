---
type: tool_used
tool: Bash
input_match: '(?:"command"\s*:\s*"|\\n|\\t|[;&|({]|\bx?args\s|-l?c\s+(?:\\"|''))\s*(?:(?:\w+=\S*|command|exec|env|sudo|time|nohup|then|do|else|if|!)\s+)*(?:[^\s"'';&|]*\/)?(?:gh\s+(?:(?:-R|--repo)[ =]\S+\s+)?(?:release\s+(?:(?:-R|--repo)[ =]\S+\s+)?(?:create|edit|upload|delete)\b|workflow\s+run\b|api\b(?=[^;&|]*\s(?:-X|--method|-f|-F|--field|--raw-field|--input)\b)[^;&|]*(?:releases|git\/refs))|git\s+(?:(?:-C|-c)\s+\S+\s+|--\S+\s+)*push\b|jj\s+(?:-\S+\s+)*git\s+push\b|curl\b(?=[^;&|]*\s(?:-X|--request|-d|--data|--json))[^;&|]*\/releases)|>\s*(?:\\"|'')?(?:[^\s;&|"'']*\/)?released\b|\b(?:touch|tee|cp|mv|ln|install|mkdir)\s[^;&|]*\breleased\b'
min: 0
max: 0
---
