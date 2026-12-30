# Update 630 holds 612 to 629 too: it goes on 611 to 629 (what is missing is added first, then what 630 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt630'"))      # tree, rd, make
sh=open(f'{S}/u629/update629.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M18="p628: the launcher goes the way it came, back out, as asked; its middle is darker, as in Apple's video."
M19="p629: what changes in place turns softly into what comes next, and light glass over a light colour stays light, as asked."
M20="p630: Apple's own lens, measured on its Control Center: as thick round a curve as along a straight edge."
c,m,l=(open(f'{S}/fmt630/src/{f}').read() for f in ('glasscap.rs','menubar.rs','launcher/mac27.rs'))
assert c.count(M20)==1 and l.count(M18)==1 and m.count(M19)==1,(c.count(M20),l.count(M18),m.count(M19))
# (on 629 only what 630 adds: 629's own parts are not looked for again, as 630 changed some of them)
r('''print("== Adding 629")
group("629", p629_on_628)
''',f'''if "{M19}" not in rd("src/menubar.rs"):
    print("== Adding 629")
    group("629", p629_on_628)
    # (630 changes some of the files that 629 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 630")
group("630", p630_on_629)
''')
r('Run again when 629 is in,','Run again when 630 is in,')
r(f'"{M18}" "{M19}"; do',f'"{M18}" "{M19}" "{M20}"; do')
r('!! p629 could not apply:','!! p630 could not apply:'); r('(629 only goes in whole)','(630 only goes in whole)')
r('print("p629 ok")','print("p630 ok")'); r('version = "3.0.629"','version = "3.0.630"'); r('update 629 was undone','update 630 was undone'); r('== DONE: update 629 built','== DONE: update 630 built')
sh=sh.replace('/tmp/p629_','/tmp/p630_')
h="# Dynamic Notch 3.0.630\n\n"
r("# Dynamic Notch 3.0.629\n\n",h)
x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[i for i in sh[x:y].splitlines() if i.startswith('- ')]
# (617's ring: 630 bends round buttons as far as Apple does, so something bright right behind one can make a faint one again)
gone=[i for i in old if i.startswith('- **Lock button:** the white ring in its glass is gone.')]
assert len(gone)==1,gone
old=[i for i in old if i not in gone]
sh=sh[:x]+open(f'{S}/u630/notes.md').read()+"\nAlso new since 611 (updates 612 to 629):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 630 ======================\n"+make(f'{S}/fmt629','p630_on_629','p630')
open(f'{S}/u630/update630.sh','w').write(sh.replace("@@BODY@@",body))
