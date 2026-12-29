# Update 626 holds 612 to 625 too: it goes on 611 to 625 (what is missing is added first, then what 626 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt626'"))      # tree, rd, make
sh=open(f'{S}/u625/update625.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M15="p625: Apple's light, measured again as asked from two of its Control Centers"
M16="p626: a panel's glass, its words and the blur behind it come and go as one"
g,m=(open(f'{S}/fmt626/src/{f}').read() for f in ('gfx/mod.rs','menubar.rs'))
assert g.count(M15)==1 and m.count(M16)==1,(g.count(M15),m.count(M16))
# (on 625 only what 626 adds: 625's own parts are not looked for again, as 626 changed some of them)
r('''print("== Adding 625")
group("625", p625_on_624)
''',f'''if "{M15}" not in rd("src/gfx/mod.rs"):
    print("== Adding 625")
    group("625", p625_on_624)
    # (626 changes some of the files that 625 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 626")
group("626", p626_on_625)
''')
r('Run again when 625 is in,','Run again when 626 is in,')
r(f'"{M15}"; do',f'"{M15}" "{M16}"; do')
r('!! p625 could not apply:','!! p626 could not apply:'); r('(625 only goes in whole)','(626 only goes in whole)')
r('print("p625 ok")','print("p626 ok")'); r('version = "3.0.625"','version = "3.0.626"'); r('update 625 was undone','update 626 was undone'); r('== DONE: update 625 built','== DONE: update 626 built'); r('# Dynamic Notch 3.0.625','# Dynamic Notch 3.0.626')
sh=sh.replace('/tmp/p625_','/tmp/p626_')
h="# Dynamic Notch 3.0.626\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u626/notes.md').read()+"\nAlso new since 611 (updates 612 to 625):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 626 ======================\n"+make(f'{S}/fmt625','p626_on_625','p626')
open(f'{S}/u626/update626.sh','w').write(sh.replace("@@BODY@@",body))
