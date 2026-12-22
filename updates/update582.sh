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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims"; do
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
rm -rf /tmp/p582_bak && mkdir -p /tmp/p582_bak
cp -r src /tmp/p582_bak/src
cp Cargo.toml /tmp/p582_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p582_bak/Cargo.lock
restore() {
  [ -d /tmp/p582_bak/src ] && rm -rf src && cp -r /tmp/p582_bak/src src
  cp /tmp/p582_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p582_bak/Cargo.lock ] && cp /tmp/p582_bak/Cargo.lock Cargo.lock
  echo "!! update 582 was undone, your files are as they were"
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
    def n(s):
        pat = (r"[ \t]*" if s[:1].isspace() else "") + flex(s.lstrip())
        return len(re.findall(pat, t))
    # (already in: this part of 582 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS581 = "p581: round buttons keep their rims" in rd("src/gfx/mod.rs")
except KeyError:
    HAS581 = False
if not HAS581:
    print("!! Update 581 isn't in your files yet. Run the 581 block first, then this one.")
    sys.exit(1)

# ====================== update 582 ======================
def p582_rims():
    hunk('src/gfx/mod.rs', "            let Ok(real) = (unsafe { dc1.CreateFilledGeometryRealization(&g, tol) }) else { return };\n            e.insert((real, frame));\n        }\n        // p581: the light lies along the straight edges and fades before the corners, as on Apple's glass: the outline\n        // is drawn faint all the way round, and over it each straight edge's own line, narrowing to nothing over a\n        // short stretch before the corner's curve begins (round buttons keep their rims exactly as they were)\n        let (lw, lh, lrd, lh2) = (uq(key.1), uq(key.2), uq(key.3), uq(key.4) * 0.5);\n        let budget = lw.min(lh) * 0.5;\n        let reach = if key.0 == 19 && lrd > 0.01 {\n            ((1.0 + (budget / lrd - 1.0).clamp(0.0, 1.0)) * lrd).min(budget)\n        } else {\n            lrd\n        };\n        let fade = (0.9 * lrd).clamp(6.0, 36.0);\n        let round = (lw - lh).abs() < 1.0 && reach >= budget - 1.0;\n        let skey: RKey = (if key.0 == 19 { 41 } else { 40 }, key.1, key.2, key.3, key.4);\n        if !round {\n            if let std::collections::hash_map::Entry::Vacant(e) = cache.entry(skey) {\n                let Some(g) = self.path(|b| {\n                    // one edge's line: from `a` to `z` (each where the corner's curve ends) along the edge, `out` the\n                    // way out of the shape; full width once `fade` in from each end\n                    let strip = |a: (f32, f32), z: (f32, f32), out: (f32, f32)| {\n                        let len = ((z.0 - a.0).powi(2) + (z.1 - a.1).powi(2)).sqrt();\n                        if len < 0.5 {\n                            return;\n                        }\n                        let (ux, uy) = ((z.0 - a.0) / len, (z.1 - a.1) / len);\n                        let f = fade.min(len * 0.5);\n                        let hm = lh2 * (len * 0.5 / fade).min(1.0);\n                        let at = |t: f32, o: f32| (a.0 + ux * t + out.0 * o, a.1 + uy * t + out.1 * o);\n                        let pts =\n                            [at(0.0, 0.0), at(f, hm), at(len - f, hm), at(len, 0.0), at(len - f, -hm), at(f, -hm)];\n                        b.move_to(pts[0].0, pts[0].1);\n                        for q in &pts[1..] {\n                            b.line_to(q.0, q.1);\n                        }\n                        b.close();\n                    };\n                    strip((reach, 0.0), (lw - reach, 0.0), (0.0, -1.0));\n                    strip((reach, lh), (lw - reach, lh), (0.0, 1.0));\n                    strip((0.0, reach), (0.0, lh - reach), (-1.0, 0.0));\n                    strip((lw, reach), (lw, lh - reach), (1.0, 0.0));\n                }) else {\n                    return;\n                };\n                let tol = D2D1_DEFAULT_FLATTENING_TOLERANCE / self.scale.max(1.0);\n                let Ok(real) = (unsafe { dc1.CreateFilledGeometryRealization(&g, tol) }) else { return };\n                e.insert((real, frame));\n            }\n        }\n        let straight = if round {\n            None\n        } else {\n            cache.get_mut(&skey).map(|e| {\n                e.1 = frame;\n                e.0.clone()\n            })\n        };\n        let entry = cache.get_mut(&key).unwrap();\n        entry.1 = frame;\n        let at = Matrix3x2::translation(r.x, r.y) * self.local * self.base;", "            let Ok(real) = (unsafe { dc1.CreateFilledGeometryRealization(&g, tol) }) else { return };\n            e.insert((real, frame));\n        }\n        // p582: the light as on Apple's icons: the outline faint all the way round, and over it the light along the\n        // edges facing it (the far side fainter), running on round the corners, fading as it goes, gone a little way\n        // along the sides (a circle keeps its light as it was)\n        let (lw, lh, lrd) = (uq(key.1), uq(key.2), uq(key.3));\n        let budget = lw.min(lh) * 0.5;\n        let reach = if key.0 == 19 && lrd > 0.01 {\n            ((1.0 + (budget / lrd - 1.0).clamp(0.0, 1.0)) * lrd).min(budget)\n        } else {\n            lrd\n        };\n        let round = (lw - lh).abs() < 1.0 && reach >= budget - 1.0;\n        let entry = cache.get_mut(&key).unwrap();\n        entry.1 = frame;\n        let at = Matrix3x2::translation(r.x, r.y) * self.local * self.base;", 'p582 rims 1')
    hunk('src/gfx/mod.rs', "            };\n            let Ok(brush) = self.dc.CreateLinearGradientBrush(&props, None, &coll) else { return };\n            self.dc.SetTransform(&at);\n            if let Some(st) = &straight {\n                // (p581: faint all the way round, then the straight edges' light over it)\n                brush.SetOpacity(0.3);\n                dc1.DrawGeometryRealization(&entry.0, &brush);\n                brush.SetOpacity(1.0);\n                dc1.DrawGeometryRealization(st, &brush);\n            } else {\n                dc1.DrawGeometryRealization(&entry.0, &brush);\n            }\n            self.dc.SetTransform(&restore);\n        }", "            };\n            let Ok(brush) = self.dc.CreateLinearGradientBrush(&props, None, &coll) else { return };\n            self.dc.SetTransform(&at);\n            if round {\n                dc1.DrawGeometryRealization(&entry.0, &brush);\n            } else {\n                brush.SetOpacity(0.15);\n                dc1.DrawGeometryRealization(&entry.0, &brush);\n                // the light: brightest at the lit edge, down to nothing a little past the corners, the far side's\n                // about two thirds as bright; measured along the light's way across the shape\n                let top = src.iter().map(|(_, c)| *c).fold(Color::white(0.0), |m, c| if c.a > m.a { c } else { m });\n                let (a0, a1) = match from {\n                    Some((lx, ly)) if ((lx - r.cx()).powi(2) + (ly - r.cy()).powi(2)) > 1.0 => (start, end),\n                    _ => (v2(r.w * 0.5, 0.0), v2(r.w * 0.5, r.h)),\n                };\n                let span = ((a1.X - a0.X).powi(2) + (a1.Y - a0.Y).powi(2)).sqrt().max(1.0);\n                // (by distance from the lit edge, in parts of the corner's reach)\n                const P: [(f32, f32); 8] = [\n                    (0.0, 1.0),\n                    (0.12, 0.8),\n                    (0.25, 0.55),\n                    (0.4, 0.38),\n                    (0.6, 0.22),\n                    (0.8, 0.12),\n                    (1.0, 0.06),\n                    (1.45, 0.0),\n                ];\n                let prof = |d: f32| {\n                    let u = d / reach.max(1.0);\n                    for w in P.windows(2) {\n                        if u <= w[1].0 {\n                            let t = (u - w[0].0) / (w[1].0 - w[0].0);\n                            return w[0].1 + (w[1].1 - w[0].1) * t;\n                        }\n                    }\n                    0.0\n                };\n                let mut at_pts: Vec<f32> = Vec::with_capacity(18);\n                for (k, _) in P {\n                    let d = (k * reach).min(span);\n                    at_pts.push(d / span);\n                    at_pts.push(1.0 - d / span);\n                }\n                at_pts.push(0.5);\n                at_pts.sort_by(|a, b| a.partial_cmp(b).unwrap_or(std::cmp::Ordering::Equal));\n                at_pts.dedup_by(|a, b| (*a - *b).abs() < 1e-4);\n                let stops2: Vec<D2D1_GRADIENT_STOP> = at_pts\n                    .iter()\n                    .map(|&t| {\n                        let k = (prof(t * span) + 0.68 * prof((1.0 - t) * span)).min(1.0);\n                        D2D1_GRADIENT_STOP { position: t, color: d2c(top.alpha(top.a * k * self.alpha)) }\n                    })\n                    .collect();\n                if let Ok(coll2) = ID2D1RenderTarget::CreateGradientStopCollection(\n                    &self.dc,\n                    &stops2,\n                    D2D1_GAMMA_2_2,\n                    D2D1_EXTEND_MODE_CLAMP,\n                ) {\n                    let props2 = D2D1_LINEAR_GRADIENT_BRUSH_PROPERTIES { startPoint: a0, endPoint: a1 };\n                    if let Ok(b2) = self.dc.CreateLinearGradientBrush(&props2, None, &coll2) {\n                        dc1.DrawGeometryRealization(&entry.0, &b2);\n                    }\n                }\n            }\n            self.dc.SetTransform(&restore);\n        }", 'p582 rims 2')
    hunk('src/gfx/mod.rs', "    let b = ((p - arc_len - c - d) / 3.0).max(0.0);\n    let a = 2.0 * b;\n    let mut pts: Vec<(f32, f32)> = Vec::with_capacity(80);\n    // p581: how far along each straight edge its light takes to come in after the corner's curve ends (none on a\n    // round shape, which has no straight edge: there the light follows the edge as before)\n    let fade = if round { 0.0 } else { (0.9 * rad).clamp(6.0 * px1, 36.0 * px1) };\n    let far = p + fade + band + 4.0 * px1 + 8.0;\n    pts.push((far, 0.0));\n    let cubic = |pts: &mut Vec<(f32, f32)>, p0: (f32, f32), p1: (f32, f32), p2: (f32, f32), p3: (f32, f32)| {\n        // (p579: finely, so the outline's direction turns smoothly)", "    let b = ((p - arc_len - c - d) / 3.0).max(0.0);\n    let a = 2.0 * b;\n    let mut pts: Vec<(f32, f32)> = Vec::with_capacity(80);\n    // p582: room for the light's tail: it runs on round the corner and a little way along the next edge (a corner's\n    // curve is never longer than 1.6 times its reach)\n    let far = if round { p + band + 4.0 * px1 + 8.0 } else { p + 1.6 * p * 0.7 + band + 4.0 * px1 + 8.0 };\n    pts.push((far, 0.0));\n    let cubic = |pts: &mut Vec<(f32, f32)>, p0: (f32, f32), p1: (f32, f32), p2: (f32, f32), p3: (f32, f32)| {\n        // (p579: finely, so the outline's direction turns smoothly)", 'p582 rims 3')
    hunk('src/gfx/mod.rs', "    // (the picture reaches `o` px outside the shape too, so the edge's line is smooth there)\n    let o = (1.6 * px1).ceil() as usize;\n    let of = o as f32;\n    let cpx = ((p + fade).max(band + 3.0 * px1).ceil() as usize) + 2 + o;\n    let n = 2 * cpx + 1;\n    let ln = (lx * lx + ly * ly).sqrt().max(1e-4);\n    let (lx, ly) = (lx / ln, ly / ln);", "    // (the picture reaches `o` px outside the shape too, so the edge's line is smooth there)\n    let o = (1.6 * px1).ceil() as usize;\n    let of = o as f32;\n    // p582: how far along the outline each point is: from the end of the top edge's straight part (`s0`) round the curve\n    // to the start of the left edge's (`s1`); the light is measured along it (Apple's icons, looked at closely: full\n    // along a lit edge, softening a little before the corner, about 40 % half way round it, a little where the next\n    // edge begins, gone soon after)\n    let mut cum = vec![0.0f32; pts.len()];\n    for i in 1..pts.len() {\n        cum[i] = cum[i - 1] + ((pts[i].0 - pts[i - 1].0).powi(2) + (pts[i].1 - pts[i - 1].1).powi(2)).sqrt();\n    }\n    let (s0, s1) = (cum[1], cum[pts.len() - 2]);\n    let lc = (s1 - s0).max(1.0);\n    let tail = if round { 0.0 } else { 0.35 * lc };\n    let cpx = ((p + tail).max(band + 3.0 * px1).ceil() as usize) + 2 + o;\n    let n = 2 * cpx + 1;\n    let ln = (lx * lx + ly * ly).sqrt().max(1e-4);\n    let (lx, ly) = (lx / ln, ly / ln);", 'p582 rims 4')
    hunk('src/gfx/mod.rs', '        })\n        .collect();\n    let qn = cpx + 1;\n    let mut quad = vec![(f32::MIN, 0.0f32, 0.0f32); qn * qn];\n    let reach_out = dark_at + 3.0 * dark_w;\n    for qy in 0..qn {\n        let cy = qy as f32 + 0.5 - of;', '        })\n        .collect();\n    let qn = cpx + 1;\n    let mut quad = vec![(f32::MIN, 0.0f32, 0.0f32, 0.0f32); qn * qn];\n    let reach_out = dark_at + 3.0 * dark_w;\n    for qy in 0..qn {\n        let cy = qy as f32 + 0.5 - of;', 'p582 rims 5')
    hunk('src/gfx/mod.rs', '            }\n            let (mut best, mut inside) = (f32::MAX, true);\n            let mut sn = (-0.7071f32, -0.7071f32);\n            for (k, w) in pts.windows(2).enumerate() {\n                let (x0, y0) = w[0];\n                let (dx, dy) = (w[1].0 - x0, w[1].1 - y0);', '            }\n            let (mut best, mut inside) = (f32::MAX, true);\n            let mut sn = (-0.7071f32, -0.7071f32);\n            let mut sa = 0.0f32;\n            for (k, w) in pts.windows(2).enumerate() {\n                let (x0, y0) = w[0];\n                let (dx, dy) = (w[1].0 - x0, w[1].1 - y0);', 'p582 rims 6')
    hunk('src/gfx/mod.rs', "                    let (x, y) = (n0.0 + (n1.0 - n0.0) * t, n0.1 + (n1.1 - n0.1) * t);\n                    let l = (x * x + y * y).sqrt().max(1e-6);\n                    sn = (x / l, y / l);\n                }\n            }\n            let dist = best.sqrt();\n            let sd = if inside { dist } else { -dist };\n            // the edge's outward direction there\n            quad[qy * qn + qx] = (sd, sn.0, sn.1);\n        }\n    }\n    let mut out = vec![0u32; n * n];", "                    let (x, y) = (n0.0 + (n1.0 - n0.0) * t, n0.1 + (n1.1 - n0.1) * t);\n                    let l = (x * x + y * y).sqrt().max(1e-6);\n                    sn = (x / l, y / l);\n                    sa = cum[k] + (cum[k + 1] - cum[k]) * t;\n                }\n            }\n            let dist = best.sqrt();\n            let sd = if inside { dist } else { -dist };\n            // the edge's outward direction there\n            quad[qy * qn + qx] = (sd, sn.0, sn.1, sa);\n        }\n    }\n    let mut out = vec![0u32; n * n];", 'p582 rims 7')
    hunk('src/gfx/mod.rs', "            } else {\n                (cpx, 1.0)\n            };\n            let (sd, nx, ny) = quad[qy * qn + qx];\n            if sd < -of || sd > reach_out {\n                continue;\n            }\n            // p581: the bright light lies along the straight edges only: it fades in after the corner's curve has ended,\n            // so it never runs round a corner (each pixel takes the top edge's share and the side's by which way it faces)\n            let along = if round {\n                1.0\n            } else {\n                let ease = |t: f32| {\n                    let t = t.clamp(0.0, 1.0);\n                    t * t * (3.0 - 2.0 * t)\n                };\n                let (ux, uy) = (qx as f32 + 0.5 - of, qy as f32 + 0.5 - of);\n                ease((ux - p) / fade) * ny * ny + ease((uy - p) / fade) * nx * nx\n            };\n            let cov = (sd + 0.5).clamp(0.0, 1.0);\n            // (turned back for a mirrored corner)\n            let (nx, ny) = (nx * fx, ny * fy);", '            } else {\n                (cpx, 1.0)\n            };\n            let (sd, nx, ny, sa) = quad[qy * qn + qx];\n            if sd < -of || sd > reach_out {\n                continue;\n            }\n            let cov = (sd + 0.5).clamp(0.0, 1.0);\n            // (turned back for a mirrored corner)\n            let (nx, ny) = (nx * fx, ny * fy);', 'p582 rims 8')
    hunk('src/gfx/mod.rs', "                // (each point stands for an eighth of the pixel each way, across a line `w` wide)\n                (acc / 64.0).min(1.0)\n            };\n            // p571: the light fades out sooner along the sides (Apple's): it hugs the corners that face the light\n            // p573: the light on the rims ends sooner, as on Apple's glass: it stays on the corners (as bright as\n            // before) and the long sides keep only a faint line\n            let fs = f.max(0.0).powi(16) * along;\n            let bs = (-f).max(0.0).powi(16) * along;\n            let din = sd.max(0.0);\n            let glow = if sd > 0.0 && din < band { (1.0 - din / band).powi(2) * cov } else { 0.0 };\n            // (p574: a little more soft glow just inside the lit top and bottom on the smaller glass, as Apple's widgets)\n            let gk = if full { 0.015 + 0.05 * fs + 0.07 * bs } else { 0.012 + 0.05 * fs + 0.065 * bs };\n            let lit = line * (if full { 0.18 } else { 0.15 } + 0.75 * fs + 0.55 * bs) + glow * gk;\n            // colour: a touch cool where it faces the light, a touch warm on the far side\n            let wsum = fs + bs + 1e-4;\n            let tw = (fs + bs).min(1.0);", "                // (each point stands for an eighth of the pixel each way, across a line `w` wide)\n                (acc / 64.0).min(1.0)\n            };\n            let din = sd.max(0.0);\n            let (fs, bs, lit) = if round {\n                // (a round button keeps its rim exactly as it was)\n                let fs = f.max(0.0).powi(16);\n                let bs = (-f).max(0.0).powi(16);\n                let glow = if sd > 0.0 && din < band { (1.0 - din / band).powi(2) * cov } else { 0.0 };\n                let gk = if full { 0.015 + 0.05 * fs + 0.07 * bs } else { 0.012 + 0.05 * fs + 0.065 * bs };\n                (fs, bs, line * (if full { 0.18 } else { 0.15 } + 0.75 * fs + 0.55 * bs) + glow * gk)\n            } else {\n                // p582: Apple's icon rims: the edges facing the light (and, fainter, the far side) are lit along their\n                // whole length; the light runs on round each corner, fading as it goes, and is gone a little way along\n                // the next edge; the edges side-on to the light have none of their own\n                let ease = |t: f32| {\n                    let t = t.clamp(0.0, 1.0);\n                    t * t * (3.0 - 2.0 * t)\n                };\n                let w_of = |s: f32| {\n                    let u = s / lc;\n                    if u <= 0.0 {\n                        1.0 - 0.15 * ease((u + 0.3) / 0.3)\n                    } else {\n                        0.85 * (-1.6 * u).exp() * (1.0 - ease((u - 0.7) / 0.6))\n                    }\n                };\n                // (how far round from the top or bottom edge, and from the side)\n                let (wh, wv) = (w_of(sa - s0), w_of(s1 - sa));\n                // (the top or bottom edge here, and the side: how squarely each faces the light, or away from it)\n                let fh = -fy * ly;\n                let fv = -fx * lx;\n                let face = |c: f32| c.max(0.0).powi(4);\n                let (hf, hb, vf, vb) = (face(fh), face(-fh), face(fv), face(-fv));\n                let fs = (hf * wh + vf * wv).min(1.0);\n                let bs = (hb * wh + vb * wv).min(1.0);\n                // a soft glow just inside the lit edges (about 6 px on Apple's icons), as bright as the line there\n                let glow = if sd > 0.0 { (-din / (2.6 * px1)).exp() * cov } else { 0.0 };\n                let gk = 0.004 + 0.2 * fs + 0.13 * bs;\n                // (and the line itself soft on its inner side, about two px wide as Apple's is)\n                let soft = if sd > 0.0 { (-((din - 1.3 * px1) / (0.8 * px1)).powi(2)).exp() * cov } else { 0.0 };\n                let lit = line * (if full { 0.045 } else { 0.035 } + 0.66 * fs + 0.46 * bs)\n                    + glow * gk\n                    + soft * (0.2 * fs + 0.13 * bs);\n                (fs, bs, lit)\n            };\n            // colour: a touch cool where it faces the light, a touch warm on the far side\n            let wsum = fs + bs + 1e-4;\n            let tw = (fs + bs).min(1.0);", 'p582 rims 9')
group("p582 glass rims lit as on Apple's icons", p582_rims)

bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p582 could not apply:", n)
    print("!! Nothing was changed (582 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p582 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.582"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p582_notes.md <<'NOTES'
# Dynamic Notch 3.0.582

Glass rims lit the way Apple's own icons are.

## Glass rims
- Measured from Apple's icons: the light is brightest along the top edge, carries on round the corners getting softer, and fades out a little way down the sides. The bottom has the same light at about two-thirds the strength. The sides have almost no line of their own.
- A soft glow sits just inside the lit edges, as on Apple's icons.
- 581 cut the light off before the corners, which made the media player's rims (and others) look too short. They're full length again, now with the fade.
- Everywhere rims are drawn: menu bar lists, Control Center, widgets and the media player, the dock's menus, the launcher, alerts and buttons. Round (circle) buttons stay exactly as they were.

## Honest notes
- Not tested on real Windows yet. I checked it by drawing the rims here and comparing them with Apple's icons, number by number.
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
{ echo "Update $V"; echo; cat /tmp/p582_notes.md; } > /tmp/p582_msg.txt
git commit -q -F /tmp/p582_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p582_rel && mkdir -p /tmp/p582_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p582_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p582_rel/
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
  gh release upload "v$V" /tmp/p582_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p582_notes.md && REL=1
else
  gh release create "v$V" /tmp/p582_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p582_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 582 built"
EOF
