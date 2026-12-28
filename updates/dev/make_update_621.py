# Update 621 holds 612 to 620 too: it goes on 611 to 620 (what is missing is added first, then what 621 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt621'"))      # tree, rd, make
sh=open(f'{S}/u620/update620.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M10="p620: one look for all the buttons of the Control Center together"
M11="p621: when the last drawing for a new picture of the screen began"
assert M10 in open(f'{S}/fmt621/src/glasscap.rs').read() and M11 in open(f'{S}/fmt621/src/glasscap.rs').read()
# (on 620 only what 621 adds: 620's own parts are not looked for again, as 621 changed some of them)
r('''print("== Adding 620")
group("620", p620_on_619)
''',f'''if "{M10}" not in rd("src/glasscap.rs"):
    print("== Adding 620")
    group("620", p620_on_619)
    # (621 changes some of the files that 620 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 621")
group("621", p621_on_620)
''')
r('Run again when 620 is in,','Run again when 621 is in,')
r(f'"{M10}"; do',f'"{M10}" "{M11}"; do')
r('!! p620 could not apply:','!! p621 could not apply:'); r('(620 only goes in whole)','(621 only goes in whole)')
r('print("p620 ok")','print("p621 ok")'); r('version = "3.0.620"','version = "3.0.621"'); r('update 620 was undone','update 621 was undone'); r('== DONE: update 620 built','== DONE: update 621 built'); r('# Dynamic Notch 3.0.620','# Dynamic Notch 3.0.621')
sh=sh.replace('/tmp/p620_','/tmp/p621_')
h="# Dynamic Notch 3.0.621\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u621/notes.md').read()+"\nAlso new since 611 (updates 612 to 620):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 621 ======================\n"+make(f'{S}/fmt620','p621_on_620','p621')
open(f'{S}/u621/update621.sh','w').write(sh.replace("@@BODY@@",body))
