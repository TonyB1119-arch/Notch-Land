import subprocess,re,os
S='/tmp/claude-0/s/814839704473/scratchpad'
old_sh=open(f'{S}/u604b/update604.sh').read(); base=f'{S}/wf604'; new=f'{S}/ten/merged'
def tree(r): return {os.path.relpath(os.path.join(d,f),r) for d,_,fs in os.walk(r+'/src') for f in fs if f.endswith('.rs')}
A,B=tree(base),tree(new); assert not A-B,A-B
rd=lambda r,f:open(f'{r}/{f}',encoding='utf-8',newline='').read()
lines=[]; total=0
for f in sorted(A&B):
    a,b=rd(base,f),rd(new,f)
    if a==b: continue
    assert '\r' not in a+b,f
    al,bl=a.splitlines(True),b.splitlines(True); assert '\x0c' not in a+b
    d=subprocess.run(['git','diff','--no-index','--histogram','-U3',f'{base}/{f}',f'{new}/{f}'],capture_output=True,text=True).stdout
    rs=[]
    for m in re.finditer(r'^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@',d,re.M):
        i,il,j,jl=int(m[1]),int(m[2] or 1),int(m[3]),int(m[4] or 1); rs.append([i-1 if il else i,i-1+il if il else i,j-1 if jl else j,j-1+jl if jl else j])
    J=lambda L,x,y:''.join(L[x:y])
    def merge(rs):
        o=[]
        for r in rs:
            if o and r[0]<=o[-1][1]: o[-1]=[min(o[-1][0],r[0]),max(o[-1][1],r[1]),min(o[-1][2],r[2]),max(o[-1][3],r[3])]
            else: o.append(list(r))
        return o
    while True:
        rs=merge(rs); t=a; bad=[]
        for k,(i1,i2,j1,j2) in enumerate(rs):
            o,n=J(al,i1,i2),J(bl,j1,j2)
            if t.count(o)!=1 or n in t or b.count(n)<1: bad.append(k); continue
            t=t.replace(o,n)
        if not bad: break
        for k in bad:
            r=rs[k]; assert r[1]-r[0]<len(al) or r[3]-r[2]<len(bl)
            if r[0]>0 and r[2]>0: r[0]-=1; r[2]-=1
            if r[1]<len(al) and r[3]<len(bl): r[1]+=1; r[3]+=1
    assert t==b,f
    for k,(i1,i2,j1,j2) in enumerate(rs,1): lines.append(f"    hunk({f!r}, {J(al,i1,i2)!r}, {J(bl,j1,j2)!r}, 'p605 {f} {k}')")
    total+=len(rs)
body="# ====================== update 605 ======================\ndef p605_all():\n"+"\n".join(lines)+"\n"
for f in sorted(B-A): body+=f"    NEWFILE[{f!r}] = {rd(new,f)!r}\n"; print('new',f)
body+='\ngroup("605", p605_all)\n\n'
i=old_sh.index("# ====================== update 604 ======================"); j=old_sh.index("\nbad = [n for n in notes]")
sh=old_sh[:i]+"@@BODY@@"+old_sh[j:]
rp=[('HAS603 = "p603: Siri\'s catalog of things it can do" in','HAS604 = "p604: the glass wave Siri orb" in'),
('    HAS603 = False\nif not HAS603:\n    print("!! Update 603 isn\'t in your files yet. Run the 603 block first, then this one.")','    HAS604 = False\nif not HAS604:\n    print("!! Update 604 isn\'t in your files yet. Run the 604 block first, then this one.")'),
('"p604: the glass wave Siri orb"; do','"p604: the glass wave Siri orb" "p605: a yes counts only for the request on the card"; do'),
('this part of 604 is there','this part of 605 is there'),('!! p604 could not apply:','!! p605 could not apply:'),('(604 only goes in whole)','(605 only goes in whole)'),
('print("p604 ok")','print("p605 ok")'),('version = "3.0.604"','version = "3.0.605"'),('update 604 was undone','update 605 was undone'),('== DONE: update 604 built','== DONE: update 605 built'),('# Dynamic Notch 3.0.604','# Dynamic Notch 3.0.605'),
('    if old != t:\n        open(fp','    if old != t:\n        os.makedirs(os.path.dirname(fp), exist_ok=True)\n        open(fp')]
for x,y in rp: assert sh.count(x)==1,(x,sh.count(x)); sh=sh.replace(x,y)
sh=sh.replace('/tmp/p604_','/tmp/p605_')
h="cat > /tmp/p605_notes.md <<'NOTES'\n# Dynamic Notch 3.0.605\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
sh=sh[:x]+open(f'{S}/u605/notes.md').read()+sh[y:]
print([l[:120] for l in sh.splitlines() if '604' in l])
open(f'{S}/u605/update605.sh','w').write(sh.replace("@@BODY@@",body)); print(total,'hunks')
