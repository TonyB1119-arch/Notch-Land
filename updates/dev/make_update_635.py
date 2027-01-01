# Update 635 holds 612 to 634 too: it goes on 611 to 634 (what is missing is added first, then what 635 adds).
import re
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt635'"))      # tree, rd, make
sh=open(f'{S}/u634/update634.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M24="p634: the symbols of the menus."
M25="p635: the scroll bar as it was last drawn (in the window)"
FILES=('launcher/mac27.rs','updater.rs','alerts.rs','gfx/mod.rs','menubar.rs','glasscap.rs')
allof=lambda v:''.join(open(f'{S}/{v}/src/{f}').read() for f in FILES)
old,new_=allof('fmt634'),allof('fmt635')
assert old.count(M24)==1 and new_.count(M24)==1 and new_.count(M25)==1 and M25 not in old,(old.count(M24),new_.count(M24),new_.count(M25))
# (every mark the script looks for is still there)
line=next(l for l in sh.splitlines() if l.startswith('  for k in "p572'))
lost=[k for k in re.findall(r'"([^"]+)"',line) if k in old and k not in new_]; assert not lost,lost
r('''print("== Adding 634")
group("634", p634_on_633)
''',f'''if "{M24}" not in rd("src/menubar.rs"):
    print("== Adding 634")
    group("634", p634_on_633)
    # (635 changes some of the files that 634 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 635")
group("635", p635_on_634)
''')
r('Run again when 634 is in,','Run again when 635 is in,')
r(f'"{M24}"; do',f'"{M24}" "{M25}"; do')
r('!! p634 could not apply:','!! p635 could not apply:'); r('(634 only goes in whole)','(635 only goes in whole)')
r('print("p634 ok")','print("p635 ok")'); r('version = "3.0.634"','version = "3.0.635"'); r('update 634 was undone','update 635 was undone'); r('== DONE: update 634 built','== DONE: update 635 built')
sh=sh.replace('/tmp/p634_','/tmp/p635_')
h="# Dynamic Notch 3.0.635\n\n"
r("# Dynamic Notch 3.0.634\n\n",h)
x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
was=[i for i in sh[x:y].splitlines() if i.startswith('- ')]
sh=sh[:x]+open(f'{S}/u635/notes.md').read()+"\nAlso new since 611 (updates 612 to 634):\n\n"+"\n".join(was)+"\n"+sh[y:]
body="# ====================== update 635 ======================\n"+make(f'{S}/fmt634','p635_on_634','p635')
open(f'{S}/u635/update635.sh','w').write(sh.replace("@@BODY@@",body))
