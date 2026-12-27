# Update 615 holds 612, 613 and 614 too: it goes on 611, 612, 613 or 614 (what is missing is added first, then what 615 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt615'"))      # tree, rd, make
sh=open(f'{S}/u614/update614.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
# (on 614 only what 615 adds: 614's own parts are not looked for again, as 615 changed some of them)
r('''print("== Adding 614")
group("614", p614_on_613)
''','''if "p614: how much more a button of the Control Center" not in g:
    print("== Adding 614")
    group("614", p614_on_613)

@@BODY@@
print("== Adding 615")
group("615", p615_on_614)
''')
r('Run again when 614 is in,','Run again when 615 is in,')
r('"p614: how much more a button of the Control Center"; do','"p614: how much more a button of the Control Center" "p615: only a little more, just so its own words"; do')
r('!! p614 could not apply:','!! p615 could not apply:'); r('(614 only goes in whole)','(615 only goes in whole)')
r('print("p614 ok")','print("p615 ok")'); r('version = "3.0.614"','version = "3.0.615"'); r('update 614 was undone','update 615 was undone'); r('== DONE: update 614 built','== DONE: update 615 built'); r('# Dynamic Notch 3.0.614','# Dynamic Notch 3.0.615')
sh=sh.replace('/tmp/p614_','/tmp/p615_')
h="# Dynamic Notch 3.0.615\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x); a=sh.index("Also new since 611 (updates 612 and 613):\n\n",x)
# (614's notes, its line on the blur left out: this update's takes its place)
n614=[l for l in sh[x:a].splitlines() if l.startswith('- ') and not l.startswith("- **Control Center and the menu bar's widgets:**")]
assert len(n614)==4
rest=[l for l in sh[a:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u615/notes.md').read()+"\nAlso new since 611 (updates 612, 613 and 614):\n\n"+"\n".join(n614+rest)+"\n"+sh[y:]
body="# ====================== update 615 ======================\n"+make(f'{S}/fmt614','p615_on_614','p615')
open(f'{S}/u615/update615.sh','w').write(sh.replace("@@BODY@@",body))
