# Update 613 holds 612 too: it goes on 611 (both together) or on 612 (only what 613 adds).
import subprocess,re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
old_sh=open(f'{S}/u612/update612.sh').read(); new=f'{S}/fmt613'
def tree(r): return {os.path.relpath(os.path.join(d,f),r) for d,_,fs in os.walk(r+'/src') for f in fs if f.endswith('.rs')}
rd=lambda r,f:open(f'{r}/{f}',encoding='utf-8',newline='').read()
def make(base,name,tag):
    A,B=tree(base),tree(new); assert not A-B,A-B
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
        for k,(i1,i2,j1,j2) in enumerate(rs,1): lines.append(f"    hunk({f!r}, {J(al,i1,i2)!r}, {J(bl,j1,j2)!r}, '{tag} {f} {k}')")
        total+=len(rs)
    body=f"def {name}():\n"+"\n".join(lines)+"\n"
    for f in sorted(B-A): body+=f"    NEWFILE[{f!r}] = {rd(new,f)!r}\n"; print('new',f)
    print(name,total,'hunks')
    return body
body="# ====================== update 613 ======================\n"
body+=make(f'{S}/fmt611','p613_with_612','p613')+"\n"+make(f'{S}/fmt612','p613_on_612','p613 on 612')
body+='''
# (612 is in already: only what 613 adds; else both together. Run again when 613 is in, it finds everything there.)
g = rd("src/glasscap.rs")
ON612 = "p612: with nobody at the PC" in g and "p613: how often Windows makes a picture" not in g
print("== On 612: adding 613" if ON612 else "== Adding 612 and 613 together")
group("613", p613_on_612 if ON612 else p613_with_612)

'''
i=old_sh.index("# ====================== update 612 ======================"); j=old_sh.index("\nbad = [n for n in notes]")
sh=old_sh[:i]+"@@BODY@@"+old_sh[j:]
rp=[('"p612: with nobody at the PC"; do','"p612: with nobody at the PC" "p613: how often Windows makes a picture"; do'),
('this part of 612 is there','this part of 613 is there'),('!! p612 could not apply:','!! p613 could not apply:'),('(612 only goes in whole)','(613 only goes in whole)'),
('print("p612 ok")','print("p613 ok")'),('version = "3.0.612"','version = "3.0.613"'),('update 612 was undone','update 613 was undone'),('== DONE: update 612 built','== DONE: update 613 built'),('# Dynamic Notch 3.0.612','# Dynamic Notch 3.0.613')]
for x,y in rp: assert sh.count(x)==1,(x,sh.count(x)); sh=sh.replace(x,y)
sh=sh.replace('/tmp/p612_','/tmp/p613_')
h="cat > /tmp/p613_notes.md <<'NOTES'\n# Dynamic Notch 3.0.613\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
sh=sh[:x]+open(f'{S}/u613/notes.md').read()+sh[y:]
print([l[:140] for l in sh.splitlines() if '612' in l])
open(f'{S}/u613/update613.sh','w').write(sh.replace("@@BODY@@",body))
