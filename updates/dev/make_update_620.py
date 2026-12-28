# Update 620 holds 612 to 619 too: it goes on 611 to 619 (what is missing is added first, then what 620 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt620'"))      # tree, rd, make
sh=open(f'{S}/u619/update619.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M9='p619: as long as this many pour, no other joins them'
M10="p620: one look for all the buttons of the Control Center together"
assert M10 in open(f'{S}/fmt620/src/glasscap.rs').read()
# (on 619 only what 620 adds: 619's own parts are not looked for again, as 620 changed some of them)
r('''print("== Adding 619")
group("619", p619_on_618)
''',f'''if "{M9}" not in rd("src/genie.rs"):
    print("== Adding 619")
    group("619", p619_on_618)
    # (620 changes some of the files that 619 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 620")
group("620", p620_on_619)
''')
# (616's mark is gone from 620's files)
r('if "p616: the same for the one button or widget" not in g:',f'if "p616: the same for the one button or widget" not in g and "{M10}" not in g:')
r('Run again when 619 is in,','Run again when 620 is in,')
r(f'"{M9}"; do',f'"{M9}" "{M10}"; do')
r('!! p619 could not apply:','!! p620 could not apply:'); r('(619 only goes in whole)','(620 only goes in whole)')
r('print("p619 ok")','print("p620 ok")'); r('version = "3.0.619"','version = "3.0.620"'); r('update 619 was undone','update 620 was undone'); r('== DONE: update 619 built','== DONE: update 620 built'); r('# Dynamic Notch 3.0.619','# Dynamic Notch 3.0.620')
sh=sh.replace('/tmp/p619_','/tmp/p620_')
h="# Dynamic Notch 3.0.620\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
# (what 620 changed again is not told twice)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
old=[re.sub(r' Each button of the Control Center[^.]*\.','',l) for l in old]
sh=sh[:x]+open(f'{S}/u620/notes.md').read()+"\nAlso new since 611 (updates 612 to 619):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 620 ======================\n"+make(f'{S}/fmt619','p620_on_619','p620')
open(f'{S}/u620/update620.sh','w').write(sh.replace("@@BODY@@",body))
