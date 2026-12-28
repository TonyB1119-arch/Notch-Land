# Update 617 holds 612 to 616 too: it goes on 611 to 616 (what is missing is added first, then what 617 adds).
import re,os
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt617'"))      # tree, rd, make
sh=open(f'{S}/u616/update616.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
# (on 616 only what 617 adds: 616's own parts are not looked for again, as 617 changed some of them)
r('''print("== Adding 616")
group("616", p616_on_615)
''','''if "p616: the same for the one button or widget" not in g:
    print("== Adding 616")
    group("616", p616_on_615)

@@BODY@@
print("== Adding 617")
group("617", p617_on_616)
''')
r('Run again when 616 is in,','Run again when 617 is in,')
r('"p616: the same for the one button or widget"; do','"p616: the same for the one button or widget" "p617: how light the glass is where that line"; do')
r('!! p616 could not apply:','!! p617 could not apply:'); r('(616 only goes in whole)','(617 only goes in whole)')
r('print("p616 ok")','print("p617 ok")'); r('version = "3.0.616"','version = "3.0.617"'); r('update 616 was undone','update 617 was undone'); r('== DONE: update 616 built','== DONE: update 617 built'); r('# Dynamic Notch 3.0.616','# Dynamic Notch 3.0.617')
sh=sh.replace('/tmp/p616_','/tmp/p617_')
h="# Dynamic Notch 3.0.617\n\n"; x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[l for l in sh[x:y].splitlines() if l.startswith('- ')]
sh=sh[:x]+open(f'{S}/u617/notes.md').read()+"\nAlso new since 611 (updates 612 to 616):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 617 ======================\n"+make(f'{S}/fmt616','p617_on_616','p617')
open(f'{S}/u617/update617.sh','w').write(sh.replace("@@BODY@@",body))
