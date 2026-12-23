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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing" "p593: the tile every icon in the launcher sits on" "p594: (x, y) is where the outline already is" "p595: asked by the Control Center's rim" "p596: how far a lit outline's light reaches" "p597: how far the loudness has to turn back" "p598: the line round the ball that marks its shape" "p600: the Control Center opens as it did before 599" "p601: only zooming: the shape it has, stretched"; do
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
rm -rf /tmp/p601_bak && mkdir -p /tmp/p601_bak
cp -r src /tmp/p601_bak/src
cp Cargo.toml /tmp/p601_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p601_bak/Cargo.lock
restore() {
  [ -d /tmp/p601_bak/src ] && rm -rf src && cp -r /tmp/p601_bak/src src
  cp /tmp/p601_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p601_bak/Cargo.lock ] && cp /tmp/p601_bak/Cargo.lock Cargo.lock
  echo "!! update 601 was undone, your files are as they were"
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
    # (already in: this part of 601 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS600 = "p600: the Control Center opens as it did before 599" in rd("src/menubar.rs")
except KeyError:
    HAS600 = False
if not HAS600:
    print("!! Update 600 isn't in your files yet. Run the 600 block first, then this one.")
    sys.exit(1)

# ====================== update 601 ======================
def p601_all():
    hunk('src/glasscap.rs', "    /// p569: a widget's glass shows only the desktop: where its picture of the screen was last taken (full pixels; it\n    /// is kept while a window lies over the widget)\n    wall_at: Cell<[f32; 4]>,\n}\n\nstruct Gpu {\n", "    /// p569: a widget's glass shows only the desktop: where its picture of the screen was last taken (full pixels; it\n    /// is kept while a window lies over the widget)\n    wall_at: Cell<[f32; 4]>,\n    /// p601: how much it is drawn stretched (1 = as made; the Control Center zooming as it opens and closes), and the\n    /// last size it was asked for with when that came (the exact shape is made once that has held still)\n    zoom: Cell<(f32, f32)>,\n    seen: Cell<([i32; 6], Instant)>,\n}\n\n/// p601: a piece of the Control Center's or the widgets' glass that is only scaled (it zooms as it opens and closes): how much\n/// its shape is drawn stretched, until its size has held still for a moment. Making the shape again costs the glass 70 - 110 ms\n/// for a whole panel, and it was made again and again while the panel zoomed, so the glass fell behind.\nfn zoom_of(m: &Maps, key: &[i32; 6], shape: &[f32; 6], style: u8) -> Option<(f32, f32)> {\n    if m.key == *key || m.key[3..] != key[3..] || !matches!(style & 15, 8 | 9 | 10) {\n        return None;\n    }\n    let (w0, h0) = (m.key[0].max(1) as f32, m.key[1].max(1) as f32);\n    let (zx, zy) = (shape[2] / DOWN / w0, shape[3] / DOWN / h0);\n    // (the same shape, larger or smaller: its sides and its corners all scaled alike)\n    let even = (zx - zy).abs() < 0.03 + 2.0 / w0.min(h0);\n    let round = m.key[2] < 3 || (key[2] as f32 / m.key[2] as f32 - zx).abs() < 0.1 + 1.5 / m.key[2] as f32;\n    if !even || !round || !(0.8..1.25).contains(&zx) || !(0.8..1.25).contains(&zy) {\n        return None;\n    }\n    let (k, t) = m.seen.get();\n    if k != *key {\n        m.seen.set((*key, Instant::now()));\n        return Some((zx, zy));\n    }\n    (t.elapsed() < std::time::Duration::from_millis(90)).then_some((zx, zy))\n}\n\nstruct Gpu {\n", 'p601 src/glasscap.rs 1')
    hunk('src/glasscap.rs', '    /// (small pixels: left, top, right, bottom)\n    widget: bool,\n    own: [f32; 4],\n}\n\nfn draw(gpu: &Gpu, pieces: &mut HashMap<(usize, usize), Piece>, frame: Option<&Direct3D11CaptureFrame>) -> Result<()> {\n', '    /// (small pixels: left, top, right, bottom)\n    widget: bool,\n    own: [f32; 4],\n    /// p601: how much it is drawn stretched (1 = as made)\n    z: (f32, f32),\n}\n\nfn draw(gpu: &Gpu, pieces: &mut HashMap<(usize, usize), Piece>, frame: Option<&Direct3D11CaptureFrame>) -> Result<()> {\n', 'p601 src/glasscap.rs 2')
    hunk('src/glasscap.rs', '            // (its window is hidden: left out)\n            let Some((wl, wt)) = at else { continue };\n            let key = map_key(&p.shape, p.style);\n            // (while it resizes, the shape is kept for 45 ms before it is made again: only the size differs, and making it\n            // is costly; the exact shape follows a moment after it settles)\n            let recent = p.maps.as_ref().is_some_and(|m| {\n                m.key != key && m.key[3..] == key[3..] && m.made.elapsed() < std::time::Duration::from_millis(45)\n            });\n            if recent {\n                REDO.store(true, std::sync::atomic::Ordering::Relaxed);\n            }\n', '            // (its window is hidden: left out)\n            let Some((wl, wt)) = at else { continue };\n            let key = map_key(&p.shape, p.style);\n            // p601: only zooming: the shape it has, stretched (the exact one is made once it holds still)\n            let zoom = p.maps.as_ref().and_then(|m| zoom_of(m, &key, &p.shape, p.style));\n            if zoom.is_some() {\n                REDO.store(true, std::sync::atomic::Ordering::Relaxed);\n            }\n            // (while it resizes, the shape is kept for 45 ms before it is made again: only the size differs, and making it\n            // is costly; the exact shape follows a moment after it settles)\n            let recent = zoom.is_some()\n                || p.maps.as_ref().is_some_and(|m| {\n                    m.key != key && m.key[3..] == key[3..] && m.made.elapsed() < std::time::Duration::from_millis(45)\n                });\n            if recent {\n                REDO.store(true, std::sync::atomic::Ordering::Relaxed);\n            }\n', 'p601 src/glasscap.rs 3')
    hunk('src/glasscap.rs', "                p.maps = Some(build_maps(dc, key)?);\n            }\n            let Some(m) = p.maps.as_ref() else { continue };\n            // the maps' corner in the small picture, centred on the piece\n            let cx = (wl as f32 + p.shape[0] + p.shape[2] * 0.5 - gpu.origin.0 as f32) / DOWN;\n            let cy = (wt as f32 + p.shape[1] + p.shape[3] * 0.5 - gpu.origin.1 as f32) / DOWN;\n            let (x, y) = (cx - m.size.0 * 0.5, cy - m.size.1 * 0.5);\n            // the part of the screen it covers, kept inside the frame (what lies past the screen's edge stays clear)\n            let s0 = (x * DOWN, y * DOWN, (x + m.size.0) * DOWN, (y + m.size.1) * DOWN);\n            let s1 = (s0.0.max(0.0), s0.1.max(0.0), s0.2.min(fw), s0.3.min(fh));\n            if s1.2 <= s1.0 || s1.3 <= s1.1 {\n                continue;\n", "                p.maps = Some(build_maps(dc, key)?);\n            }\n            let Some(m) = p.maps.as_ref() else { continue };\n            let z = zoom.unwrap_or((1.0, 1.0));\n            m.zoom.set(z);\n            let (mw, mh) = (m.size.0 * z.0, m.size.1 * z.1);\n            // the maps' corner in the small picture, centred on the piece\n            let cx = (wl as f32 + p.shape[0] + p.shape[2] * 0.5 - gpu.origin.0 as f32) / DOWN;\n            let cy = (wt as f32 + p.shape[1] + p.shape[3] * 0.5 - gpu.origin.1 as f32) / DOWN;\n            let (x, y) = (cx - mw * 0.5, cy - mh * 0.5);\n            // the part of the screen it covers, kept inside the frame (what lies past the screen's edge stays clear)\n            let s0 = (x * DOWN, y * DOWN, (x + mw) * DOWN, (y + mh) * DOWN);\n            let s1 = (s0.0.max(0.0), s0.1.max(0.0), s0.2.min(fw), s0.3.min(fh));\n            if s1.2 <= s1.0 || s1.3 <= s1.1 {\n                continue;\n", 'p601 src/glasscap.rs 4')
    hunk('src/glasscap.rs', "            areas.push(s1);\n            let from = D2D_RECT_F { left: s1.0, top: s1.1, right: s1.2, bottom: s1.3 };\n            let to = D2D_RECT_F {\n                left: (s1.0 - s0.0) / DOWN,\n                top: (s1.1 - s0.1) / DOWN,\n                right: (s1.2 - s0.0) / DOWN,\n                bottom: (s1.3 - s0.1) / DOWN,\n            };\n            let frost = f32::from(u8::from(frost_on(p.style)));\n            // (a piece with a look of its own: its tint and saturation; else the settings')\n", "            areas.push(s1);\n            let from = D2D_RECT_F { left: s1.0, top: s1.1, right: s1.2, bottom: s1.3 };\n            let to = D2D_RECT_F {\n                left: (s1.0 - s0.0) / (DOWN * z.0),\n                top: (s1.1 - s0.1) / (DOWN * z.1),\n                right: (s1.2 - s0.0) / (DOWN * z.0),\n                bottom: (s1.3 - s0.1) / (DOWN * z.1),\n            };\n            let frost = f32::from(u8::from(frost_on(p.style)));\n            // (a piece with a look of its own: its tint and saturation; else the settings')\n", 'p601 src/glasscap.rs 5')
    hunk('src/glasscap.rs', '                s1,\n                from,\n                to,\n                at: [x, y, x + m.size.0, y + m.size.1],\n                crop: m.crop.as_raw() as usize,\n                nums: [m.blur * group_blur(p.hwnd), t_sat, m.scale, p.op, frost, t_hue, t_k, m.rainbow],\n                hwnd: p.hwnd,\n', '                s1,\n                from,\n                to,\n                at: [x, y, x + mw, y + mh],\n                z,\n                crop: m.crop.as_raw() as usize,\n                nums: [m.blur * group_blur(p.hwnd), t_sat, m.scale, p.op, frost, t_hue, t_k, m.rainbow],\n                hwnd: p.hwnd,\n', 'p601 src/glasscap.rs 6')
    hunk('src/glasscap.rs', '                }\n                if let Some((_, brush)) = edge.clone() {\n                    brush.SetTransform(&windows_numerics::Matrix3x2 {\n                        M11: 1.0 / DOWN,\n                        M12: 0.0,\n                        M21: 0.0,\n                        M22: 1.0 / DOWN,\n                        M31: -g.s0.0 / DOWN,\n                        M32: -g.s0.1 / DOWN,\n                    });\n                    dc.FillRectangle(&D2D_RECT_F { left: 0.0, top: 0.0, right: m.size.0, bottom: m.size.1 }, &brush);\n                }\n', '                }\n                if let Some((_, brush)) = edge.clone() {\n                    brush.SetTransform(&windows_numerics::Matrix3x2 {\n                        M11: 1.0 / (DOWN * g.z.0),\n                        M12: 0.0,\n                        M21: 0.0,\n                        M22: 1.0 / (DOWN * g.z.1),\n                        M31: -g.s0.0 / (DOWN * g.z.0),\n                        M32: -g.s0.1 / (DOWN * g.z.1),\n                    });\n                    dc.FillRectangle(&D2D_RECT_F { left: 0.0, top: 0.0, right: m.size.0, bottom: m.size.1 }, &brush);\n                }\n', 'p601 src/glasscap.rs 7')
    hunk('src/glasscap.rs', "                    None => &gpu.out,\n                };\n                let at = Vector2 { X: g.at[0], Y: g.at[1] };\n                dc.DrawImage(img, Some(&at), None, D2D1_INTERPOLATION_MODE_LINEAR, D2D1_COMPOSITE_MODE_SOURCE_OVER);\n            };\n            // p569: the widgets' glass first, then cleared out of the app's other glass (it lies under every window: the\n            // launcher over a window over a widget showed the widget's glass), then the other glass\n", "                    None => &gpu.out,\n                };\n                let at = Vector2 { X: g.at[0], Y: g.at[1] };\n                if g.z == (1.0, 1.0) {\n                    dc.DrawImage(img, Some(&at), None, D2D1_INTERPOLATION_MODE_LINEAR, D2D1_COMPOSITE_MODE_SOURCE_OVER);\n                } else {\n                    // p601: zooming: the glass as made, stretched to where the piece is now\n                    let m = |a: f32, d: f32, x: f32, y: f32| windows_numerics::Matrix3x2 {\n                        M11: a,\n                        M12: 0.0,\n                        M21: 0.0,\n                        M22: d,\n                        M31: x,\n                        M32: y,\n                    };\n                    dc.SetTransform(&m(g.z.0, g.z.1, g.at[0], g.at[1]));\n                    dc.DrawImage(img, None, None, D2D1_INTERPOLATION_MODE_LINEAR, D2D1_COMPOSITE_MODE_SOURCE_OVER);\n                    dc.SetTransform(&m(1.0, 1.0, 0.0, 0.0));\n                }\n            };\n            // p569: the widgets' glass first, then cleared out of the app's other glass (it lies under every window: the\n            // launcher over a window over a widget showed the widget's glass), then the other glass\n", 'p601 src/glasscap.rs 8')
    hunk('src/glasscap.rs', '            scale: 2.0 * rng,\n            rainbow: if clear { CLEAR_RAINBOW } else { 1.0 },\n            wall_at: Cell::new([f32::NAN; 4]),\n        })\n    }\n}\n', '            scale: 2.0 * rng,\n            rainbow: if clear { CLEAR_RAINBOW } else { 1.0 },\n            wall_at: Cell::new([f32::NAN; 4]),\n            zoom: Cell::new((1.0, 1.0)),\n            seen: Cell::new((key, Instant::now())),\n        })\n    }\n}\n', 'p601 src/glasscap.rs 9')
    hunk('src/glasscap.rs', '        let Some((wl, wt)) = win_pos(p.hwnd) else { continue };\n        let (cx, cy) = (wl as f32 + p.shape[0] + p.shape[2] * 0.5, wt as f32 + p.shape[1] + p.shape[3] * 0.5);\n        let (w, h) = match p.maps.as_ref() {\n            Some(m) => (m.size.0 * DOWN, m.size.1 * DOWN),\n            None => (p.shape[2] + 128.0, p.shape[3] + 128.0),\n        };\n        if w < 1.0 || h < 1.0 {\n', '        let Some((wl, wt)) = win_pos(p.hwnd) else { continue };\n        let (cx, cy) = (wl as f32 + p.shape[0] + p.shape[2] * 0.5, wt as f32 + p.shape[1] + p.shape[3] * 0.5);\n        let (w, h) = match p.maps.as_ref() {\n            Some(m) => (m.size.0 * DOWN * m.zoom.get().0, m.size.1 * DOWN * m.zoom.get().1),\n            None => (p.shape[2] + 128.0, p.shape[3] + 128.0),\n        };\n        if w < 1.0 || h < 1.0 {\n', 'p601 src/glasscap.rs 10')

group("601", p601_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p601 could not apply:", n)
    print("!! Nothing was changed (601 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p601 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.601"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p601_notes.md <<'NOTES'
# Dynamic Notch 3.0.601

- The Control Center and the clock's widgets open and close smoothly: while they zoom, their glass keeps the shape it
  already has and is stretched with them, instead of working out every tile's shape again every 45 ms (that kept the
  glass busy 70 - 110 ms at a time, so it fell behind and stuttered). The exact shape is made once, right after they stop
  moving, so they look exactly as before at rest. Same zoom animation, same glass.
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
{ echo "Update $V"; echo; cat /tmp/p601_notes.md; } > /tmp/p601_msg.txt
git commit -q -F /tmp/p601_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p601_rel && mkdir -p /tmp/p601_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p601_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p601_rel/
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
  gh release upload "v$V" /tmp/p601_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p601_notes.md && REL=1
else
  gh release create "v$V" /tmp/p601_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p601_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 601 built"
EOF
