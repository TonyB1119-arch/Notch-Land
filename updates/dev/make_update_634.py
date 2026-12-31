# Update 634 holds 612 to 633 too: it goes on 611 to 633 (what is missing is added first, then what 634 adds).
import re,os,base64,hashlib
S='/tmp/claude-0/s/694013921791/scratchpad'
src=open(f'{S}/u613/make_update_613.py').read()
exec(src[:src.index('body="# ===')].replace("fmt613'","fmt634'"))      # tree, rd, make
sh=open(f'{S}/u633/update633.sh').read()
def r(x,y,n=1):
    global sh
    assert sh.count(x)==n,(x,sh.count(x)); sh=sh.replace(x,y)
M23="p633: every blur, rim, fade and shade measured once more on macOS 27's own pictures and films, as asked."
M24="p634: the symbols of the menus."
g,m=(open(f'{S}/fmt634/src/{f}').read() for f in ('glasscap.rs','menubar.rs'))
assert g.count(M23)==1 and m.count(M24)==1,(g.count(M23),m.count(M24))
# (on 633 only what 634 adds: 633's own parts are not looked for again, as 634 changed some of them)
r('''print("== Adding 633")
group("633", p633_on_632)
''',f'''if "{M23}" not in rd("src/glasscap.rs"):
    print("== Adding 633")
    group("633", p633_on_632)
    # (634 changes some of the files that 633 brings)
    for p in list(NEWFILE):
        F[p] = NEWFILE.pop(p)

@@BODY@@
print("== Adding 634")
group("634", p634_on_633)
''')
r('Run again when 633 is in,','Run again when 634 is in,')
r(f'"{M23}"; do',f'"{M23}" "{M24}"; do')
r('!! p633 could not apply:','!! p634 could not apply:'); r('(633 only goes in whole)','(634 only goes in whole)')
r('print("p633 ok")','print("p634 ok")'); r('version = "3.0.633"','version = "3.0.634"'); r('update 633 was undone','update 634 was undone'); r('== DONE: update 633 built','== DONE: update 634 built')
sh=sh.replace('/tmp/p633_','/tmp/p634_')
# the letters: files that are not words. Each is written only if it is exactly the one that was packed
A='src/assets/inter'; fonts=sorted(os.listdir(f'{S}/fmt634/{A}')); assert fonts==['Bold.ttf','Light.ttf','Medium.ttf','OFL.txt','Regular.ttf','SemiBold.ttf'],fonts
rows=[]
for f in fonts:
    b=open(f'{S}/fmt634/{A}/{f}','rb').read(); rows.append(f"    ({A+'/'+f!r}, {hashlib.sha256(b).hexdigest()!r}, {base64.b64encode(b).decode()!r}),")
r('''for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
''','''# p634: the app's own letters (Inter, Open Font License: its text comes with them)
import base64, hashlib
LETTERS = [
@@FONTS@@
]
LETTERS = [(p, h, base64.b64decode(b)) for p, h, b in LETTERS]
if any(hashlib.sha256(b).hexdigest() != h for _, h, b in LETTERS):
    print("!! The letters in this update are damaged: download it again. Nothing was changed.")
    sys.exit(1)
for p, _, b in LETTERS:
    fp = os.path.join(root, p)
    os.makedirs(os.path.dirname(fp), exist_ok=True)
    open(fp, "wb").write(b)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
''')
h="# Dynamic Notch 3.0.634\n\n"
r("# Dynamic Notch 3.0.633\n\n",h)
x=sh.index(h)+len(h); y=sh.index("NOTES\n",x)
old=[i for i in sh[x:y].splitlines() if i.startswith('- ')]
sh=sh[:x]+open(f'{S}/u634/notes.md').read()+"\nAlso new since 611 (updates 612 to 633):\n\n"+"\n".join(old)+"\n"+sh[y:]
body="# ====================== update 634 ======================\n"+make(f'{S}/fmt633','p634_on_633','p634')
open(f'{S}/u634/update634.sh','w').write(sh.replace("@@FONTS@@","\n".join(rows)).replace("@@BODY@@",body))
