bash <<'EOF'
set -e
cd /workspaces/Notch-Land
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
# p575: if this Codespace's history started from older files than GitHub's (a new account or a new Codespace),
# line it up with GitHub's history first, keeping your files exactly as they are, so publishing doesn't clash
{ [ -d .git/rebase-merge ] || [ -d .git/rebase-apply ]; } && git rebase --abort 2>/dev/null || true
git fetch -q origin 2>/dev/null || true
UP=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)
if [ -n "$UP" ] && ! git merge-base --is-ancestor "$UP" HEAD 2>/dev/null; then
  OK=1
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing" "p593: the tile every icon in the launcher sits on" "p594: (x, y) is where the outline already is" "p595: asked by the Control Center's rim" "p596: how far a lit outline's light reaches"; do
    # (574's new orb replaces the code that held the 572 mark, so having 574 counts as having 572)
    HAVE=$(cat src/launcher/mac27.rs src/updater.rs src/alerts.rs src/gfx/mod.rs 2>/dev/null | grep -cF -e "$k" -e "p583: quiet, as Apple's listening orb" || true)
    [ "$k" = "p572: light adds up" ] || HAVE=$(cat src/launcher/mac27.rs src/updater.rs src/alerts.rs src/gfx/mod.rs 2>/dev/null | grep -cF "$k" || true)
    if { git show "$UP:src/launcher/mac27.rs"; git show "$UP:src/updater.rs"; git show "$UP:src/alerts.rs"; git show "$UP:src/gfx/mod.rs"; } 2>/dev/null | grep -qF "$k" && [ "$HAVE" = 0 ]; then OK=0; fi
  done
  if [ "$OK" = 1 ]; then
    git reset -q --soft "$UP"
    echo "== Lined your history up with GitHub's ($UP); your files are unchanged"
  else
    echo "!! GitHub has newer changes than your files. Download a fresh zip, run the zip block, then this one."
    exit 1
  fi
fi
rm -rf /tmp/p596_bak && mkdir -p /tmp/p596_bak
cp -r src /tmp/p596_bak/src
cp Cargo.toml /tmp/p596_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p596_bak/Cargo.lock
restore() {
  [ -d /tmp/p596_bak/src ] && rm -rf src && cp -r /tmp/p596_bak/src src
  cp /tmp/p596_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p596_bak/Cargo.lock ] && cp /tmp/p596_bak/Cargo.lock Cargo.lock
  echo "!! update 596 was undone, your files are as they were"
}
python3 - <<'PYEOF' || { restore; exit 1; }
import re, sys, os
root = sys.argv[1] if len(sys.argv) > 1 else "."
F = {}
def rd(p):
    if p not in F:
        try:
            F[p] = open(os.path.join(root, p), encoding="utf-8").read()
        except FileNotFoundError:
            raise KeyError(f"{p} is missing")
    return F[p]
ORIG = {}
notes = []

def flex(s):
    # any run of spaces matches any spacing; rustfmt may also break lines after ( [ { and , or add a trailing comma
    out = ""
    for part in re.split(r"(\s+)", s):
        if part == "":
            continue
        if part.isspace():
            out += r"\s*"
            continue
        for ch in part:
            if ch in ")]}":
                out += r",?\s*" + re.escape(ch) if ch == ")" else r"\s*" + re.escape(ch)
            elif ch in "([{,":
                out += re.escape(ch) + r"\s*"
            else:
                out += re.escape(ch)
    return out

def sub1(p, old, new, name, count=1):
    t = rd(p)
    # leading spaces only match spaces on the same line (the line break before stays)
    pat = (r"[ \t]*" if old[:1].isspace() else "") + flex(old.lstrip())
    ms = list(re.finditer(pat, t))
    if len(ms) != count:
        raise KeyError(f"{name}: found {len(ms)} times")
    for m in reversed(ms):
        t = t[:m.start()] + new + t[m.end():]
    F[p] = t

def group(name, fn):
    snap = dict(F)
    try:
        fn()
    except KeyError as e:
        F.clear()
        F.update(snap)
        notes.append(f"{name} ({e})")

def span(p, a, b, new, name):
    # everything from marker a up to (not including) marker b
    t = rd(p)
    if t.count(a) != 1:
        raise KeyError(f"{name}: start found {t.count(a)} times")
    i = t.find(a)
    j = t.find(b, i)
    if j < 0:
        raise KeyError(f"{name}: end not found")
    F[p] = t[:i] + new + t[j:]



NEWFILE = {}

def hunk(p, old, new, name):
    t = rd(p)
    # (the exact text first: quick, and right for files as these updates leave them)
    if new in t:
        return
    if t.count(old) == 1:
        F[p] = t.replace(old, new)
        return
    def n(s):
        pat = (r"[ \t]*" if s[:1].isspace() else "") + flex(s.lstrip())
        return len(re.findall(pat, t))
    # (already in: this part of 596 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS595 = "p595: asked by the Control Center's rim" in rd("src/gfx/mod.rs")
except KeyError:
    HAS595 = False
if not HAS595:
    print("!! Update 595 isn't in your files yet. Run the 595 block first, then this one.")
    sys.exit(1)

# ====================== update 596 ======================
def p596_all():
    hunk('src/gfx/mod.rs', "/// p568: the Control Center's rims as they were before 564: on while it draws, off again once it is drawn.\npub fn set_full_rims(on: bool) {\n    FULL_RIMS.with(|c| c.set(on));\n}\n\n/// p568: whether rims are drawn as they were before 564 now.\n", "/// p568: the Control Center's rims as they were before 564: on while it draws, off again once it is drawn.\npub fn set_full_rims(on: bool) {\n    FULL_RIMS.with(|c| c.set(on));\n}\n\nthread_local! {\n    /// p596: how far a lit outline's light reaches from each end, as a share of its usual reach (1: as it always was).\n    /// Every value of the light stays the same; only where it fades is drawn nearer the ends.\n    static RIM_SQUEEZE: std::cell::Cell<f32> = const { std::cell::Cell::new(1.0) };\n}\n\n/// p596: the lit outlines drawn from now on fade `s` as far from their ends (1: as they always did).\npub fn set_rim_squeeze(s: f32) {\n    RIM_SQUEEZE.with(|c| c.set(if s.is_finite() { s.clamp(0.05, 1.0) } else { 1.0 }));\n}\n\n/// p596: how far the lit outlines' light reaches now (see `set_rim_squeeze`).\npub fn rim_squeeze() -> f32 {\n    RIM_SQUEEZE.with(|c| c.get())\n}\n\n/// p568: whether rims are drawn as they were before 564 now.\n", 'p596 src/gfx/mod.rs 1')
    hunk('src/gfx/mod.rs', '            }\n            src[src.len() - 1].1\n        };\n        let mut buf = [D2D1_GRADIENT_STOP::default(); 9];\n        for (slot, &pos) in buf.iter_mut().zip(AT.iter()) {\n            *slot = D2D1_GRADIENT_STOP { position: pos, color: d2c(color_at(warp(pos)).alpha(self.alpha)) };\n        }\n        let n = AT.len();\n        // (corners: across the other diagonal, so the top right and bottom left corners are both half way)\n        let end = if corners {\n            let k = 2.0 * r.w * r.h / (r.w * r.w + r.h * r.h).max(0.01);\n', "            }\n            src[src.len() - 1].1\n        };\n        let mut buf = [D2D1_GRADIENT_STOP::default(); 10];\n        let squeeze = rim_squeeze();\n        let n = if squeeze < 0.999 {\n            // p596: the same light, its fades drawn nearer the ends (the top half's stops pulled toward the start, the\n            // bottom half's toward the end, the middle held between them)\n            for (i, slot) in buf.iter_mut().enumerate() {\n                let (at, pos) =\n                    if i < 5 { (AT[i], AT[i] * squeeze) } else { (AT[i - 1], 1.0 - (1.0 - AT[i - 1]) * squeeze) };\n                *slot = D2D1_GRADIENT_STOP { position: pos, color: d2c(color_at(warp(at)).alpha(self.alpha)) };\n            }\n            buf.len()\n        } else {\n            for (slot, &pos) in buf.iter_mut().zip(AT.iter()) {\n                *slot = D2D1_GRADIENT_STOP { position: pos, color: d2c(color_at(warp(pos)).alpha(self.alpha)) };\n            }\n            AT.len()\n        };\n        // (corners: across the other diagonal, so the top right and bottom left corners are both half way)\n        let end = if corners {\n            let k = 2.0 * r.w * r.h / (r.w * r.w + r.h * r.h).max(0.01);\n", 'p596 src/gfx/mod.rs 2')
    hunk('src/menubar.rs', '/// it (its "full rims", p568) instead of the thinner rim everything else had since 564. With the thick look off, the\n/// clear glass\'s thin dim edge, as the tiles have then.\npub(crate) fn cc_rim(p: &Painter, r: Rect, rad: f32) {\n    let was = crate::gfx::full_rims();\n    crate::gfx::set_full_rims(true);\n    if thick_glass() {\n        thick_rim(p, r, rad);\n    } else {\n        p.stroke_rounded(r.inset(0.5), (rad - 0.5).max(0.0), 1.0, Color::white(0.07));\n    }\n    crate::gfx::set_full_rims(was);\n}\n\n/// A Control Center tile being held swells: its rim is drawn swollen with it (by the rims), not here.\nfn swollen(r: Rect) -> bool {\n', '/// it (its "full rims", p568) instead of the thinner rim everything else had since 564. With the thick look off, the\n/// clear glass\'s thin dim edge, as the tiles have then.\npub(crate) fn cc_rim(p: &Painter, r: Rect, rad: f32) {\n    // (the Control Center itself draws with its full rims on: there it stays exactly as it is)\n    let was = crate::gfx::full_rims();\n    crate::gfx::set_full_rims(true);\n    // p596: everywhere else the light fades out just before the corners, as on the Control Center\'s big tiles (gone\n    // about 1.33 corner radii from the edge), however tall the glass is: it used to reach a fifth of the height, which\n    // ran it far down the sides of a tall panel. Capsules and short glass are as they were. Every value stays the same.\n    let squeeze =\n        if was { 1.0 } else { (CORNER_REACH * rad.min(r.w * 0.5).min(r.h * 0.5) / (0.2 * r.h).max(0.01)).min(1.0) };\n    let old = crate::gfx::rim_squeeze();\n    crate::gfx::set_rim_squeeze(squeeze);\n    if thick_glass() {\n        thick_rim(p, r, rad);\n    } else {\n        p.stroke_rounded(r.inset(0.5), (rad - 0.5).max(0.0), 1.0, Color::white(0.07));\n    }\n    crate::gfx::set_rim_squeeze(old);\n    crate::gfx::set_full_rims(was);\n}\n\n/// p596: how far from the edge the rim\'s light has faded out, in corner radii (the Control Center\'s 173-point tiles with\n/// 26-point corners: a fifth of 173 is 1.33 times 26), just before the smooth corner meets the straight side.\nconst CORNER_REACH: f32 = 1.33;\n\n/// A Control Center tile being held swells: its rim is drawn swollen with it (by the rims), not here.\nfn swollen(r: Rect) -> bool {\n', 'p596 src/menubar.rs 1')

group("596", p596_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p596 could not apply:", n)
    print("!! Nothing was changed (596 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p596 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.596"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p596_notes.md <<'NOTES'
# Dynamic Notch 3.0.596

- The rim's light now ends just before the corners on every piece of glass except Control Center. Before, it reached
  a fifth of the way down any piece, so on tall ones (menus, the launcher's results, the Siri window, tall widgets,
  alerts) it ran well down the sides. Now it fades out just before the smooth corner turns into the straight side, the
  same spot where it already ended on Control Center's big tiles.
- Nothing else about the rim changed: same brightness, width, colours and dark side line, just where the fade happens.
  Capsule buttons and short pieces already ended at the corner, so they look the same.
- Control Center is exactly as it was.
NOTES
touch .gitignore
for p in "/target" "/dist" "/DynamicNotch-Setup.exe" ".env" ".env.*"; do grep -qxF "$p" .gitignore || echo "$p" >> .gitignore; done
git rm --cached -q --ignore-unmatch DynamicNotch-Setup.exe >/dev/null 2>&1 || true
git add -A
if git diff --cached -U0 | grep -E '^\+' | grep -qE '(gsk_[A-Za-z0-9]{20,}|sk-or-v1-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{30,}|tvly-[A-Za-z0-9]{20,}|nvapi-[A-Za-z0-9_-]{20,}|sk-ant-[A-Za-z0-9_-]{20,})'; then
  git reset -q
  echo "!! Built, but NOT published: something that looks like an API key is in your changes."
  exit 1
fi
{ echo "Update $V"; echo; cat /tmp/p596_notes.md; } > /tmp/p596_msg.txt
git commit -q -F /tmp/p596_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p596_rel && mkdir -p /tmp/p596_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p596_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p596_rel/
# p577: the release goes to the repo GitHub really knows (its name after any move or rename), named outright, and
# the saved address is brought up to date (an old one made 575's and 576's releases fail)
OR=$(git remote get-url origin | sed -E 's#^.*github\.com[:/]##; s#\.git$##')
R=$(gh api "repos/$OR" --jq .full_name 2>/dev/null || true)
[ -n "$R" ] || R="$OR"
if [ "$R" != "$OR" ]; then
  git remote set-url origin "https://github.com/$R.git" && echo "== Saved GitHub address brought up to date: $R"
fi
REL=0
if gh release view "v$V" --repo "$R" >/dev/null 2>&1; then
  gh release upload "v$V" /tmp/p596_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p596_notes.md && REL=1
else
  gh release create "v$V" /tmp/p596_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p596_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 596 built"
EOF
