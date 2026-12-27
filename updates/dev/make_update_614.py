# Update 614 holds 612 and 613 too: it goes on 611, 612 or 613 (what is missing is added first, then what 614 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt614'"))      # tree, rd, make
old=open(f'{S}/u613/update613.sh').read(); sh=old
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
r('''print("== On 612: adding 613" if ON612 else "== Adding 612 and 613 together")
group("613", p613_on_612 if ON612 else p613_with_612)
''','''if "p613: how often Windows makes a picture" not in g:
    print("== On 612: adding 613" if ON612 else "== On 611: adding 612 and 613")
    group("613", p613_on_612 if ON612 else p613_with_612)

@@BODY@@
print("== Adding 614")
group("614", p614_on_613)
''')
r('(612 is in already: only what 613 adds; else both together. Run again when 613 is in, it finds everything there.)','(what is missing of 612 and 613 goes in first. Run again when 614 is in, it finds everything there.)')
r('"p613: how often Windows makes a picture"; do','"p613: how often Windows makes a picture" "p614: how much more a button of the Control Center"; do')
r('this part of 613 is there','this part of the update is there'); r('!! p613 could not apply:','!! p614 could not apply:'); r('(613 only goes in whole)','(614 only goes in whole)')
r('print("p613 ok")','print("p614 ok")'); r('version = "3.0.613"','version = "3.0.614"'); r('update 613 was undone','update 614 was undone'); r('== DONE: update 613 built','== DONE: update 614 built'); r('# Dynamic Notch 3.0.613','# Dynamic Notch 3.0.614')
sh=sh.replace('/tmp/p613_','/tmp/p614_')
h="# Dynamic Notch 3.0.614\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
sh=sh[:x]+open(f'{S}/u614/notes.md').read()+"\nAlso new since 611 (updates 612 and 613):\n\n"+"\n".join(l for l in sh[x:y].splitlines() if l.startswith('- '))+"\n"+sh[y:]
body="# ====================== update 614 ======================\n"+make(f'{S}/fmt613','p614_on_613','p614')
open(f'{S}/u614/update614.sh','w').write(sh.replace("@@BODY@@",body))
