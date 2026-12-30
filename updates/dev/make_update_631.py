# Update 631 holds 612 to 630 too: it goes on 611 to 630 (what is missing is added first, then what 631 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt631'"))      # tree, rd, make
sh=open(f'{S}/u630/update630.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M19="p629: what changes in place turns softly into what comes next, and light glass over a light colour stays light, as asked."
M20="p630: Apple's own lens, measured on its Control Center: as thick round a curve as along a straight edge."
M21="p631: menus, dialogs, the dock, the app switcher and Settings in macOS 27's own sizes, measured on its screenshots, as asked."
c,m=(open(f'{S}/fmt631/src/{f}').read() for f in ('glasscap.rs','menubar.rs'))
assert c.count(M20)==1 and m.count(M19)==1 and m.count(M21)==1,(c.count(M20),m.count(M19),m.count(M21))
# (on 630 only what 631 adds: 630's own parts are not looked for again, as 631 changed some of them)
r('''print("== Adding 630")
group("630", p630_on_629)
''',f'''if "{M20}" not in rd("src/glasscap.rs"):
    print("== Adding 630")
    group("630", p630_on_629)
    # (631 changes some of the files that 630 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 631")
group("631", p631_on_630)
''')
r('Run again when 630 is in,','Run again when 631 is in,')
r(f'"{M19}" "{M20}"; do',f'"{M19}" "{M20}" "{M21}"; do')
r('!! p630 could not apply:','!! p631 could not apply:'); r('(630 only goes in whole)','(631 only goes in whole)')
r('print("p630 ok")','print("p631 ok")'); r('version = "3.0.630"','version = "3.0.631"'); r('update 630 was undone','update 631 was undone'); r('== DONE: update 630 built','== DONE: update 631 built')
sh=sh.replace('/tmp/p630_','/tmp/p631_')
h="# Dynamic Notch 3.0.631\n\n"
r("# Dynamic Notch 3.0.630\n\n",h)
x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[i for i in sh[x:y].splitlines() if i.startswith('- ')]
sh=sh[:x]+open(f'{S}/u631/notes.md').read()+"\nAlso new since 611 (updates 612 to 630):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 631 ======================\n"+make(f'{S}/fmt630','p631_on_630','p631')
open(f'{S}/u631/update631.sh','w').write(sh.replace("@@BODY@@",body))
