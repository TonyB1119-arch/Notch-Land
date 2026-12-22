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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass"; do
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
rm -rf /tmp/p586_bak && mkdir -p /tmp/p586_bak
cp -r src /tmp/p586_bak/src
cp Cargo.toml /tmp/p586_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p586_bak/Cargo.lock
restore() {
  [ -d /tmp/p586_bak/src ] && rm -rf src && cp -r /tmp/p586_bak/src src
  cp /tmp/p586_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p586_bak/Cargo.lock ] && cp /tmp/p586_bak/Cargo.lock Cargo.lock
  echo "!! update 586 was undone, your files are as they were"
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
    # (already in: this part of 586 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS585 = "p585: the Siri window has no list of the files" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS585 = False
if not HAS585:
    print("!! Update 585 isn't in your files yet. Run the 585 block first, then this one.")
    sys.exit(1)

# ====================== update 586 ======================
def p586_all():
    hunk('src/launcher/mac27.rs', '    };\n    if binary {\n        let n = (b.len() - 84) / 50;\n        // very big models: keep an even sample of the triangles\n        let step = (n / 12_000).max(1);\n        for t in (0..n).step_by(step) {\n            let o = 84 + t * 50 + 12;\n            for k in 0..3 {', '    };\n    if binary {\n        let n = (b.len() - 84) / 50;\n        // very big models: keep an even sample of the triangles (p586: more of them, now that they are drawn by a\n        // renderer of its own)\n        let step = (n / 40_000).max(1);\n        for t in (0..n).step_by(step) {\n            let o = 84 + t * 50 + 12;\n            for k in 0..3 {', 'p586 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', '            }\n        }\n        v.truncate(v.len() / 3 * 3);\n    }\n    if v.len() < 3 {\n        return None;', '            }\n        }\n        v.truncate(v.len() / 3 * 3);\n        // (p586: a big text STL keeps an even sample too)\n        let n = v.len() / 3;\n        let step = (n / 40_000).max(1);\n        if step > 1 {\n            v = (0..n).step_by(step).flat_map(|t| [v[t * 3], v[t * 3 + 1], v[t * 3 + 2]]).collect();\n        }\n    }\n    if v.len() < 3 {\n        return None;', 'p586 src/launcher/mac27.rs 2')
    hunk('src/launcher/mac27.rs', "        (1.0, 0.50),\n    ];\n    // p561: Siri's card: black over its top, then a long, deep fade (measured on Apple's: still dark at 40%)\n    // p584: and it stays dark under the words all the way down (the thinking dots and the newest answer sit low on\n    // the card, and a clear bottom let the window behind show through them as a smeared blur)\n    // p585: the same dark all the way down: anything lighter let the window behind show through as blurred lines\n    let soft = black_soft(0.95, 0.50, 0.97, floor.max(0.95 * card.clamp(0.0, 1.0)));\n    let at = |u: f32, st: &[(f32, f32)]| -> f32 {\n        for w in st.windows(2) {\n            if u <= w[1].0 {", "        (1.0, 0.50),\n    ];\n    // p561: Siri's card: black over its top, then a long, deep fade (measured on Apple's: still dark at 40%)\n    let soft = black_soft(0.95, 0.34, 0.86, floor);\n    let at = |u: f32, st: &[(f32, f32)]| -> f32 {\n        for w in st.windows(2) {\n            if u <= w[1].0 {", 'p586 src/launcher/mac27.rs 3')
    hunk('src/launcher/mac27.rs', '    (1.0, Color::rgba(1.0, 1.0, 1.0, 0.62)),\n];\n\n/// The 3D model: lit triangles (or, for a very big model, its edges), seen from `yaw`/`pitch`.\nfn draw_model(p: &mut Painter, v: &[[f32; 3]], area: Rect, yaw: f32, pitch: f32, zoom: f32) {\n    let n = v.len() / 3;\n    let (sy, cy) = yaw.sin_cos();\n    let (sp, cp) = pitch.sin_cos();\n    let scale = area.w.min(area.h) * 0.40 * zoom;\n    let (ox, oy) = (area.cx(), area.cy());\n    let rot = |q: &[f32; 3]| -> [f32; 3] {\n        let x = q[0] * cy + q[2] * sy;\n        let z = -q[0] * sy + q[2] * cy;', "    (1.0, Color::rgba(1.0, 1.0, 1.0, 0.62)),\n];\n\nthread_local! {\n    /// p586: the 3D model's last picture and what it was drawn for (model, turn, zoom, size): it is drawn again only\n    /// when one of those changes, so a model that stands still costs nothing but showing the picture.\n    static MODEL_PIX: std::cell::RefCell<Option<([u64; 4], usize, usize, Vec<u32>)>> = const { std::cell::RefCell::new(None) };\n}\n\n/// p586: lets go of the 3D model's picture (Quick Look closed).\nfn model_pix_free() {\n    MODEL_PIX.with(|c| c.borrow_mut().take());\n}\n\n/// The 3D model, seen from `yaw`/`pitch`: p586: every triangle filled in colour (a soft blue that turns violet lower\n/// down), lit from above and the left with a little shine, drawn by a small renderer of its own into one picture\n/// (with a depth buffer, so it is right however the triangles lie). The picture is kept while nothing changes.\nfn draw_model(p: &mut Painter, v: &[[f32; 3]], area: Rect, yaw: f32, pitch: f32, zoom: f32) {\n    // (a little finer than the screen's pixels, so the edges come out smooth when it is shown at its size)\n    let k = (p.scale * 1.25).clamp(1.0, 3.0);\n    let w = ((area.w * k) as usize).clamp(8, 1400);\n    let h = ((area.h * k) as usize).clamp(8, 1000);\n    let key = [\n        v.as_ptr() as u64 ^ ((v.len() as u64) << 40),\n        (u64::from(yaw.to_bits()) << 32) | u64::from(pitch.to_bits()),\n        u64::from(zoom.to_bits()),\n        ((w as u64) << 32) | h as u64,\n    ];\n    MODEL_PIX.with(|c| {\n        let mut c = c.borrow_mut();\n        if c.as_ref().is_none_or(|e| e.0 != key) {\n            let px = raster_model(v, w, h, yaw, pitch, zoom);\n            *c = Some((key, w, h, px));\n        }\n        if let Some((_, w, h, px)) = c.as_ref() {\n            p.draw_pixels(area, *w, *h, px, 1.0);\n        }\n    });\n}\n\n/// p586: the model drawn into `w` x `h` pixels (premultiplied BGRA, clear where there is no model).\nfn raster_model(v: &[[f32; 3]], w: usize, h: usize, yaw: f32, pitch: f32, zoom: f32) -> Vec<u32> {\n    let mut px = vec![0u32; w * h];\n    let mut zb = vec![f32::NEG_INFINITY; w * h];\n    let n = v.len() / 3;\n    let (sy, cy) = yaw.sin_cos();\n    let (sp, cp) = pitch.sin_cos();\n    let scale = w.min(h) as f32 * 0.40 * zoom;\n    let (ox, oy) = (w as f32 * 0.5, h as f32 * 0.5);\n    let rot = |q: &[f32; 3]| -> [f32; 3] {\n        let x = q[0] * cy + q[2] * sy;\n        let z = -q[0] * sy + q[2] * cy;", 'p586 src/launcher/mac27.rs 4')
    hunk('src/launcher/mac27.rs', '        let z = q[1] * sp + z * cp;\n        [x, y, z]\n    };\n    let fill = n <= 900;\n    let step = if fill { 1 } else { (n / 2400).max(1) };\n    // (depth, triangle) back to front\n    let mut order: Vec<(f32, usize)> = Vec::with_capacity(n / step + 1);\n    let mut pts: Vec<[[f32; 3]; 3]> = Vec::with_capacity(n / step + 1);\n    for t in (0..n).step_by(step) {\n        let a = rot(&v[t * 3]);\n        let b = rot(&v[t * 3 + 1]);\n        let c = rot(&v[t * 3 + 2]);\n        order.push(((a[2] + b[2] + c[2]) / 3.0, pts.len()));\n        pts.push([a, b, c]);\n    }\n    order.sort_by(|x, y| x.0.total_cmp(&y.0));\n    let scr = |q: &[f32; 3]| (ox + q[0] * scale, oy - q[1] * scale);\n    for (_, i) in order {\n        let [a, b, c] = pts[i];\n        let u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];\n        let w = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];\n        let mut nrm = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];\n        let len = (nrm[0] * nrm[0] + nrm[1] * nrm[1] + nrm[2] * nrm[2]).sqrt().max(1e-9);\n        for x in nrm.iter_mut() {\n            *x /= len;\n        }\n        // light from above, left and the viewer\n        let lit = (nrm[0] * -0.35 + nrm[1] * 0.5 + nrm[2] * 0.8).abs();\n        let (pa, pb, pc) = (scr(&a), scr(&b), scr(&c));\n        if fill {\n            let l = 0.18 + 0.82 * lit;\n            if let Some(g) = p.path(|bd| {\n                bd.move_to(pa.0, pa.1);\n                bd.line_to(pb.0, pb.1);\n                bd.line_to(pc.0, pc.1);\n                bd.close();\n            }) {\n                p.fill_geometry(&g, Color::rgba(0.62 * l, 0.72 * l, 0.95 * l, 1.0));\n            }\n        } else {\n            let col = Color::white(0.10 + 0.30 * lit);\n            p.line(pa.0, pa.1, pb.0, pb.1, 0.6, col);\n            p.line(pb.0, pb.1, pc.0, pc.1, 0.6, col);\n            p.line(pc.0, pc.1, pa.0, pa.1, 0.6, col);\n        }\n    }\n}\n\n/// The mic: dim when idle, a pulsing white glow while it listens. Returns where it can be clicked.', "        let z = q[1] * sp + z * cp;\n        [x, y, z]\n    };\n    // the light (from above, the left and a little in front) and the half-way vector for the shine\n    let norm = |a: [f32; 3]| {\n        let l = (a[0] * a[0] + a[1] * a[1] + a[2] * a[2]).sqrt().max(1e-9);\n        [a[0] / l, a[1] / l, a[2] / l]\n    };\n    let light = norm([-0.45, 0.70, 0.55]);\n    let half = norm([light[0], light[1], light[2] + 1.0]);\n    for t in 0..n {\n        let a = rot(&v[t * 3]);\n        let b = rot(&v[t * 3 + 1]);\n        let c = rot(&v[t * 3 + 2]);\n        let u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];\n        let q = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];\n        let mut nr = norm([u[1] * q[2] - u[2] * q[1], u[2] * q[0] - u[0] * q[2], u[0] * q[1] - u[1] * q[0]]);\n        // (both sides are lit: STL files do not always wind their triangles the same way)\n        if nr[2] < 0.0 {\n            nr = [-nr[0], -nr[1], -nr[2]];\n        }\n        let dif = (nr[0] * light[0] + nr[1] * light[1] + nr[2] * light[2]).max(0.0);\n        let spec = (nr[0] * half[0] + nr[1] * half[1] + nr[2] * half[2]).max(0.0).powi(28);\n        // its colour: a soft blue at the top turning violet lower down (by the triangle's height on the screen)\n        let hy = (((a[1] + b[1] + c[1]) / 3.0) * 0.5 + 0.5).clamp(0.0, 1.0);\n        let base = [0.62 + 0.10 * (1.0 - hy), 0.50 + 0.22 * hy, 0.98];\n        let lit = 0.24 + 0.70 * dif;\n        let ch = |i: usize| ((base[i] * lit + 0.45 * spec).min(1.0) * 255.0) as u32;\n        let col = 0xFF00_0000 | (ch(0) << 16) | (ch(1) << 8) | ch(2);\n        let (x0, y0) = (ox + a[0] * scale, oy - a[1] * scale);\n        let (x1, y1) = (ox + b[0] * scale, oy - b[1] * scale);\n        let (x2, y2) = (ox + c[0] * scale, oy - c[1] * scale);\n        let area2 = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0);\n        if area2.abs() < 1e-6 {\n            continue;\n        }\n        let minx = x0.min(x1).min(x2).floor().max(0.0) as i32;\n        let maxx = x0.max(x1).max(x2).ceil().min(w as f32 - 1.0) as i32;\n        let miny = y0.min(y1).min(y2).floor().max(0.0) as i32;\n        let maxy = y0.max(y1).max(y2).ceil().min(h as f32 - 1.0) as i32;\n        if minx > maxx || miny > maxy {\n            continue;\n        }\n        let inv = 1.0 / area2;\n        for py in miny..=maxy {\n            let fy = py as f32 + 0.5;\n            let row = py as usize * w;\n            for pxx in minx..=maxx {\n                let fx = pxx as f32 + 0.5;\n                let w0 = ((x1 - fx) * (y2 - fy) - (x2 - fx) * (y1 - fy)) * inv;\n                let w1 = ((x2 - fx) * (y0 - fy) - (x0 - fx) * (y2 - fy)) * inv;\n                let w2 = 1.0 - w0 - w1;\n                if w0 < 0.0 || w1 < 0.0 || w2 < 0.0 {\n                    continue;\n                }\n                let z = w0 * a[2] + w1 * b[2] + w2 * c[2];\n                let i = row + pxx as usize;\n                if z > zb[i] {\n                    zb[i] = z;\n                    px[i] = col;\n                }\n            }\n        }\n    }\n    px\n}\n\n/// The mic: dim when idle, a pulsing white glow while it listens. Returns where it can be clicked.", 'p586 src/launcher/mac27.rs 5')
    hunk('src/launcher/mac27.rs', '    fn sp_look_free(&mut self) {\n        self.sp.look_gone = None;\n        self.sp.look_at = None;\n        if let Some(l) = self.sp.look.take() {\n            match l.body {\n                LookBody::Pdf(pdf) => {', '    fn sp_look_free(&mut self) {\n        self.sp.look_gone = None;\n        self.sp.look_at = None;\n        model_pix_free();\n        if let Some(l) = self.sp.look.take() {\n            match l.body {\n                LookBody::Pdf(pdf) => {', 'p586 src/launcher/mac27.rs 6')
    hunk('src/launcher/mac27.rs', '            // the sliders set how dark and frosted the glass over it is\n            // the blur sits exactly under what is drawn: the same scale as the drawing, about the same points\n            let os = launch_scale(e);\n            let mut glass = vec![(map(scale_about(shape, os, ox, oy)), shape_r * os * sc, e)];\n            if lh > 8.0 {\n                let pr_s = scale_about(scale_about(pr, pgrow, pr.cx(), pr.y + 6.0).translate(0.0, pdy), os, ox, oy);\n                glass.push((map(pr_s), pan_r * pgrow * os * sc, e * pv));', "            // the sliders set how dark and frosted the glass over it is\n            // the blur sits exactly under what is drawn: the same scale as the drawing, about the same points\n            let os = launch_scale(e);\n            // p586: the thinking capsule has no live glass under it (a solid dark capsule, as Apple's): the live blur\n            // left a blurred box round it, wider than the capsule, smearing what was behind\n            let no_glass = self.sp.a_work.clamp(0.0, 1.0) * if self.sp.phase == Phase::Siri { 0.0 } else { 1.0 };\n            let mut glass = vec![(map(scale_about(shape, os, ox, oy)), shape_r * os * sc, e * (1.0 - no_glass))];\n            if lh > 8.0 {\n                let pr_s = scale_about(scale_about(pr, pgrow, pr.cx(), pr.y + 6.0).translate(0.0, pdy), os, ox, oy);\n                glass.push((map(pr_s), pan_r * pgrow * os * sc, e * pv));", 'p586 src/launcher/mac27.rs 7')
    hunk('src/launcher/mac27.rs', '                        shape.x,\n                        shape.right(),\n                        &[\n                            // p584: dark enough that nothing behind it shows through as a blur\n                            (0.0, Color::black(0.92)),\n                            (0.35, Color::black(0.88)),\n                            (0.7, Color::black(0.85)),\n                            (1.0, Color::black(0.82)),\n                        ],\n                    );\n                }', '                        shape.x,\n                        shape.right(),\n                        &[\n                            // p586: a solid dark capsule (nothing behind it shows through)\n                            (0.0, Color::rgba(0.04, 0.04, 0.045, 0.97)),\n                            (0.5, Color::rgba(0.06, 0.06, 0.065, 0.96)),\n                            (1.0, Color::rgba(0.08, 0.08, 0.085, 0.96)),\n                        ],\n                    );\n                }', 'p586 src/launcher/mac27.rs 8')
group("p586 Siri card as before, solid thinking capsule, coloured light 3D model previews", p586_all)

bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p586 could not apply:", n)
    print("!! Nothing was changed (586 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p586 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.586"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p586_notes.md <<'NOTES'
# Dynamic Notch 3.0.586

- Siri's card is back to exactly how it was (the fade to clear glass at the bottom).
- The thinking capsule (the little pill with the dots and "Working" after you ask from the launcher) is a solid dark
  capsule now: the blurred box that showed round it, wider than the capsule, is gone.
- 3D models (STL) in Quick Look are in colour: a soft blue to violet, lit with a little shine, and much lighter to show.
  The model is drawn into one picture that is kept while it stands still, and drawn again only when you turn or zoom it.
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
{ echo "Update $V"; echo; cat /tmp/p586_notes.md; } > /tmp/p586_msg.txt
git commit -q -F /tmp/p586_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p586_rel && mkdir -p /tmp/p586_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p586_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p586_rel/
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
  gh release upload "v$V" /tmp/p586_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p586_notes.md && REL=1
else
  gh release create "v$V" /tmp/p586_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p586_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 586 built"
EOF
