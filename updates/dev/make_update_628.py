# Update 628 holds 612 to 627 too: it goes on 611 to 627 (what is missing is added first, then what 628 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt628'"))      # tree, rd, make
sh=open(f'{S}/u627/update627.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M16="p626: a panel's glass, its words and the blur behind it come and go as one"
M17="p627: Apple's own rim again, light and dark, as asked: the light never past the edge in any of its pictures, nor here."
M18="p628: the launcher goes the way it came, back out, as asked; its middle is darker, as in Apple's video."
g,m,l=(open(f'{S}/fmt628/src/{f}').read() for f in ('gfx/mod.rs','menubar.rs','launcher/mac27.rs'))
assert m.count(M16)==1 and g.count(M17)==1 and l.count(M18)==1,(m.count(M16),g.count(M17),l.count(M18))
# (on 627 only what 628 adds: 627's own parts are not looked for again, as 628 changed some of them)
r('''print("== Adding 627")
group("627", p627_on_626)
''',f'''if "{M17}" not in rd("src/gfx/mod.rs"):
    print("== Adding 627")
    group("627", p627_on_626)
    # (628 changes some of the files that 627 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 628")
group("628", p628_on_627)
''')
r('Run again when 627 is in,','Run again when 628 is in,')
r(f'"{M16}" "{M17}"; do',f'"{M16}" "{M17}" "{M18}"; do')
r('!! p627 could not apply:','!! p628 could not apply:'); r('(627 only goes in whole)','(628 only goes in whole)')
r('print("p627 ok")','print("p628 ok")'); r('version = "3.0.627"','version = "3.0.628"'); r('update 627 was undone','update 628 was undone'); r('== DONE: update 627 built','== DONE: update 628 built'); r('# Dynamic Notch 3.0.627','# Dynamic Notch 3.0.628')
sh=sh.replace('/tmp/p627_','/tmp/p628_')
h="# Dynamic Notch 3.0.628\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u628/notes.md').read()+"\nAlso new since 611 (updates 612 to 627):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 628 ======================\n"+make(f'{S}/fmt627','p628_on_627','p628')
open(f'{S}/u628/update628.sh','w').write(sh.replace("@@BODY@@",body))
