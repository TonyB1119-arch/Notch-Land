import subprocess,re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
old_sh=open(f'{S}/u610/update610.sh').read(); base=f'{S}/fmt610'; new=f'{S}/fmt611'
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
    for k,(i1,i2,j1,j2) in enumerate(rs,1): lines.append(f"    hunk({f!r}, {J(al,i1,i2)!r}, {J(bl,j1,j2)!r}, 'p611 {f} {k}')")
    total+=len(rs)
body="# ====================== update 611 ======================\ndef p611_all():\n"+"\n".join(lines)+"\n"
for f in sorted(B-A): body+=f"    NEWFILE[{f!r}] = {rd(new,f)!r}\n"; print('new',f)
body+='\ngroup("611", p611_all)\n\n'
i=old_sh.index("# ====================== update 610 ======================"); j=old_sh.index("\nbad = [n for n in notes]")
sh=old_sh[:i]+"@@BODY@@"+old_sh[j:]
rp=[('HAS609 = "p609: a control that is on: its circle and its symbol" in rd("src/menubar.rs")','HAS610 = "p610: the glass that carries words" in rd("src/glasscap.rs")'),
('    HAS609 = False\nif not HAS609:\n    print("!! Update 609 isn\'t in your files yet. Run the 609 block first, then this one.")','    HAS610 = False\nif not HAS610:\n    print("!! Update 610 isn\'t in your files yet. Run the 610 block first, then this one.")'),
('"p610: the glass that carries words"; do','"p610: the glass that carries words" "p611: one thing a page can do"; do'),
('this part of 610 is there','this part of 611 is there'),('!! p610 could not apply:','!! p611 could not apply:'),('(610 only goes in whole)','(611 only goes in whole)'),
('print("p610 ok")','print("p611 ok")'),('version = "3.0.610"','version = "3.0.611"'),('update 610 was undone','update 611 was undone'),('== DONE: update 610 built','== DONE: update 611 built'),('# Dynamic Notch 3.0.610','# Dynamic Notch 3.0.611')]
for x,y in rp: assert sh.count(x)==1,(x,sh.count(x)); sh=sh.replace(x,y)
sh=sh.replace('/tmp/p610_','/tmp/p611_')
h="cat > /tmp/p611_notes.md <<'NOTES'\n# Dynamic Notch 3.0.611\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
sh=sh[:x]+open(f'{S}/u611/notes.md').read()+sh[y:]
print([l[:140] for l in sh.splitlines() if '610' in l])
open(f'{S}/u611/update611.sh','w').write(sh.replace("@@BODY@@",body)); print(total,'hunks')
