import subprocess,re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
old_sh=open(f'{S}/u609/update609.sh').read(); base=f'{S}/fmt609'; new=f'{S}/fmt610'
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
    for k,(i1,i2,j1,j2) in enumerate(rs,1): lines.append(f"    hunk({f!r}, {J(al,i1,i2)!r}, {J(bl,j1,j2)!r}, 'p610 {f} {k}')")
    total+=len(rs)
body="# ====================== update 610 ======================\ndef p610_all():\n"+"\n".join(lines)+"\n"
for f in sorted(B-A): body+=f"    NEWFILE[{f!r}] = {rd(new,f)!r}\n"; print('new',f)
body+='\ngroup("610", p610_all)\n\n'
i=old_sh.index("# ====================== update 609 ======================"); j=old_sh.index("\nbad = [n for n in notes]")
sh=old_sh[:i]+"@@BODY@@"+old_sh[j:]
rp=[('HAS608 = "p608: how the rows between two lines" in rd("src/menubar.rs")','HAS609 = "p609: a control that is on: its circle and its symbol" in rd("src/menubar.rs")'),
('    HAS608 = False\nif not HAS608:\n    print("!! Update 608 isn\'t in your files yet. Run the 608 block first, then this one.")','    HAS609 = False\nif not HAS609:\n    print("!! Update 609 isn\'t in your files yet. Run the 609 block first, then this one.")'),
('"p609: how much white the glass has"; do','"p609: a control that is on: its circle and its symbol" "p610: the glass that carries words"; do'),
('this part of 609 is there','this part of 610 is there'),('!! p609 could not apply:','!! p610 could not apply:'),('(609 only goes in whole)','(610 only goes in whole)'),
('print("p609 ok")','print("p610 ok")'),('version = "3.0.609"','version = "3.0.610"'),('update 609 was undone','update 610 was undone'),('== DONE: update 609 built','== DONE: update 610 built'),('# Dynamic Notch 3.0.609','# Dynamic Notch 3.0.610')]
for x,y in rp: assert sh.count(x)==1,(x,sh.count(x)); sh=sh.replace(x,y)
sh=sh.replace('/tmp/p609_','/tmp/p610_')
h="cat > /tmp/p610_notes.md <<'NOTES'\n# Dynamic Notch 3.0.610\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
sh=sh[:x]+open(f'{S}/u610/notes.md').read()+sh[y:]
print([l[:140] for l in sh.splitlines() if '609' in l])
open(f'{S}/u610/update610.sh','w').write(sh.replace("@@BODY@@",body)); print(total,'hunks')
