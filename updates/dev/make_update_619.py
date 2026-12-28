# Update 619 holds 612 to 618 too: it goes on 611 to 618 (what is missing is added first, then what 619 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt619'"))      # tree, rd, make
sh=open(f'{S}/u618/update618.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M8='p618: that (0.52 / 0.20 and 11 dips) was too much'
M9='p619: as long as this many pour, no other joins them'
# (on 618 only what 619 adds: 618's own parts are not looked for again, as 619 changed some of them)
r('''print("== Adding 618")
group("618", p618_on_617)
''',f'''if "{M8}" not in rd("src/gfx/mod.rs"):
    print("== Adding 618")
    group("618", p618_on_617)
    # (619 changes some of the files that 618 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 619")
group("619", p619_on_618)
''')
r('Run again when 618 is in,','Run again when 619 is in,')
r(f'"{M8}"; do',f'"{M8}" "{M9}"; do')
r('!! p618 could not apply:','!! p619 could not apply:'); r('(618 only goes in whole)','(619 only goes in whole)')
r('print("p618 ok")','print("p619 ok")'); r('version = "3.0.618"','version = "3.0.619"'); r('update 618 was undone','update 619 was undone'); r('== DONE: update 618 built','== DONE: update 619 built'); r('# Dynamic Notch 3.0.618','# Dynamic Notch 3.0.619')
sh=sh.replace('/tmp/p618_','/tmp/p619_')
h="# Dynamic Notch 3.0.619\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ') and 'Do it once more and they come back' not in l]
sh=sh[:x]+open(f'{S}/u619/notes.md').read()+"\nAlso new since 611 (updates 612 to 618):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 619 ======================\n"+make(f'{S}/fmt618','p619_on_618','p619')
open(f'{S}/u619/update619.sh','w').write(sh.replace("@@BODY@@",body))
