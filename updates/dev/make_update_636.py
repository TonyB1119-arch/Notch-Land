# Update 636 holds 612 to 635 too: it goes on 611 to 635 (what is missing is added first, then what 636 adds).
import re
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt636'"))      # tree, rd, make
sh=open(f'{S}/u635/update635.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M25="p635: the scroll bar as it was last drawn (in the window)"
M26="p636: the Droppy look's open island and the pill under it"
FILES=('launcher/mac27.rs','updater.rs','alerts.rs','gfx/mod.rs','menubar.rs','glasscap.rs')
allof=lambda v:''.join(open(f'{S}/{v}/src/{f}').read() for f in FILES)
old,new_=allof('fmt635'),allof('fmt636')
assert old.count(M25)==1 and new_.count(M25)==1 and new_.count(M26)==1 and M26 not in old,(old.count(M25),new_.count(M25),new_.count(M26))
# (every mark the script looks for is still there)
line=next(l for l in sh.splitlines() if l.startswith('  for k in "p572'))
lost=[k for k in re.findall(r'"([^"]+)"',line) if k in old and k not in new_]; assert not lost,lost
r('''print("== Adding 635")
group("635", p635_on_634)
''',f'''if "{M25}" not in rd("src/launcher/mac27.rs"):
    print("== Adding 635")
    group("635", p635_on_634)
    # (636 changes some of the files that 635 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 636")
group("636", p636_on_635)
''')
r('Run again when 635 is in,','Run again when 636 is in,')
r(f'"{M25}"; do',f'"{M25}" "{M26}"; do')
r('!! p635 could not apply:','!! p636 could not apply:'); r('(635 only goes in whole)','(636 only goes in whole)')
r('print("p635 ok")','print("p636 ok")'); r('version = "3.0.635"','version = "3.0.636"'); r('update 635 was undone','update 636 was undone'); r('== DONE: update 635 built','== DONE: update 636 built')
sh=sh.replace('/tmp/p635_','/tmp/p636_')
r('        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])','        os.makedirs(os.path.dirname(os.path.join(root, p)) or ".", exist_ok=True)\n        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])')
h="# Dynamic Notch 3.0.636\n\n"
r("# Dynamic Notch 3.0.635\n\n",h)
x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
was=[i for i in sh[x:y].splitlines() if i.startswith('- ')]
sh=sh[:x]+open(f'{S}/u636/notes.md').read()+"\nAlso new since 611 (updates 612 to 635):\n\n"+"\n".join(was)+"\n"+sh[y:]
body="# ====================== update 636 ======================\n"+make(f'{S}/fmt635','p636_on_635','p636')
open(f'{S}/u636/update636.sh','w').write(sh.replace("@@BODY@@",body))
