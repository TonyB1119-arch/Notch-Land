# Update 625 holds 612 to 624 too: it goes on 611 to 624 (what is missing is added first, then what 625 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt625'"))      # tree, rd, make
sh=open(f'{S}/u624/update624.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M14="p624: as asked, more than once: the light never spills over a corner"
M15="p625: Apple's light, measured again as asked from two of its Control Centers"
g=open(f'{S}/fmt625/src/gfx/mod.rs').read()
assert g.count(M15)==1 and g.count(M14)==1,(g.count(M14),g.count(M15))
# (on 624 only what 625 adds: 624's own parts are not looked for again, as 625 changed some of them)
r('''print("== Adding 624")
group("624", p624_on_623)
''',f'''if "{M14}" not in rd("src/gfx/mod.rs"):
    print("== Adding 624")
    group("624", p624_on_623)
    # (625 changes some of the files that 624 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 625")
group("625", p625_on_624)
''')
r('Run again when 624 is in,','Run again when 625 is in,')
r(f'"{M14}"; do',f'"{M14}" "{M15}"; do')
r('!! p624 could not apply:','!! p625 could not apply:'); r('(624 only goes in whole)','(625 only goes in whole)')
r('print("p624 ok")','print("p625 ok")'); r('version = "3.0.624"','version = "3.0.625"'); r('update 624 was undone','update 625 was undone'); r('== DONE: update 624 built','== DONE: update 625 built'); r('# Dynamic Notch 3.0.624','# Dynamic Notch 3.0.625')
sh=sh.replace('/tmp/p624_','/tmp/p625_')
h="# Dynamic Notch 3.0.625\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u625/notes.md').read()+"\nAlso new since 611 (updates 612 to 624):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 625 ======================\n"+make(f'{S}/fmt624','p625_on_624','p625')
open(f'{S}/u625/update625.sh','w').write(sh.replace("@@BODY@@",body))
