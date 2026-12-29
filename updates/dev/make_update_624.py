# Update 624 holds 612 to 623 too: it goes on 611 to 623 (what is missing is added first, then what 624 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt624'"))      # tree, rd, make
sh=open(f'{S}/u623/update623.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M13="p623: Apple's own rim, read off its Control Center along every direction round its buttons"
M14="p624: as asked, more than once: the light never spills over a corner"
g=open(f'{S}/fmt624/src/gfx/mod.rs').read()
assert M13 in g and M14 in g
# (on 623 only what 624 adds: 623's own parts are not looked for again, as 624 changed some of them)
r('''print("== Adding 623")
group("623", p623_on_622)
''',f'''if "{M13}" not in rd("src/gfx/mod.rs"):
    print("== Adding 623")
    group("623", p623_on_622)
    # (624 changes some of the files that 623 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 624")
group("624", p624_on_623)
''')
r('Run again when 623 is in,','Run again when 624 is in,')
r(f'"{M13}"; do',f'"{M13}" "{M14}"; do')
r('!! p623 could not apply:','!! p624 could not apply:'); r('(623 only goes in whole)','(624 only goes in whole)')
r('print("p623 ok")','print("p624 ok")'); r('version = "3.0.623"','version = "3.0.624"'); r('update 623 was undone','update 624 was undone'); r('== DONE: update 623 built','== DONE: update 624 built'); r('# Dynamic Notch 3.0.623','# Dynamic Notch 3.0.624')
sh=sh.replace('/tmp/p623_','/tmp/p624_')
h="# Dynamic Notch 3.0.624\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u624/notes.md').read()+"\nAlso new since 611 (updates 612 to 623):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 624 ======================\n"+make(f'{S}/fmt623','p624_on_623','p624')
open(f'{S}/u624/update624.sh','w').write(sh.replace("@@BODY@@",body))
