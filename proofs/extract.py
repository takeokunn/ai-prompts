"""Translate the (rule ...) forms of the prompt sources into Lean data."""
import re,sys,pathlib
TOK=re.compile(r'"(?:\\.|[^"\\])*"|[()]|[^\s()"]+',re.S)
def read(text):
    out=[[]]
    for t in TOK.findall(text):
        if t=='(': out.append([])
        elif t==')': x=out.pop(); out[-1].append(x)
        else: out[-1].append(t)
    assert len(out)==1; return out[0]
def walk(x):
    if isinstance(x,list):
        if x[:1]==['rule']: yield x
        for y in x: yield from walk(y)
def rule(r):
    i,keys=2,[]
    while i+1<len(r) and isinstance(r[i],str) and r[i][0]==':': keys.append(r[i]); i+=2
    if any(isinstance(x,str) and x[0]==':' for x in r[i:]) or len(set(keys))!=len(keys) \
            or not {':action',':verdict'}<=set(keys)<={':action',':verdict',':when',':overrides'}: sys.exit(f'extract.py: rule {r[1]}: bad keys {keys}')
    return r
def plist(xs): return {xs[i]:xs[i+1] for i in range(0,len(xs)-1,2) if isinstance(xs[i],str) and xs[i][0]==':'}
src=pathlib.Path(sys.argv[1]); proj=plist(read((src/'project.lisp').read_text())[0][1:])
S=lambda s:s.replace(':','').replace('-','_')
q=lambda s:'«'+S(s)+'»'
load=lambda d:[r for f in sorted(d.rglob('*.lisp')) for r in map(rule,walk(read(f.read_text())))]
rules=load(src); old=load(pathlib.Path(sys.argv[2])) if len(sys.argv)>2 else []
o=['namespace Policy']
def ind(n,cs): 
    o.append(f'inductive {n} | '+' | '.join(q(c) for c in cs)+' deriving DecidableEq, Repr')
    o.append(f'def {n}.all : List {n} := ['+', '.join('.'+q(c) for c in cs)+']')
    o.append(f'theorem {n}.mem_all (x : {n}) : x ∈ {n}.all := by cases x <;> decide')
dims=proj[':dimensions']; ind('Action',proj[':actions'])
for d in dims: ind('D_'+S(d[0]),d[1:])
o.append('structure Ctx where'); o+= [f'  {q(d[0])} : D_{S(d[0])}' for d in dims]; o.append('  deriving DecidableEq, Repr')
o.append('inductive Verdict | allow | ask | forbid deriving DecidableEq, Repr')
o.append('structure Rule where\n  id : Nat\n  name : String\n  action : Action\n  applies : Ctx → Bool\n  verdict : Verdict\n  overrides : List Nat')
def emit(label,rs):
    names=[r[1].strip('"') for r in rs]; assert len(set(names))==len(names)
    o.append(f'def {label} : List Rule := [')
    rows=[]
    for k,r in enumerate(rs):
        p=plist(r[2:]); conds=[]
        for w in p.get(':when',[]): conds.append('('+' || '.join(f'decide (c.{q(w[0])} = .{q(v)})' for v in w[1:])+')')
        ov=[str(names.index(x.strip('"'))) for x in p.get(':overrides',[])]
        rows.append(f'  ⟨{k}, "{names[k]}", .{q(p[":action"])}, fun c => {" && ".join(conds) or "let _ := c; true"}, .{S(p[":verdict"])}, [{", ".join(ov)}]⟩')
    o.append(',\n'.join(rows)+']')
emit('rules',rules); emit('oldRules',old)
# contexts for one action: every value of the dimensions its rules mention, the first value elsewhere
o.append('def ctxs : Action → List Ctx')
for a in proj[':actions']:
    used={w[0] for r in rules+old if plist(r[2:])[':action']==a for w in plist(r[2:]).get(':when',[])}
    vs=[('D_'+S(d[0])+'.all') if d[0] in used else '[.'+q(d[1])+']' for d in dims]
    body='[⟨'+', '.join(f'x{i}' for i in range(len(dims)))+'⟩]'
    for i in reversed(range(len(dims))): body=f'{vs[i]}.flatMap fun x{i} => {body}'
    o.append(f'  | .{q(a)} => {body}')
o.append('end Policy'); print('\n'.join(o))
