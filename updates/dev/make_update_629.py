# Update 629 holds 612 to 628 too: it goes on 611 to 628 (what is missing is added first, then what 629 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt629'"))      # tree, rd, make
sh=open(f'{S}/u628/update628.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M17="p627: Apple's own rim again, light and dark, as asked: the light never past the edge in any of its pictures, nor here."
M18="p628: the launcher goes the way it came, back out, as asked; its middle is darker, as in Apple's video."
M19="p629: what changes in place turns softly into what comes next, and light glass over a light colour stays light, as asked."
g,m,l=(open(f'{S}/fmt629/src/{f}').read() for f in ('gfx/mod.rs','menubar.rs','launcher/mac27.rs'))
assert g.count(M17)==1 and l.count(M18)==1 and m.count(M19)==1,(g.count(M17),l.count(M18),m.count(M19))
# (on 628 only what 629 adds: 628's own parts are not looked for again, as 629 changed some of them)
r('''print("== Adding 628")
group("628", p628_on_627)
''',f'''if "{M18}" not in rd("src/launcher/mac27.rs"):
    print("== Adding 628")
    group("628", p628_on_627)
    # (629 changes some of the files that 628 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 629")
group("629", p629_on_628)
''')
r('Run again when 628 is in,','Run again when 629 is in,')
r(f'"{M17}" "{M18}"; do',f'"{M17}" "{M18}" "{M19}"; do')
r('!! p628 could not apply:','!! p629 could not apply:'); r('(628 only goes in whole)','(629 only goes in whole)')
r('print("p628 ok")','print("p629 ok")'); r('version = "3.0.628"','version = "3.0.629"'); r('update 628 was undone','update 629 was undone'); r('== DONE: update 628 built','== DONE: update 629 built'); r('# Dynamic Notch 3.0.628','# Dynamic Notch 3.0.629')
sh=sh.replace('/tmp/p628_','/tmp/p629_')
h="# Dynamic Notch 3.0.629\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
# (two of 628's lines tell of what 629 takes back)
gone=[l for l in old if l.startswith('- **Sliders:** the held knob is a wider glass pill') or l.startswith('- **Control Center:** golden brown over yellow')]
assert len(gone)==2,gone
old=[l for l in old if l not in gone]
sh=sh[:x]+open(f'{S}/u629/notes.md').read()+"\nAlso new since 611 (updates 612 to 628):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 629 ======================\n"+make(f'{S}/fmt628','p629_on_628','p629')
open(f'{S}/u629/update629.sh','w').write(sh.replace("@@BODY@@",body))
