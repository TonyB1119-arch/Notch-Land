# Update 618 holds 612 to 617 too: it goes on 611 to 617 (what is missing is added first, then what 618 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt618'"))      # tree, rd, make
sh=open(f'{S}/u617/update617.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
# (on 617 only what 618 adds: 617's own parts are not looked for again, as 618 changed some of them)
r('''print("== Adding 617")
group("617", p617_on_616)
''','''if "p617: how light the glass is where that line" not in rd("src/gfx/mod.rs"):
    print("== Adding 617")
    group("617", p617_on_616)
    # (618 changes some of the files that 617 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 618")
group("618", p618_on_617)
''')
M='p618: that (0.52 / 0.20 and 11 dips) was too much'
r('Run again when 617 is in,','Run again when 618 is in,')
r('"p617: how light the glass is where that line"; do',f'"p617: how light the glass is where that line" "{M}"; do')
r('!! p617 could not apply:','!! p618 could not apply:'); r('(617 only goes in whole)','(618 only goes in whole)')
r('print("p617 ok")','print("p618 ok")'); r('version = "3.0.617"','version = "3.0.618"'); r('update 617 was undone','update 618 was undone'); r('== DONE: update 617 built','== DONE: update 618 built'); r('# Dynamic Notch 3.0.617','# Dynamic Notch 3.0.618')
sh=sh.replace('/tmp/p617_','/tmp/p618_')
h="# Dynamic Notch 3.0.618\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u618/notes.md').read()+"\nAlso new since 611 (updates 612 to 617):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 618 ======================\n"+make(f'{S}/fmt617','p618_on_617','p618')
open(f'{S}/u618/update618.sh','w').write(sh.replace("@@BODY@@",body))
