# Update 622 holds 612 to 621 too: it goes on 611 to 621 (what is missing is added first, then what 622 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt622'"))      # tree, rd, make
sh=open(f'{S}/u621/update621.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M11="p621: when the last drawing for a new picture of the screen began"
M12="p622: Apple's Liquid Glass slider: 0 clear glass"
now=open(f'{S}/fmt622/src/glasscap.rs').read()
assert M11 in now and M12 in now
# (on 621 only what 622 adds: 621's own parts are not looked for again, as 622 changed some of them)
r('''print("== Adding 621")
group("621", p621_on_620)
''',f'''if "{M11}" not in rd("src/glasscap.rs"):
    print("== Adding 621")
    group("621", p621_on_620)
    # (622 changes some of the files that 621 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 622")
group("622", p622_on_621)
''')
r('Run again when 621 is in,','Run again when 622 is in,')
r(f'"{M11}"; do',f'"{M11}" "{M12}"; do')
r('!! p621 could not apply:','!! p622 could not apply:'); r('(621 only goes in whole)','(622 only goes in whole)')
r('print("p621 ok")','print("p622 ok")'); r('version = "3.0.621"','version = "3.0.622"'); r('update 621 was undone','update 622 was undone'); r('== DONE: update 621 built','== DONE: update 622 built'); r('# Dynamic Notch 3.0.621','# Dynamic Notch 3.0.622')
sh=sh.replace('/tmp/p621_','/tmp/p622_')
h="# Dynamic Notch 3.0.622\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u622/notes.md').read()+"\nAlso new since 611 (updates 612 to 621):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 622 ======================\n"+make(f'{S}/fmt621','p622_on_621','p622')
open(f'{S}/u622/update622.sh','w').write(sh.replace("@@BODY@@",body))
