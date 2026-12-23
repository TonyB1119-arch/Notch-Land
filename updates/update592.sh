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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing"; do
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
rm -rf /tmp/p592_bak && mkdir -p /tmp/p592_bak
cp -r src /tmp/p592_bak/src
cp Cargo.toml /tmp/p592_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p592_bak/Cargo.lock
restore() {
  [ -d /tmp/p592_bak/src ] && rm -rf src && cp -r /tmp/p592_bak/src src
  cp /tmp/p592_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p592_bak/Cargo.lock ] && cp /tmp/p592_bak/Cargo.lock Cargo.lock
  echo "!! update 592 was undone, your files are as they were"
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
    # (already in: this part of 592 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS591 = "p591: Siri's card rounder" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS591 = False
if not HAS591:
    print("!! Update 591 isn't in your files yet. Run the 591 block first, then this one.")
    sys.exit(1)

# ====================== update 592 ======================
def p592_all():
    hunk('src/gfx/mod.rs', "    /// Rounded shapes get smooth corners (Apple's continuous corners: the curve starts earlier along the edge and\n    /// eases into the corner, instead of a round arc that starts all at once). Off unless a window turns it on.\n    pub smooth: bool,\n    /// p565: the clips in force, oldest first.\n    clips: std::cell::RefCell<Vec<ClipRec>>,\n}\n", "    /// Rounded shapes get smooth corners (Apple's continuous corners: the curve starts earlier along the edge and\n    /// eases into the corner, instead of a round arc that starts all at once). Off unless a window turns it on.\n    pub smooth: bool,\n    /// p592: how much smoothing those corners get (1 = full, as before; 0 = a plain round corner). A window can draw\n    /// with less (Siri's panel and window: half).\n    pub smoothing: f32,\n    /// p565: the clips in force, oldest first.\n    clips: std::cell::RefCell<Vec<ClipRec>>,\n}\n", 'p592 src/gfx/mod.rs 1')
    hunk('src/gfx/mod.rs', '            local: Matrix3x2::identity(),\n            dc1,\n            smooth: false,\n            clips: std::cell::RefCell::new(Vec::new()),\n        }\n    }\n', '            local: Matrix3x2::identity(),\n            dc1,\n            smooth: false,\n            smoothing: 1.0,\n            clips: std::cell::RefCell::new(Vec::new()),\n        }\n    }\n', 'p592 src/gfx/mod.rs 2')
    hunk('src/gfx/mod.rs', '        }\n    }\n\n    pub fn fill_rounded(&self, r: Rect, radius: f32, c: Color) {\n        if c.a * self.alpha <= 0.001 || r.w <= 0.0 || r.h <= 0.0 {\n            return;\n', "        }\n    }\n\n    /// p592: a kept shape's kind with its smoothing in it (full smoothing keeps the kind as it was), so shapes with\n    /// less smoothing are kept apart from the others.\n    fn smooth_kind(&self, base: u8) -> u8 {\n        let s8 = (self.smoothing.clamp(0.0, 1.0) * 8.0).round() as u8;\n        if s8 >= 8 {\n            base\n        } else {\n            160 + s8 * 10 + (base - 10)\n        }\n    }\n\n    pub fn fill_rounded(&self, r: Rect, radius: f32, c: Color) {\n        if c.a * self.alpha <= 0.001 || r.w <= 0.0 || r.h <= 0.0 {\n            return;\n", 'p592 src/gfx/mod.rs 3')
    hunk('src/gfx/mod.rs', '            self.fill_rect(r, c);\n            return;\n        }\n        let key = (if self.smooth { 11 } else { 1 }, q(r.w), q(r.h), q(rad), 0);\n        let smooth = self.smooth;\n        self.fill_cached(key, r.x, r.y, c, |b| {\n            let local = Rect::new(0.0, 0.0, uq(key.1), uq(key.2));\n', '            self.fill_rect(r, c);\n            return;\n        }\n        let key = (if self.smooth { self.smooth_kind(11) } else { 1 }, q(r.w), q(r.h), q(rad), 0);\n        let smooth = self.smooth;\n        self.fill_cached(key, r.x, r.y, c, |b| {\n            let local = Rect::new(0.0, 0.0, uq(key.1), uq(key.2));\n', 'p592 src/gfx/mod.rs 4')
    hunk('src/gfx/mod.rs', '            return;\n        }\n        let rad = radius.min(r.w * 0.5).min(r.h * 0.5);\n        let key = (if self.smooth { 12 } else { 2 }, q(r.w), q(r.h), q(rad), q(width));\n        let smooth = self.smooth;\n        self.fill_cached(key, r.x, r.y, c, |b| {\n            let (w, ht, rad, h) = (uq(key.1), uq(key.2), uq(key.3), uq(key.4) * 0.5);\n', '            return;\n        }\n        let rad = radius.min(r.w * 0.5).min(r.h * 0.5);\n        let key = (if self.smooth { self.smooth_kind(12) } else { 2 }, q(r.w), q(r.h), q(rad), q(width));\n        let smooth = self.smooth;\n        self.fill_cached(key, r.x, r.y, c, |b| {\n            let (w, ht, rad, h) = (uq(key.1), uq(key.2), uq(key.3), uq(key.4) * 0.5);\n', 'p592 src/gfx/mod.rs 5')
    hunk('src/gfx/mod.rs', '            let path = self.gfx.d2d_factory.CreatePathGeometry().ok()?;\n            let sink = path.Open().ok()?;\n            sink.SetFillMode(D2D1_FILL_MODE_WINDING);\n            let b = PathBuilder { sink: sink.clone(), open: std::cell::Cell::new(false) };\n            build(&b);\n            b.finish();\n            sink.Close().ok()?;\n', '            let path = self.gfx.d2d_factory.CreatePathGeometry().ok()?;\n            let sink = path.Open().ok()?;\n            sink.SetFillMode(D2D1_FILL_MODE_WINDING);\n            let b = PathBuilder {\n                sink: sink.clone(),\n                open: std::cell::Cell::new(false),\n                smoothing: self.smoothing.clamp(0.0, 1.0),\n            };\n            build(&b);\n            b.finish();\n            sink.Close().ok()?;\n', 'p592 src/gfx/mod.rs 6')
    hunk('src/gfx/mod.rs', "        // (kept by the corner's size in whole device px, its smoothing in eighths, the glow's width, the light's\n        // direction in 32 steps and the screen's scale: a shape that changes size as it moves reuses a few pictures, not a new one a frame)\n        let rad_px = (rad * sc).round();\n        let sm =\n            if self.smooth && rad > 0.01 { ((budget / rad - 1.0).clamp(0.0, 1.0) * 8.0).round() / 8.0 } else { 0.0 };\n        let reach_px = ((1.0 + sm) * rad_px).min((budget * sc).ceil());\n        // p583: a circle keeps its rim as it was; on every other shape the light fades out sooner round the corners\n        let round = (r.w - r.h).abs() * sc < 1.0 && reach_px >= budget * sc - 1.0;\n", "        // (kept by the corner's size in whole device px, its smoothing in eighths, the glow's width, the light's\n        // direction in 32 steps and the screen's scale: a shape that changes size as it moves reuses a few pictures, not a new one a frame)\n        let rad_px = (rad * sc).round();\n        let sm = if self.smooth && rad > 0.01 {\n            ((budget / rad - 1.0).clamp(0.0, self.smoothing.clamp(0.0, 1.0)) * 8.0).round() / 8.0\n        } else {\n            0.0\n        };\n        let reach_px = ((1.0 + sm) * rad_px).min((budget * sc).ceil());\n        // p583: a circle keeps its rim as it was; on every other shape the light fades out sooner round the corners\n        let round = (r.w - r.h).abs() * sc < 1.0 && reach_px >= budget * sc - 1.0;\n", 'p592 src/gfx/mod.rs 7')
    hunk('src/gfx/mod.rs', 'pub struct PathBuilder {\n    sink: ID2D1GeometrySink,\n    open: std::cell::Cell<bool>,\n}\n\nimpl PathBuilder {\n', "pub struct PathBuilder {\n    sink: ID2D1GeometrySink,\n    open: std::cell::Cell<bool>,\n    /// p592: the painter's smoothing for smooth corners.\n    smoothing: f32,\n}\n\nimpl PathBuilder {\n", 'p592 src/gfx/mod.rs 8')
    hunk('src/gfx/mod.rs', '    }\n\n    fn smooth_outline(&self, r: Rect, radius: f32, ccw: bool) {\n        const SMOOTH: f32 = 1.0;\n        let rad = radius.min(r.w * 0.5).min(r.h * 0.5).max(0.0);\n        if rad <= 0.01 {\n            self.rounded_rect(r, 0.0, !ccw);\n', '    }\n\n    fn smooth_outline(&self, r: Rect, radius: f32, ccw: bool) {\n        let rad = radius.min(r.w * 0.5).min(r.h * 0.5).max(0.0);\n        if rad <= 0.01 {\n            self.rounded_rect(r, 0.0, !ccw);\n', 'p592 src/gfx/mod.rs 9')
    hunk('src/gfx/mod.rs', '        }\n        // how far along each edge the corner reaches, and its smoothing, within the room there is\n        let budget = r.w.min(r.h) * 0.5;\n        let s = SMOOTH.min((budget / rad - 1.0).max(0.0));\n        let p = ((1.0 + s) * rad).min(budget);\n        let arc = 90.0 * (1.0 - s);\n        let arc_len = (arc * 0.5).to_radians().sin() * rad * std::f32::consts::SQRT_2;\n', '        }\n        // how far along each edge the corner reaches, and its smoothing, within the room there is\n        let budget = r.w.min(r.h) * 0.5;\n        let s = self.smoothing.min((budget / rad - 1.0).max(0.0));\n        let p = ((1.0 + s) * rad).min(budget);\n        let arc = 90.0 * (1.0 - s);\n        let arc_len = (arc * 0.5).to_radians().sin() * rad * std::f32::consts::SQRT_2;\n', 'p592 src/gfx/mod.rs 10')
    hunk('src/gfx/mod.rs', "        let (r, radius, width) = (r.expand(d), radius + d, nw);\n        let Some(dc1) = &self.dc1 else { return };\n        let rad = radius.min(r.w * 0.5).min(r.h * 0.5);\n        let key: RKey = (if self.smooth { 19 } else { 9 }, q(r.w), q(r.h), q(rad), q(width));\n        // p571: the light fades out sooner along each side (Apple's): the lit ends of the outline are drawn about a\n        // quarter shorter, the dim middle longer, the corners as bright as before\n        // (p573: the light on the rims ends sooner: the lit ends are about half as long again)\n", "        let (r, radius, width) = (r.expand(d), radius + d, nw);\n        let Some(dc1) = &self.dc1 else { return };\n        let rad = radius.min(r.w * 0.5).min(r.h * 0.5);\n        let key: RKey = (if self.smooth { self.smooth_kind(19) } else { 9 }, q(r.w), q(r.h), q(rad), q(width));\n        // p571: the light fades out sooner along each side (Apple's): the lit ends of the outline are drawn about a\n        // quarter shorter, the dim middle longer, the corners as bright as before\n        // (p573: the light on the rims ends sooner: the lit ends are about half as long again)\n", 'p592 src/gfx/mod.rs 11')
    hunk('src/gfx/mod.rs', "                let (w, ht, rd, h) = (uq(key.1), uq(key.2), uq(key.3), uq(key.4) * 0.5);\n                let local = Rect::new(0.0, 0.0, w, ht);\n                // (Apple's smooth corners when the painter draws them, so the light lies exactly on the glass's edge)\n                if key.0 == 19 {\n                    b.smooth_rounded_rect(local.expand(h), rd + h);\n                } else {\n                    b.rounded_rect(local.expand(h), rd + h, true);\n                }\n                let inner = local.inset(h);\n                if inner.w > 0.0 && inner.h > 0.0 {\n                    if key.0 == 19 {\n                        b.smooth_rounded_rect_ccw(inner, (rd - h).max(0.0));\n                    } else {\n                        b.rounded_rect(inner, (rd - h).max(0.0), false);\n", "                let (w, ht, rd, h) = (uq(key.1), uq(key.2), uq(key.3), uq(key.4) * 0.5);\n                let local = Rect::new(0.0, 0.0, w, ht);\n                // (Apple's smooth corners when the painter draws them, so the light lies exactly on the glass's edge)\n                if key.0 != 9 {\n                    b.smooth_rounded_rect(local.expand(h), rd + h);\n                } else {\n                    b.rounded_rect(local.expand(h), rd + h, true);\n                }\n                let inner = local.inset(h);\n                if inner.w > 0.0 && inner.h > 0.0 {\n                    if key.0 != 9 {\n                        b.smooth_rounded_rect_ccw(inner, (rd - h).max(0.0));\n                    } else {\n                        b.rounded_rect(inner, (rd - h).max(0.0), false);\n", 'p592 src/gfx/mod.rs 12')
    hunk('src/launcher/mac27.rs', '    }\n    out\n}\n\n/// A rounded rectangle as a path.\nfn rr(b: &crate::gfx::PathBuilder, r: Rect, rad: f32) {\n', "    }\n    out\n}\n\n/// p592: how much of Apple's corner smoothing Siri's panel and window get (1 = full, as the rest of the app).\npub(super) const SIRI_SMOOTHING: f32 = 0.5;\n\n/// A rounded rectangle as a path.\nfn rr(b: &crate::gfx::PathBuilder, r: Rect, rad: f32) {\n", 'p592 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', "            let mut p = Painter::new(dc, gfx, &mut self.res, sc, ex() * sc, 0.0);\n            // the launcher's panels (the results, Siri's card) get Apple's smooth corners\n            p.smooth = true;\n            p.clear();\n            p.alpha = e;\n            {\n", "            let mut p = Painter::new(dc, gfx, &mut self.res, sc, ex() * sc, 0.0);\n            // the launcher's panels (the results, Siri's card) get Apple's smooth corners\n            p.smooth = true;\n            // p592: Siri's card with half the smoothing (it eases in as the card grows from the bar)\n            p.smoothing = 1.0 - (1.0 - SIRI_SMOOTHING) * card_t;\n            p.clear();\n            p.alpha = e;\n            {\n", 'p592 src/launcher/mac27.rs 2')
    hunk('src/launcher/siri.rs', "        {\n            let mut p = Painter::new(dc, gfx, &mut self.res, sc, 0.0, 0.0);\n            p.smooth = true;\n            p.clear();\n            let light = apps_light();\n            // (p565: the window's dark grey: the fades and the cards on it are worked out from it)\n", "        {\n            let mut p = Painter::new(dc, gfx, &mut self.res, sc, 0.0, 0.0);\n            p.smooth = true;\n            // p592: corners half as smoothed as the rest of the app (they looked too soft at full smoothing)\n            p.smoothing = super::SIRI_SMOOTHING;\n            p.clear();\n            let light = apps_light();\n            // (p565: the window's dark grey: the fades and the cards on it are worked out from it)\n", 'p592 src/launcher/siri.rs 1')

group("592", p592_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p592 could not apply:", n)
    print("!! Nothing was changed (592 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p592 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.592"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p592_notes.md <<'NOTES'
# Dynamic Notch 3.0.592

- Siri's panel and Siri's window have less corner smoothing: half of Apple's full continuous-corner easing, so
  the corners read as cleaner, rounder curves instead of very soft, stretched ones. Everything else keeps its corners as before.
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
{ echo "Update $V"; echo; cat /tmp/p592_notes.md; } > /tmp/p592_msg.txt
git commit -q -F /tmp/p592_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p592_rel && mkdir -p /tmp/p592_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p592_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p592_rel/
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
  gh release upload "v$V" /tmp/p592_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p592_notes.md && REL=1
else
  gh release create "v$V" /tmp/p592_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p592_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 592 built"
EOF
