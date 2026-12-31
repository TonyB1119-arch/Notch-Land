# Update 633 holds 612 to 632 too: it goes on 611 to 632 (what is missing is added first, then what 633 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt633'"))      # tree, rd, make
sh=open(f'{S}/u632/update632.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M22="p632: the launcher, Siri, Quick Look, the dock's names and Mission Control in macOS 27's own sizes, and glass that swells when pressed, as asked."
M23="p633: every blur, rim, fade and shade measured once more on macOS 27's own pictures and films, as asked."
l,m=(open(f'{S}/fmt633/src/{f}').read() for f in ('launcher/mac27.rs','glasscap.rs'))
assert l.count(M22)==1 and m.count(M23)==1,(l.count(M22),m.count(M23))
# (on 632 only what 633 adds: 632's own parts are not looked for again, as 633 changed some of them)
r('''print("== Adding 632")
group("632", p632_on_631)
''',f'''if "{M22}" not in rd("src/launcher/mac27.rs"):
    print("== Adding 632")
    group("632", p632_on_631)
    # (633 changes some of the files that 632 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 633")
group("633", p633_on_632)
''')
r('Run again when 632 is in,','Run again when 633 is in,')
r(f'"{M22}"; do',f'"{M22}" "{M23}"; do')
r('!! p632 could not apply:','!! p633 could not apply:'); r('(632 only goes in whole)','(633 only goes in whole)')
r('print("p632 ok")','print("p633 ok")'); r('version = "3.0.632"','version = "3.0.633"'); r('update 632 was undone','update 633 was undone'); r('== DONE: update 632 built','== DONE: update 633 built')
sh=sh.replace('/tmp/p632_','/tmp/p633_')
h="# Dynamic Notch 3.0.633\n\n"
r("# Dynamic Notch 3.0.632\n\n",h)
x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[i for i in sh[x:y].splitlines() if i.startswith('- ')]
sh=sh[:x]+open(f'{S}/u633/notes.md').read()+"\nAlso new since 611 (updates 612 to 632):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 633 ======================\n"+make(f'{S}/fmt632','p633_on_632','p633')
open(f'{S}/u633/update633.sh','w').write(sh.replace("@@BODY@@",body))
