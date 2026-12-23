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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing" "p593: the tile every icon in the launcher sits on" "p594: (x, y) is where the outline already is" "p595: asked by the Control Center's rim" "p596: how far a lit outline's light reaches" "p597: how far the loudness has to turn back" "p598: the line round the ball that marks its shape" "p599: how far up the panel still is"; do
    # (574's new orb replaces the code that held the 572 mark, so having 574 counts as having 572)
    HAVE=$(cat src/launcher/mac27.rs src/updater.rs src/alerts.rs src/gfx/mod.rs src/menubar.rs src/glasscap.rs 2>/dev/null | grep -cF -e "$k" -e "p583: quiet, as Apple's listening orb" || true)
    [ "$k" = "p572: light adds up" ] || HAVE=$(cat src/launcher/mac27.rs src/updater.rs src/alerts.rs src/gfx/mod.rs src/menubar.rs src/glasscap.rs 2>/dev/null | grep -cF "$k" || true)
    if { git show "$UP:src/launcher/mac27.rs"; git show "$UP:src/updater.rs"; git show "$UP:src/alerts.rs"; git show "$UP:src/gfx/mod.rs"; git show "$UP:src/menubar.rs"; git show "$UP:src/glasscap.rs"; } 2>/dev/null | grep -qF "$k" && [ "$HAVE" = 0 ]; then OK=0; fi
  done
  if [ "$OK" = 1 ]; then
    git reset -q --soft "$UP"
    echo "== Lined your history up with GitHub's ($UP); your files are unchanged"
  else
    echo "!! GitHub has newer changes than your files. Download a fresh zip, run the zip block, then this one."
    exit 1
  fi
fi
rm -rf /tmp/p599_bak && mkdir -p /tmp/p599_bak
cp -r src /tmp/p599_bak/src
cp Cargo.toml /tmp/p599_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p599_bak/Cargo.lock
restore() {
  [ -d /tmp/p599_bak/src ] && rm -rf src && cp -r /tmp/p599_bak/src src
  cp /tmp/p599_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p599_bak/Cargo.lock ] && cp /tmp/p599_bak/Cargo.lock Cargo.lock
  echo "!! update 599 was undone, your files are as they were"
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
    # (already in: this part of 599 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS598 = "p598: the line round the ball that marks its shape" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS598 = False
if not HAS598:
    print("!! Update 598 isn't in your files yet. Run the 598 block first, then this one.")
    sys.exit(1)

# ====================== update 599 ======================
def p599_all():
    hunk('src/glasscap.rs', "/// bends, as on Apple's menus.\nconst MENU_DEEP: f32 = 18.0;\n\nfn build_maps(dc: &ID2D1DeviceContext, key: [i32; 6]) -> Result<Maps> {\n    // the results fading down (1 gently, 2 to a light blur), and the style under it\n    let fade = (key[4] / 16) % 4;\n", "/// bends, as on Apple's menus.\nconst MENU_DEEP: f32 = 18.0;\n\n/// p599: how thick the Control Center's and the widgets' clear glass is at most (screen pixels): a thin edge bends, so\n/// what lies behind a tile is not pulled in and bent across it.\nconst CC_DEEP: f32 = 26.0;\n\nfn build_maps(dc: &ID2D1DeviceContext, key: [i32; 6]) -> Result<Maps> {\n    // the results fading down (1 gently, 2 to a light blur), and the style under it\n    let fade = (key[4] / 16) % 4;\n", 'p599 src/glasscap.rs 1')
    hunk('src/glasscap.rs', "    let deep =\n        (w.min(h)).min(f32::from_bits(CLEAR_BAND.load(std::sync::atomic::Ordering::Relaxed)) / DOWN * CLEAR_THICK);\n    // (a menu: Apple's thin edge, the same on a long list as on a short one)\n    let deep = if clear && cc && (key[4] / 64) % 64 == 1 { deep.min(MENU_DEEP / DOWN) } else { deep };\n    let band = if clear { (deep * CLEAR_DEPTH).max(1.0) } else { band };\n    // how much the inside bend stretches (1 = none); the rim then shows what lies (1 - 1/q) of the band inside\n    let q = 1.0 + 3.0 * amt * (pull_k / 1.6);\n", "    let deep =\n        (w.min(h)).min(f32::from_bits(CLEAR_BAND.load(std::sync::atomic::Ordering::Relaxed)) / DOWN * CLEAR_THICK);\n    // (a menu: Apple's thin edge, the same on a long list as on a short one)\n    let deep = if clear && cc && (key[4] / 64) % 64 == 1 {\n        deep.min(MENU_DEEP / DOWN)\n    } else if clear && cc {\n        deep.min(CC_DEEP / DOWN)\n    } else {\n        deep\n    };\n    let band = if clear { (deep * CLEAR_DEPTH).max(1.0) } else { band };\n    // how much the inside bend stretches (1 = none); the rim then shows what lies (1 - 1/q) of the band inside\n    let q = 1.0 + 3.0 * amt * (pull_k / 1.6);\n", 'p599 src/glasscap.rs 2')
    hunk('src/menubar.rs', "        crate::glasscap::see_widgets(self.pan.is_some() || crate::toasts::active());\n        // (clear glass blurs more gently: 5 px instead of 8)\n        // (Apple's measured blur on the clear glass, as in macOS 26's Control Center)\n        crate::glasscap::set_cc_blur(if self.cfg.clear_glass { 5.5 } else { 8.0 });\n        crate::glasscap::set_clear_bend(self.cfg.clear_glass);\n        // (a fifth of a Control Center button, 78 dips)\n        crate::glasscap::set_clear_band(30.0 * self.scale);\n", "        crate::glasscap::see_widgets(self.pan.is_some() || crate::toasts::active());\n        // (clear glass blurs more gently: 5 px instead of 8)\n        // (Apple's measured blur on the clear glass, as in macOS 26's Control Center)\n        // p599: the Control Center's and the widgets' glass blurs what is behind it more, so words behind it don't show\n        crate::glasscap::set_cc_blur(if self.cfg.clear_glass { 9.0 } else { 12.0 });\n        crate::glasscap::set_clear_bend(self.cfg.clear_glass);\n        // (a fifth of a Control Center button, 78 dips)\n        crate::glasscap::set_clear_band(30.0 * self.scale);\n", 'p599 src/menubar.rs 1')
    hunk('src/menubar.rs', '        {\n            let lp = self.lay.panel;\n            let (zx, zy) = if lp.w > 1.0 { (lp.cx(), lp.cy()) } else { (self.win_w - 199.0, 300.0) };\n            Some((1.0 + 0.06 * (1.0 - e), zx, zy))\n        } else {\n            None\n        };\n        FOCUS_T.store(e.to_bits(), Ordering::Relaxed);\n        let seek_now = match self.drag {\n', '        {\n            let lp = self.lay.panel;\n            let (zx, zy) = if lp.w > 1.0 { (lp.cx(), lp.cy()) } else { (self.win_w - 199.0, 300.0) };\n            // p599: no zoom any more: a size that changes every frame makes every piece of glass be made again (the\n            // stutter); the panel fades in with a short slide down instead, its glass only moving\n            Some((1.0, zx, zy))\n        } else {\n            None\n        };\n        // p599: how far up the panel still is as it comes in (or goes): the glass and the contents slide together\n        let cc_slide = if morph.is_none() && cc_zoom.is_some() {\n            let u = 1.0 - e;\n            -10.0 * u * u\n        } else {\n            0.0\n        };\n        FOCUS_T.store(e.to_bits(), Ordering::Relaxed);\n        let seek_now = match self.drag {\n', 'p599 src/menubar.rs 2')
    hunk('src/menubar.rs', '                if pn == Panel::Ctl(Ctl::Media) {\n                    // the big player: the size of the Control Center, in its place, with the same zoom\n                    match cc_zoom {\n                        Some((zs, zx, zy)) => morph_local(&mut p, zs, zx, zy, dy, mw),\n                        None => p.set_local(s, win_w - 199.0, 54.0, 0.0, off),\n                    }\n                    p.alpha = fa;\n', '                if pn == Panel::Ctl(Ctl::Media) {\n                    // the big player: the size of the Control Center, in its place, with the same zoom\n                    match cc_zoom {\n                        Some((zs, zx, zy)) => morph_local(&mut p, zs, zx, zy, dy + cc_slide, mw),\n                        None => p.set_local(s, win_w - 199.0, 54.0, 0.0, off),\n                    }\n                    p.alpha = fa;\n', 'p599 src/menubar.rs 3')
    hunk('src/menubar.rs', '                        let (x, w, top) = drop_geom(pn, capr, win_w);\n                        // (as the Control Center: in from a little larger, settling as it fades in)\n                        match cc_zoom {\n                            Some((zs, zx, zy)) => morph_local(&mut p, zs, zx, zy, dy, mw),\n                            None => p.set_local(s, x + w * 0.5, top, 0.0, off),\n                        }\n                        p.alpha = fa;\n', '                        let (x, w, top) = drop_geom(pn, capr, win_w);\n                        // (as the Control Center: in from a little larger, settling as it fades in)\n                        match cc_zoom {\n                            Some((zs, zx, zy)) => morph_local(&mut p, zs, zx, zy, dy + cc_slide, mw),\n                            None => p.set_local(s, x + w * 0.5, top, 0.0, off),\n                        }\n                        p.alpha = fa;\n', 'p599 src/menubar.rs 4')
    hunk('src/menubar.rs', '                } else {\n                    let (ox, oy) = if pn == Panel::Clock { (win_w - 335.0, 56.0) } else { (win_w - 199.0, 54.0) };\n                    match cc_zoom {\n                        Some((zs, zx, zy)) => morph_local(&mut p, zs, zx, zy, dy, mw),\n                        None => p.set_local(s, ox, oy, 0.0, off),\n                    }\n                    p.alpha = fa;\n', '                } else {\n                    let (ox, oy) = if pn == Panel::Clock { (win_w - 335.0, 56.0) } else { (win_w - 199.0, 54.0) };\n                    match cc_zoom {\n                        Some((zs, zx, zy)) => morph_local(&mut p, zs, zx, zy, dy + cc_slide, mw),\n                        None => p.set_local(s, ox, oy, 0.0, off),\n                    }\n                    p.alpha = fa;\n', 'p599 src/menubar.rs 5')
    hunk('src/menubar.rs', "                    CC_BULGE.lock().ok().and_then(|g| g.iter().find(|(q, _)| q == r).map(|(_, k)| *k)).unwrap_or(1.0);\n                let r = if (k - 1.0).abs() > 0.0005 { Rect::centered(r.cx(), r.cy(), r.w * k, r.h * k) } else { *r };\n                let (r, rad) = match cc_zoom {\n                    Some((zs, zx, zy)) => {\n                        (Rect::new(zx + (r.x - zx) * zs, zy + (r.y - zy) * zs, r.w * zs, r.h * zs), *rad * k * zs)\n                    }\n                    None => (r, *rad * k),\n                };\n                // (while it morphs the glass is rounder: a drop growing into the panel's shape)\n", "                    CC_BULGE.lock().ok().and_then(|g| g.iter().find(|(q, _)| q == r).map(|(_, k)| *k)).unwrap_or(1.0);\n                let r = if (k - 1.0).abs() > 0.0005 { Rect::centered(r.cx(), r.cy(), r.w * k, r.h * k) } else { *r };\n                let (r, rad) = match cc_zoom {\n                    Some((zs, zx, zy)) => (\n                        Rect::new(zx + (r.x - zx) * zs, zy + (r.y - zy) * zs + cc_slide, r.w * zs, r.h * zs),\n                        *rad * k * zs,\n                    ),\n                    None => (r, *rad * k),\n                };\n                // (while it morphs the glass is rounder: a drop growing into the panel's shape)\n", 'p599 src/menubar.rs 6')

group("599", p599_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p599 could not apply:", n)
    print("!! Nothing was changed (599 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p599 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.599"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p599_notes.md <<'NOTES'
# Dynamic Notch 3.0.599

- Control Center and the clock's widgets open and close smoothly: they fade in with a short slide down instead of
  zooming. The zoom changed every tile's size each frame, so the glass of every tile had to be made again over and over
  while the panel opened or closed, which made it stutter and pop.
- Their glass looks calmer: only a thin edge bends what is behind it (it used to pull in and bend a band up to about 56
  pixels deep across each tile), and it blurs what is behind it more, so words behind a tile no longer show through
  sharp and warped.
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
{ echo "Update $V"; echo; cat /tmp/p599_notes.md; } > /tmp/p599_msg.txt
git commit -q -F /tmp/p599_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p599_rel && mkdir -p /tmp/p599_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p599_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p599_rel/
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
  gh release upload "v$V" /tmp/p599_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p599_notes.md && REL=1
else
  gh release create "v$V" /tmp/p599_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p599_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 599 built"
EOF
