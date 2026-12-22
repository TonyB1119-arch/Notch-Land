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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep"; do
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
rm -rf /tmp/p583_bak && mkdir -p /tmp/p583_bak
cp -r src /tmp/p583_bak/src
cp Cargo.toml /tmp/p583_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p583_bak/Cargo.lock
restore() {
  [ -d /tmp/p583_bak/src ] && rm -rf src && cp -r /tmp/p583_bak/src src
  cp /tmp/p583_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p583_bak/Cargo.lock ] && cp /tmp/p583_bak/Cargo.lock Cargo.lock
  echo "!! update 583 was undone, your files are as they were"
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
    # (already in: this part of 583 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS582 = "p582: Apple's icon rims" in rd("src/gfx/mod.rs")
except KeyError:
    HAS582 = False
if not HAS582:
    print("!! Update 582 isn't in your files yet. Run the 582 block first, then this one.")
    sys.exit(1)

# ====================== update 583 ======================
def p583_rims():
    hunk('src/gfx/mod.rs', "    FULL_RIMS.with(|c| c.get())\n}\n\n/// p568: the glow's rings as they were before 564 (the Control Center's).\nconst GLOW_RINGS_FULL: [(f32, f32); 4] = [(1.2, 0.055), (2.4, 0.034), (3.6, 0.018), (4.8, 0.007)];\n", "    FULL_RIMS.with(|c| c.get())\n}\n\nthread_local! {\n    /// p583: rims drawn as 582 drew them (as Apple's icons are lit): on only while the Siri window's chat cards draw.\n    static ICON_RIMS: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };\n}\n\n/// p583: the Siri window's chat cards keep 582's rims: on while they draw, off again once they are drawn.\npub fn set_icon_rims(on: bool) {\n    ICON_RIMS.with(|c| c.set(on));\n}\n\n/// p568: the glow's rings as they were before 564 (the Control Center's).\nconst GLOW_RINGS_FULL: [(f32, f32); 4] = [(1.2, 0.055), (2.4, 0.034), (3.6, 0.018), (4.8, 0.007)];\n", 'p583 src/gfx/mod.rs 1')
    hunk('src/gfx/mod.rs', "        let sm =\n            if self.smooth && rad > 0.01 { ((budget / rad - 1.0).clamp(0.0, 1.0) * 8.0).round() / 8.0 } else { 0.0 };\n        let reach_px = ((1.0 + sm) * rad_px).min((budget * sc).ceil());\n        // p581: round buttons keep their rims exactly as they were (a circle has no straight edge): on any other shape,\n        // capsules and buttons included, the light lies along the straight edges and fades before the corners\n        let round = (r.w - r.h).abs() * sc < 1.0 && reach_px >= budget * sc - 1.0;\n        // (p564: a narrower glow inside the rim; p568: the Control Center's as it was before)\n        let full = full_rims();\n        let band_px = if full {", "        let sm =\n            if self.smooth && rad > 0.01 { ((budget / rad - 1.0).clamp(0.0, 1.0) * 8.0).round() / 8.0 } else { 0.0 };\n        let reach_px = ((1.0 + sm) * rad_px).min((budget * sc).ceil());\n        // p583: a circle keeps its rim as it was; on every other shape the light fades out sooner round the corners\n        let round = (r.w - r.h).abs() * sc < 1.0 && reach_px >= budget * sc - 1.0;\n        let icon = ICON_RIMS.with(|c| c.get());\n        // (p564: a narrower glow inside the rim; p568: the Control Center's as it was before)\n        let full = full_rims();\n        let band_px = if full {", 'p583 src/gfx/mod.rs 2')
    hunk('src/gfx/mod.rs', '            step.rem_euclid(32) as u32\n                + 32 * (sc * 8.0).round() as u32\n                + if full { 1 << 20 } else { 0 }\n                + if round { 1 << 21 } else { 0 },\n        );\n        let frame = self.res.frame;\n        let mut cache = self.res.bevels.borrow_mut();\n        if !cache.contains_key(&key) {\n            let (n, c, o, px) = bevel_pixels(\n                key.0 as f32 / 4.0,\n                key.1 as f32 / 4.0,\n                key.2 as f32 / 8.0,', '            step.rem_euclid(32) as u32\n                + 32 * (sc * 8.0).round() as u32\n                + if full { 1 << 20 } else { 0 }\n                + if round { 1 << 21 } else { 0 }\n                + if icon { 1 << 22 } else { 0 },\n        );\n        let frame = self.res.frame;\n        let mut cache = self.res.bevels.borrow_mut();\n        if !cache.contains_key(&key) {\n            let pick = if icon { bevel_pixels_icon } else { bevel_pixels };\n            let (n, c, o, px) = pick(\n                key.0 as f32 / 4.0,\n                key.1 as f32 / 4.0,\n                key.2 as f32 / 8.0,', 'p583 src/gfx/mod.rs 3')
    hunk('src/gfx/mod.rs', '        // (p573: the light on the rims ends sooner: the lit ends are about half as long again)\n        const AT: [f32; 9] = [0.0, 0.08, 0.2, 0.36, 0.5, 0.64, 0.8, 0.92, 1.0];\n        let src = &stops[..stops.len().min(8)];\n        let warp = |t: f32| {\n            if t < 0.5 {\n                0.5 * (2.0 * t).powf(0.5)\n            } else {\n                1.0 - 0.5 * (2.0 * (1.0 - t)).powf(0.5)\n            }\n        };\n        let color_at = |t: f32| -> Color {', '        // (p573: the light on the rims ends sooner: the lit ends are about half as long again)\n        const AT: [f32; 9] = [0.0, 0.08, 0.2, 0.36, 0.5, 0.64, 0.8, 0.92, 1.0];\n        let src = &stops[..stops.len().min(8)];\n        // p583: the lit ends shorter again, so the light fades out sooner round the corners (a circle as it was)\n        let circle = (r.w - r.h).abs() < 1.0 && rad >= r.w.min(r.h) * 0.5 - 1.0;\n        let ex = if circle { 0.5 } else { 0.33 };\n        let warp = |t: f32| {\n            if t < 0.5 {\n                0.5 * (2.0 * t).powf(ex)\n            } else {\n                1.0 - 0.5 * (2.0 * (1.0 - t)).powf(ex)\n            }\n        };\n        let color_at = |t: f32| -> Color {', 'p583 src/gfx/mod.rs 4')
    hunk('src/gfx/mod.rs', "            let Ok(real) = (unsafe { dc1.CreateFilledGeometryRealization(&g, tol) }) else { return };\n            e.insert((real, frame));\n        }\n        // p582: the light as on Apple's icons: the outline faint all the way round, and over it the light along the\n        // edges facing it (the far side fainter), running on round the corners, fading as it goes, gone a little way\n        // along the sides (a circle keeps its light as it was)\n        let (lw, lh, lrd) = (uq(key.1), uq(key.2), uq(key.3));\n        let budget = lw.min(lh) * 0.5;\n        let reach = if key.0 == 19 && lrd > 0.01 {\n            ((1.0 + (budget / lrd - 1.0).clamp(0.0, 1.0)) * lrd).min(budget)\n        } else {\n            lrd\n        };\n        let round = (lw - lh).abs() < 1.0 && reach >= budget - 1.0;\n        let entry = cache.get_mut(&key).unwrap();\n        entry.1 = frame;\n        let at = Matrix3x2::translation(r.x, r.y) * self.local * self.base;", '            let Ok(real) = (unsafe { dc1.CreateFilledGeometryRealization(&g, tol) }) else { return };\n            e.insert((real, frame));\n        }\n        let entry = cache.get_mut(&key).unwrap();\n        entry.1 = frame;\n        let at = Matrix3x2::translation(r.x, r.y) * self.local * self.base;', 'p583 src/gfx/mod.rs 5')
    hunk('src/gfx/mod.rs', "            };\n            let Ok(brush) = self.dc.CreateLinearGradientBrush(&props, None, &coll) else { return };\n            self.dc.SetTransform(&at);\n            if round {\n                dc1.DrawGeometryRealization(&entry.0, &brush);\n            } else {\n                brush.SetOpacity(0.15);\n                dc1.DrawGeometryRealization(&entry.0, &brush);\n                // the light: brightest at the lit edge, down to nothing a little past the corners, the far side's\n                // about two thirds as bright; measured along the light's way across the shape\n                let top = src.iter().map(|(_, c)| *c).fold(Color::white(0.0), |m, c| if c.a > m.a { c } else { m });\n                let (a0, a1) = match from {\n                    Some((lx, ly)) if ((lx - r.cx()).powi(2) + (ly - r.cy()).powi(2)) > 1.0 => (start, end),\n                    _ => (v2(r.w * 0.5, 0.0), v2(r.w * 0.5, r.h)),\n                };\n                let span = ((a1.X - a0.X).powi(2) + (a1.Y - a0.Y).powi(2)).sqrt().max(1.0);\n                // (by distance from the lit edge, in parts of the corner's reach)\n                const P: [(f32, f32); 8] = [\n                    (0.0, 1.0),\n                    (0.12, 0.8),\n                    (0.25, 0.55),\n                    (0.4, 0.38),\n                    (0.6, 0.22),\n                    (0.8, 0.12),\n                    (1.0, 0.06),\n                    (1.45, 0.0),\n                ];\n                let prof = |d: f32| {\n                    let u = d / reach.max(1.0);\n                    for w in P.windows(2) {\n                        if u <= w[1].0 {\n                            let t = (u - w[0].0) / (w[1].0 - w[0].0);\n                            return w[0].1 + (w[1].1 - w[0].1) * t;\n                        }\n                    }\n                    0.0\n                };\n                let mut at_pts: Vec<f32> = Vec::with_capacity(18);\n                for (k, _) in P {\n                    let d = (k * reach).min(span);\n                    at_pts.push(d / span);\n                    at_pts.push(1.0 - d / span);\n                }\n                at_pts.push(0.5);\n                at_pts.sort_by(|a, b| a.partial_cmp(b).unwrap_or(std::cmp::Ordering::Equal));\n                at_pts.dedup_by(|a, b| (*a - *b).abs() < 1e-4);\n                let stops2: Vec<D2D1_GRADIENT_STOP> = at_pts\n                    .iter()\n                    .map(|&t| {\n                        let k = (prof(t * span) + 0.68 * prof((1.0 - t) * span)).min(1.0);\n                        D2D1_GRADIENT_STOP { position: t, color: d2c(top.alpha(top.a * k * self.alpha)) }\n                    })\n                    .collect();\n                if let Ok(coll2) = ID2D1RenderTarget::CreateGradientStopCollection(\n                    &self.dc,\n                    &stops2,\n                    D2D1_GAMMA_2_2,\n                    D2D1_EXTEND_MODE_CLAMP,\n                ) {\n                    let props2 = D2D1_LINEAR_GRADIENT_BRUSH_PROPERTIES { startPoint: a0, endPoint: a1 };\n                    if let Ok(b2) = self.dc.CreateLinearGradientBrush(&props2, None, &coll2) {\n                        dc1.DrawGeometryRealization(&entry.0, &b2);\n                    }\n                }\n            }\n            self.dc.SetTransform(&restore);\n        }\n    }", '            };\n            let Ok(brush) = self.dc.CreateLinearGradientBrush(&props, None, &coll) else { return };\n            self.dc.SetTransform(&at);\n            dc1.DrawGeometryRealization(&entry.0, &brush);\n            self.dc.SetTransform(&restore);\n        }\n    }', 'p583 src/gfx/mod.rs 6')
    hunk('src/gfx/mod.rs', '/// continuous corners, as `smooth_rounded_rect` makes them; 0 a plain round corner), all in device px; `px1` one\n/// logical px in device px.\npub(crate) fn bevel_pixels(\n    rad: f32,\n    p: f32,\n    sm: f32,', "/// continuous corners, as `smooth_rounded_rect` makes them; 0 a plain round corner), all in device px; `px1` one\n/// logical px in device px.\npub(crate) fn bevel_pixels(\n    rad: f32,\n    p: f32,\n    sm: f32,\n    band: f32,\n    px1: f32,\n    lx: f32,\n    ly: f32,\n    round: bool,\n) -> (usize, usize, usize, Vec<u32>) {\n    // (p568: the Control Center's rim as it was before 564)\n    let full = full_rims();\n    // -- the corner's outline, as smooth_rounded_rect draws it, in the corner's own frame: the corner at (0, 0), the\n    // top edge along +x and the left edge along +y; the glass is at +x, +y\n    let s = sm.clamp(0.0, 1.0);\n    let arc = 90.0 * (1.0 - s);\n    let arc_len = (arc * 0.5f32).to_radians().sin() * rad * std::f32::consts::SQRT_2;\n    let alpha = (90.0 - arc) * 0.5;\n    let p34 = rad * (alpha * 0.5f32).to_radians().tan();\n    let beta = 45.0 * s;\n    let c = p34 * beta.to_radians().cos();\n    let d = c * beta.to_radians().tan();\n    let b = ((p - arc_len - c - d) / 3.0).max(0.0);\n    let a = 2.0 * b;\n    let mut pts: Vec<(f32, f32)> = Vec::with_capacity(80);\n    let far = p + band + 4.0 * px1 + 8.0;\n    pts.push((far, 0.0));\n    let cubic = |pts: &mut Vec<(f32, f32)>, p0: (f32, f32), p1: (f32, f32), p2: (f32, f32), p3: (f32, f32)| {\n        // (p579: finely, so the outline's direction turns smoothly)\n        for i in 1..=48 {\n            let t = i as f32 / 48.0;\n            let u = 1.0 - t;\n            let (w0, w1, w2, w3) = (u * u * u, 3.0 * u * u * t, 3.0 * u * t * t, t * t * t);\n            pts.push((w0 * p0.0 + w1 * p1.0 + w2 * p2.0 + w3 * p3.0, w0 * p0.1 + w1 * p1.1 + w2 * p2.1 + w3 * p3.1));\n        }\n    };\n    let e1 = (p - a - b - c, d);\n    let e2 = (d, p - a - b - c);\n    pts.push((p, 0.0));\n    cubic(&mut pts, (p, 0.0), (p - a, 0.0), (p - a - b, 0.0), e1);\n    if s < 0.999 {\n        // the round part, about the centre (rad, rad)\n        // (the short way round, from the top edge's side to the left edge's)\n        let a0 = (e1.1 - rad).atan2(e1.0 - rad);\n        let a1 = (e2.1 - rad).atan2(e2.0 - rad);\n        let mut da = a1 - a0;\n        while da > std::f32::consts::PI {\n            da -= std::f32::consts::TAU;\n        }\n        while da < -std::f32::consts::PI {\n            da += std::f32::consts::TAU;\n        }\n        let a1 = a0 + da;\n        for i in 1..=48 {\n            let t = a0 + (a1 - a0) * i as f32 / 48.0;\n            pts.push((rad + rad * t.cos(), rad + rad * t.sin()));\n        }\n    }\n    cubic(&mut pts, e2, (0.0, p - a - b), (0.0, p - a), (0.0, p));\n    pts.push((0.0, far));\n    // -- the picture: the corner, plus one straight row and column, plus the other three corners mirrored\n    // (the picture reaches `o` px outside the shape too, so the edge's line is smooth there)\n    let o = (1.6 * px1).ceil() as usize;\n    let of = o as f32;\n    let cpx = (p.max(band + 3.0 * px1).ceil() as usize) + 2 + o;\n    let n = 2 * cpx + 1;\n    let ln = (lx * lx + ly * ly).sqrt().max(1e-4);\n    let (lx, ly) = (lx / ln, ly / ln);\n    let line_w = 0.90 * px1;\n    let dark_at = band + 1.5 * px1;\n    let dark_w = 2.4 * px1;\n    // the distance to the outline and its outward direction are worked out for one corner only (the others are\n    // its mirror images): (signed distance, x, y of the direction)\n    // p579: the outline's outward direction at each of its points (the mean of the two pieces either side), so the\n    // light along a curve is worked out from a direction that turns smoothly, not piece by piece (it changed in steps\n    // round the corners, and the line looked uneven there)\n    let seg_n = |i: usize| {\n        let (dx, dy) = (pts[i + 1].0 - pts[i].0, pts[i + 1].1 - pts[i].1);\n        let l = (dx * dx + dy * dy).sqrt().max(1e-6);\n        // (the glass is on the side (dy, -dx): outward is the other way)\n        (-dy / l, dx / l)\n    };\n    let vn: Vec<(f32, f32)> = (0..pts.len())\n        .map(|i| {\n            let a = if i > 0 { seg_n(i - 1) } else { seg_n(0) };\n            let b = if i + 1 < pts.len() { seg_n(i) } else { seg_n(pts.len() - 2) };\n            let (x, y) = (a.0 + b.0, a.1 + b.1);\n            let l = (x * x + y * y).sqrt().max(1e-6);\n            (x / l, y / l)\n        })\n        .collect();\n    let qn = cpx + 1;\n    let mut quad = vec![(f32::MIN, 0.0f32, 0.0f32); qn * qn];\n    let reach_out = dark_at + 3.0 * dark_w;\n    for qy in 0..qn {\n        let cy = qy as f32 + 0.5 - of;\n        for qx in 0..qn {\n            let cx = qx as f32 + 0.5 - of;\n            // (deep inside along a straight edge: nothing to draw)\n            if cx >= p && cy >= p && cx.min(cy) > reach_out {\n                continue;\n            }\n            let (mut best, mut inside) = (f32::MAX, true);\n            let mut sn = (-0.7071f32, -0.7071f32);\n            for (k, w) in pts.windows(2).enumerate() {\n                let (x0, y0) = w[0];\n                let (dx, dy) = (w[1].0 - x0, w[1].1 - y0);\n                let l2 = (dx * dx + dy * dy).max(1e-9);\n                let t = (((cx - x0) * dx + (cy - y0) * dy) / l2).clamp(0.0, 1.0);\n                let (qx2, qy2) = (x0 + dx * t, y0 + dy * t);\n                let dd = (cx - qx2) * (cx - qx2) + (cy - qy2) * (cy - qy2);\n                if dd < best {\n                    best = dd;\n                    // the glass is on the side (dy, -dx) of the outline's direction\n                    inside = (cx - qx2) * dy - (cy - qy2) * dx >= 0.0;\n                    let (n0, n1) = (vn[k], vn[k + 1]);\n                    let (x, y) = (n0.0 + (n1.0 - n0.0) * t, n0.1 + (n1.1 - n0.1) * t);\n                    let l = (x * x + y * y).sqrt().max(1e-6);\n                    sn = (x / l, y / l);\n                }\n            }\n            let dist = best.sqrt();\n            let sd = if inside { dist } else { -dist };\n            // the edge's outward direction there\n            quad[qy * qn + qx] = (sd, sn.0, sn.1);\n        }\n    }\n    let mut out = vec![0u32; n * n];\n    for yy in 0..n {\n        let (qy, fy) = if yy < cpx {\n            (yy, 1.0)\n        } else if yy > cpx {\n            (n - 1 - yy, -1.0)\n        } else {\n            (cpx, 1.0)\n        };\n        for xx in 0..n {\n            let (qx, fx) = if xx < cpx {\n                (xx, 1.0)\n            } else if xx > cpx {\n                (n - 1 - xx, -1.0)\n            } else {\n                (cpx, 1.0)\n            };\n            let (sd, nx, ny) = quad[qy * qn + qx];\n            if sd < -of || sd > reach_out {\n                continue;\n            }\n            let cov = (sd + 0.5).clamp(0.0, 1.0);\n            // (turned back for a mirrored corner)\n            let (nx, ny) = (nx * fx, ny * fy);\n            let f = nx * lx + ny * ly;\n            // p561: one unbroken hairline: a soft line about half a px wide, each pixel taking the share of it that\n            // it covers across the edge (so on a curve it never breaks up into dots), lit all the way round and\n            // brightest where the edge faces the light (the top left) and on the far side (the bottom right), as on\n            // Apple's glass; no dark line\n            // (p564: finer, and closer to the very edge; p568: the Control Center's as it was before)\n            let (w, c0) = if full { (line_w * 0.47, 0.55 * px1) } else { (line_w * 0.34, 0.40 * px1) };\n            // p579: how much of the line falls in this pixel, measured over the whole square pixel (8 x 8 points):\n            // a straight edge comes out exactly as before (as thin, as bright), while on a curve the pixels on its\n            // diagonal no longer miss the line (taken straight across, it broke into beads round the corners)\n            let line = if (sd - c0).abs() > 1.2 + 3.0 * w {\n                0.0\n            } else {\n                let mut acc = 0.0f32;\n                for sy in 0..8 {\n                    let oy = (sy as f32 + 0.5) / 8.0 - 0.5;\n                    for sx in 0..8 {\n                        let ox = (sx as f32 + 0.5) / 8.0 - 0.5;\n                        let t = (sd - (ox * nx + oy * ny) - c0) / w;\n                        acc += (-t * t).exp();\n                    }\n                }\n                // (each point stands for an eighth of the pixel each way, across a line `w` wide)\n                (acc / 64.0).min(1.0)\n            };\n            // p571: the light fades out sooner along the sides (Apple's): it hugs the corners that face the light\n            // p573: the light on the rims ends sooner, as on Apple's glass: it stays on the corners (as bright as\n            // before) and the long sides keep only a faint line\n            // p583: the light fades out sooner as it goes round a corner (half as bright about 11 degrees round it,\n            // where it was 17); a circle keeps its light as it was\n            let pw = if round { 16 } else { 40 };\n            let fs = f.max(0.0).powi(pw);\n            let bs = (-f).max(0.0).powi(pw);\n            let din = sd.max(0.0);\n            let glow = if sd > 0.0 && din < band { (1.0 - din / band).powi(2) * cov } else { 0.0 };\n            // (p574: a little more soft glow just inside the lit top and bottom on the smaller glass, as Apple's widgets)\n            let gk = if full { 0.015 + 0.05 * fs + 0.07 * bs } else { 0.012 + 0.05 * fs + 0.065 * bs };\n            let lit = line * (if full { 0.18 } else { 0.15 } + 0.75 * fs + 0.55 * bs) + glow * gk;\n            // colour: a touch cool where it faces the light, a touch warm on the far side\n            let wsum = fs + bs + 1e-4;\n            let tw = (fs + bs).min(1.0);\n            let tint = [(0.95 * fs + 1.0 * bs) / wsum, (0.98 * fs + 0.97 * bs) / wsum, (1.0 * fs + 0.93 * bs) / wsum];\n            let col = [1.0 - tw + tw * tint[0], 1.0 - tw + tw * tint[1], 1.0 - tw + tw * tint[2]];\n            // the light is mostly added to what is behind (so it takes on its colour), only partly laid over it\n            let aw = lit.clamp(0.0, 1.0);\n            let at = (aw * 0.38).clamp(0.0, 1.0);\n            let to8 = |v: f32| (v.clamp(0.0, 1.0) * 255.0 + 0.5) as u32;\n            out[yy * n + xx] = (to8(at) << 24) | (to8(col[0] * aw) << 16) | (to8(col[1] * aw) << 8) | to8(col[2] * aw);\n        }\n    }\n    (n, cpx, o, out)\n}\n\n/// p583: the Siri window's chat cards keep 582's rim (lit as Apple's icons: the light along the top and bottom edges,\n/// running on round the corners and fading down the sides, with a soft glow inside), worked out as below.\n///\n/// One glass rim, worked out pixel by pixel (Apple's Liquid Glass edge): a rounded rectangle's corner and a little of its\n/// straight edges, `n` x `n` premultiplied BGRA, made to be stretched over any size (nine pieces: the corners as they\n/// are, the middle row and column stretched). The edge is lit as Apple's is (measured from its Control Center): a line\n/// of light about one px wide right at the edge, bright where it faces the light (`lx`, `ly`: toward it) and where it\n/// faces away, a soft glow inside it, and a faint dark line where the light does not reach. The light is mostly added to what is\n/// behind rather than laid over it, so it takes on its colour. It reaches `o` px outside the shape (returned).\n/// `rad` the corner's radius, `p` how far along each edge the corner's curve reaches and `sm` its smoothing (Apple's\n/// continuous corners, as `smooth_rounded_rect` makes them; 0 a plain round corner), all in device px; `px1` one\n/// logical px in device px.\npub(crate) fn bevel_pixels_icon(\n    rad: f32,\n    p: f32,\n    sm: f32,", 'p583 src/gfx/mod.rs 7')
    hunk('src/launcher/siri.rs', '        let c = &side[*i];\n        // p567: a little lighter while the pointer is on it\n        p.fill_rounded(r, 22.0, Color::white(0.075 + 0.04 * shov(p, r)));\n        super::rim(p, r, 22.0, 0.4);\n        if c.id == open_id {\n            p.stroke_rounded(r.inset(1.0), 21.0, 2.0, Color::rgba(0.26, 0.53, 1.0, 1.0));\n        }', "        let c = &side[*i];\n        // p567: a little lighter while the pointer is on it\n        p.fill_rounded(r, 22.0, Color::white(0.075 + 0.04 * shov(p, r)));\n        // (p583: the chat cards keep 582's rim, lit as Apple's icons)\n        crate::gfx::set_icon_rims(true);\n        super::rim(p, r, 22.0, 0.4);\n        crate::gfx::set_icon_rims(false);\n        if c.id == open_id {\n            p.stroke_rounded(r.inset(1.0), 21.0, 2.0, Color::rgba(0.26, 0.53, 1.0, 1.0));\n        }", 'p583 src/launcher/siri.rs 1')
group("p583 rims as in 580, the light fading sooner round the corners; the Siri chat cards keep 582's", p583_rims)

bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p583 could not apply:", n)
    print("!! Nothing was changed (583 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p583 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.583"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p583_notes.md <<'NOTES'
# Dynamic Notch 3.0.583

The rims are back to how they were in 580, with the light fading out sooner round the corners.

## Glass rims
- The rims are exactly as they were in 580: same thickness, same glow, same faint line all the way round.
- The one change: the bright light now fades out sooner as it goes round each corner, everywhere.
- Round (circle) buttons are unchanged.
- The chat cards in the Siri window's side list keep the 582 rim, lit like Apple's icons.

## Honest notes
- Not tested on real Windows yet. I checked it by drawing the rims here and comparing them with 580's.
- No extra RAM, CPU or GPU use while nothing is happening. Each rim is still worked out once and kept.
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
{ echo "Update $V"; echo; cat /tmp/p583_notes.md; } > /tmp/p583_msg.txt
git commit -q -F /tmp/p583_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p583_rel && mkdir -p /tmp/p583_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p583_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p583_rel/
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
  gh release upload "v$V" /tmp/p583_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p583_notes.md && REL=1
else
  gh release create "v$V" /tmp/p583_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p583_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 583 built"
EOF
