# Update 616 holds 612 to 615 too: it goes on 611, 612, 613, 614 or 615 (what is missing is added first, then what 616 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt616'"))      # tree, rd, make
sh=open(f'{S}/u615/update615.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
# (on 615 only what 616 adds: 615's own parts are not looked for again, as 616 changed some of them)
r('''print("== Adding 615")
group("615", p615_on_614)
''','''if "p615: only a little more, just so its own words" not in g:
    print("== Adding 615")
    group("615", p615_on_614)

@@BODY@@
print("== Adding 616")
group("616", p616_on_615)
''')
r('Run again when 615 is in,','Run again when 616 is in,')
r('"p615: only a little more, just so its own words"; do','"p615: only a little more, just so its own words" "p616: the same for the one button or widget"; do')
r('!! p615 could not apply:','!! p616 could not apply:'); r('(615 only goes in whole)','(616 only goes in whole)')
r('print("p615 ok")','print("p616 ok")'); r('version = "3.0.615"','version = "3.0.616"'); r('update 615 was undone','update 616 was undone'); r('== DONE: update 615 built','== DONE: update 616 built'); r('# Dynamic Notch 3.0.615','# Dynamic Notch 3.0.616')
sh=sh.replace('/tmp/p615_','/tmp/p616_')
h="# Dynamic Notch 3.0.616\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u616/notes.md').read()+"\nAlso new since 611 (updates 612 to 615):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 616 ======================\n"+make(f'{S}/fmt615','p616_on_615','p616')
open(f'{S}/u616/update616.sh','w').write(sh.replace("@@BODY@@",body))
