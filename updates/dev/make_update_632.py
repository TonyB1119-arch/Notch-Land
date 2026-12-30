# Update 632 holds 612 to 631 too: it goes on 611 to 631 (what is missing is added first, then what 632 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt632'"))      # tree, rd, make
sh=open(f'{S}/u631/update631.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M21="p631: menus, dialogs, the dock, the app switcher and Settings in macOS 27's own sizes, measured on its screenshots, as asked."
M22="p632: the launcher, Siri, Quick Look, the dock's names and Mission Control in macOS 27's own sizes, and glass that swells when pressed, as asked."
l,m=(open(f'{S}/fmt632/src/{f}').read() for f in ('launcher/mac27.rs','menubar.rs'))
assert l.count(M22)==1 and m.count(M21)==1,(l.count(M22),m.count(M21))
# (on 631 only what 632 adds: 631's own parts are not looked for again, as 632 changed some of them)
r('''print("== Adding 631")
group("631", p631_on_630)
''',f'''if "{M21}" not in rd("src/menubar.rs"):
    print("== Adding 631")
    group("631", p631_on_630)
    # (632 changes some of the files that 631 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 632")
group("632", p632_on_631)
''')
r('Run again when 631 is in,','Run again when 632 is in,')
r(f'"{M21}"; do',f'"{M21}" "{M22}"; do')
r('!! p631 could not apply:','!! p632 could not apply:'); r('(631 only goes in whole)','(632 only goes in whole)')
r('print("p631 ok")','print("p632 ok")'); r('version = "3.0.631"','version = "3.0.632"'); r('update 631 was undone','update 632 was undone'); r('== DONE: update 631 built','== DONE: update 632 built')
sh=sh.replace('/tmp/p631_','/tmp/p632_')
h="# Dynamic Notch 3.0.632\n\n"
r("# Dynamic Notch 3.0.631\n\n",h)
x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[i for i in sh[x:y].splitlines() if i.startswith('- ')]
sh=sh[:x]+open(f'{S}/u632/notes.md').read()+"\nAlso new since 611 (updates 612 to 631):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 632 ======================\n"+make(f'{S}/fmt631','p632_on_631','p632')
open(f'{S}/u632/update632.sh','w').write(sh.replace("@@BODY@@",body))
