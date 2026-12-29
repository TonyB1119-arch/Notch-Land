# Update 623 holds 612 to 622 too: it goes on 611 to 622 (what is missing is added first, then what 623 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt623'"))      # tree, rd, make
sh=open(f'{S}/u622/update622.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M12="p622: Apple's Liquid Glass slider: 0 clear glass"
M13="p623: Apple's own rim, read off its Control Center along every direction round its buttons"
assert M12 in open(f'{S}/fmt623/src/glasscap.rs').read() and M13 in open(f'{S}/fmt623/src/gfx/mod.rs').read()
# (on 622 only what 623 adds: 622's own parts are not looked for again, as 623 changed some of them)
r('''print("== Adding 622")
group("622", p622_on_621)
''',f'''if "{M12}" not in rd("src/glasscap.rs"):
    print("== Adding 622")
    group("622", p622_on_621)
    # (623 changes some of the files that 622 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 623")
group("623", p623_on_622)
''')
r('Run again when 622 is in,','Run again when 623 is in,')
r(f'"{M12}"; do',f'"{M12}" "{M13}"; do')
r('!! p622 could not apply:','!! p623 could not apply:'); r('(622 only goes in whole)','(623 only goes in whole)')
r('print("p622 ok")','print("p623 ok")'); r('version = "3.0.622"','version = "3.0.623"'); r('update 622 was undone','update 623 was undone'); r('== DONE: update 622 built','== DONE: update 623 built'); r('# Dynamic Notch 3.0.622','# Dynamic Notch 3.0.623')
sh=sh.replace('/tmp/p622_','/tmp/p623_')
h="# Dynamic Notch 3.0.623\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u623/notes.md').read()+"\nAlso new since 611 (updates 612 to 622):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 623 ======================\n"+make(f'{S}/fmt622','p623_on_622','p623')
open(f'{S}/u623/update623.sh','w').write(sh.replace("@@BODY@@",body))
