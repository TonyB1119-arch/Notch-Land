# Update 627 holds 612 to 626 too: it goes on 611 to 626 (what is missing is added first, then what 627 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt627'"))      # tree, rd, make
sh=open(f'{S}/u626/update626.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M15="p625: Apple's light, measured again as asked from two of its Control Centers"
M16="p626: a panel's glass, its words and the blur behind it come and go as one"
M17="p627: Apple's own rim again, light and dark, as asked: the light never past the edge in any of its pictures, nor here."
g,m=(open(f'{S}/fmt627/src/{f}').read() for f in ('gfx/mod.rs','menubar.rs'))
assert g.count(M15)==1 and m.count(M16)==1 and g.count(M17)==1,(g.count(M15),m.count(M16),g.count(M17))
# (on 626 only what 627 adds: 626's own parts are not looked for again, as 627 changed some of them)
r('''print("== Adding 626")
group("626", p626_on_625)
''',f'''if "{M16}" not in rd("src/menubar.rs"):
    print("== Adding 626")
    group("626", p626_on_625)
    # (627 changes some of the files that 626 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 627")
group("627", p627_on_626)
''')
r('Run again when 626 is in,','Run again when 627 is in,')
r(f'"{M15}" "{M16}"; do',f'"{M15}" "{M16}" "{M17}"; do')
r('!! p626 could not apply:','!! p627 could not apply:'); r('(626 only goes in whole)','(627 only goes in whole)')
r('print("p626 ok")','print("p627 ok")'); r('version = "3.0.626"','version = "3.0.627"'); r('update 626 was undone','update 627 was undone'); r('== DONE: update 626 built','== DONE: update 627 built'); r('# Dynamic Notch 3.0.626','# Dynamic Notch 3.0.627')
sh=sh.replace('/tmp/p626_','/tmp/p627_')
h="# Dynamic Notch 3.0.627\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u627/notes.md').read()+"\nAlso new since 611 (updates 612 to 626):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 627 ======================\n"+make(f'{S}/fmt626','p627_on_626','p627')
open(f'{S}/u627/update627.sh','w').write(sh.replace("@@BODY@@",body))
