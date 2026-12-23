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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing" "p593: the tile every icon in the launcher sits on" "p594: (x, y) is where the outline already is" "p595: asked by the Control Center's rim" "p596: how far a lit outline's light reaches" "p597: how far the loudness has to turn back" "p598: the line round the ball that marks its shape"; do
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
rm -rf /tmp/p598_bak && mkdir -p /tmp/p598_bak
cp -r src /tmp/p598_bak/src
cp Cargo.toml /tmp/p598_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p598_bak/Cargo.lock
restore() {
  [ -d /tmp/p598_bak/src ] && rm -rf src && cp -r /tmp/p598_bak/src src
  cp /tmp/p598_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p598_bak/Cargo.lock ] && cp /tmp/p598_bak/Cargo.lock Cargo.lock
  echo "!! update 598 was undone, your files are as they were"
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
    # (already in: this part of 598 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS597 = "p597: how far the loudness has to turn back" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS597 = False
if not HAS597:
    print("!! Update 597 isn't in your files yet. Run the 597 block first, then this one.")
    sys.exit(1)

# ====================== update 598 ======================
def p598_all():
    hunk('src/glasscap.rs', "/// The light blur on the picture (in its small pixels), so it matches the soft glass and shows no stair-steps.\n// (3.6 screen pixels, whatever the resolution)\nconst BLUR: f32 = 3.6 / DOWN;\n/// The Siri orb is Apple's clear glass: hardly blurred at all, only bent.\n#[allow(dead_code)]\nconst ORB_BLUR: f32 = 0.6;\n/// The band at the rim that bends is at most this share of the piece's shorter side (its width is a setting).\nconst BAND_SHARE: f32 = 0.5;\n", "/// The light blur on the picture (in its small pixels), so it matches the soft glass and shows no stair-steps.\n// (3.6 screen pixels, whatever the resolution)\nconst BLUR: f32 = 3.6 / DOWN;\n/// The Siri orb is Apple's clear glass: hardly blurred at all, only bent (in the picture's small pixels).\n/// p598: used again: about one screen pixel, the lightest blur there is (about 5% of the strongest)\nconst ORB_BLUR: f32 = 0.6;\n/// The band at the rim that bends is at most this share of the piece's shorter side (its width is a setting).\nconst BAND_SHARE: f32 = 0.5;\n", 'p598 src/glasscap.rs 1')
    hunk('src/glasscap.rs', "        2.0\n    } else if cc {\n        f32::from_bits(CC_BLUR.load(std::sync::atomic::Ordering::Relaxed))\n    } else if orb || k4 == 6 {\n        8.0\n    } else if cover {\n        // (the launcher's glass blurs strongly and smoothly, as in macOS 27)\n", "        2.0\n    } else if cc {\n        f32::from_bits(CC_BLUR.load(std::sync::atomic::Ordering::Relaxed))\n    } else if orb {\n        // p598: the orb's glass ball barely blurs: its lower half is clear glass\n        ORB_BLUR * DOWN\n    } else if k4 == 6 {\n        8.0\n    } else if cover {\n        // (the launcher's glass blurs strongly and smoothly, as in macOS 27)\n", 'p598 src/glasscap.rs 2')
    hunk('src/glasscap.rs', "            } else if orb {\n                // p579: the Siri orb's glass bends only in its lower half (as Apple's listening orb: the top is its dark\n                // glass), coming in softly just under its middle\n                let t = ((py / hy.max(1.0) + 0.04) / 0.18).clamp(0.0, 1.0);\n                (0.5 - d).clamp(0.0, 1.0) * t * t * (3.0 - 2.0 * t)\n            } else if cover {\n                (0.5 - d).clamp(0.0, 1.0)\n", "            } else if orb {\n                // p579: the Siri orb's glass bends only in its lower half (as Apple's listening orb: the top is its dark\n                // glass), coming in softly just under its middle\n                // p598: from a little higher, above anywhere the tilted streak reaches, so all of the clear glass under\n                // it is bent and barely blurred (the change from the launcher's blur hides under the top's dark glass)\n                let t = ((py / hy.max(1.0) + 0.34) / 0.14).clamp(0.0, 1.0);\n                (0.5 - d).clamp(0.0, 1.0) * t * t * (3.0 - 2.0 * t)\n            } else if cover {\n                (0.5 - d).clamp(0.0, 1.0)\n", 'p598 src/glasscap.rs 3')
    hunk('src/launcher/mac27.rs', "/// p553: the bar's black, as in macOS 27's Search or Ask (measured in the video): 0.95 at the top easing almost\n/// straight down to 0.50 at the bottom, so the bar never turns clear; Siri's card (`card` 1) keeps its own fall.\nfn bar_fade(card: f32, floor: f32) -> [(f32, Color); 18] {\n    const APPLE: [(f32, f32); 9] = [\n        (0.0, 0.96),\n        (0.02, 0.95),\n        (0.16, 0.90),\n        (0.30, 0.84),\n        (0.44, 0.79),\n        (0.57, 0.73),\n        (0.71, 0.66),\n        (0.85, 0.59),\n        (1.0, 0.50),\n    ];\n    // p561: Siri's card: black over its top, then a long, deep fade (measured on Apple's: still dark at 40%)\n    let soft = black_soft(0.95, 0.34, 0.86, floor);\n    let at = |u: f32, st: &[(f32, f32)]| -> f32 {\n", "/// p553: the bar's black, as in macOS 27's Search or Ask (measured in the video): 0.95 at the top easing almost\n/// straight down to 0.50 at the bottom, so the bar never turns clear; Siri's card (`card` 1) keeps its own fall.\nfn bar_fade(card: f32, floor: f32) -> [(f32, Color); 18] {\n    const APPLE: [(f32, f32); 9] = BAR_APPLE;\n    // p561: Siri's card: black over its top, then a long, deep fade (measured on Apple's: still dark at 40%)\n    let soft = black_soft(0.95, 0.34, 0.86, floor);\n    let at = |u: f32, st: &[(f32, f32)]| -> f32 {\n", 'p598 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', "const ORB_MAX: usize = 176;\n/// The picture reaches this far past the ball (1 = its edge), for the soft shadow under it.\nconst ORB_EXT: f32 = 1.24;\n\n/// p582: the Siri wave's own numbers, from the Siri27SiriAnimation shader by Will Suo (MIT License,\n/// Copyright (c) 2026 Will Suo; https://github.com/WillSuo-Github/Siri27SiriAnimation), a Metal port of the Siri GLSL\n", "const ORB_MAX: usize = 176;\n/// The picture reaches this far past the ball (1 = its edge), for the soft shadow under it.\nconst ORB_EXT: f32 = 1.24;\n/// p598: under the streak the ball turns to clear glass between these depths below the streak's middle (in its\n/// radius): nothing dark and, quiet, no light, only the screen behind it, bent by the glass ball and barely blurred.\nconst CLEAR_FROM: f32 = 0.03;\nconst CLEAR_TO: f32 = 0.11;\n/// p598: the line round the ball that marks its shape: how wide (device pixels) and how bright, and the faint dark\n/// line just outside it (so it shows over a light screen too).\nconst RING_PX: f32 = 1.1;\nconst RING_LIGHT: f32 = 0.42;\nconst RING_DARK: f32 = 0.16;\n/// p598: the light tint of the launcher's glass, which the ball's top now carries itself (with the bar's dark).\nconst PANE_DARK: f32 = 0.06;\n/// p553: Apple's bar: how dark it is from its top (0) to its bottom (1).\nconst BAR_APPLE: [(f32, f32); 9] = [\n    (0.0, 0.96),\n    (0.02, 0.95),\n    (0.16, 0.90),\n    (0.30, 0.84),\n    (0.44, 0.79),\n    (0.57, 0.73),\n    (0.71, 0.66),\n    (0.85, 0.59),\n    (1.0, 0.50),\n];\n\n/// p598: how dark the launcher's bar is at `u` (0 its top, 1 its bottom).\nfn bar_dark(u: f32) -> f32 {\n    let u = u.clamp(0.0, 1.0);\n    for w in BAR_APPLE.windows(2) {\n        if u <= w[1].0 {\n            let t = ((u - w[0].0) / (w[1].0 - w[0].0).max(1e-4)).clamp(0.0, 1.0);\n            return w[0].1 + (w[1].1 - w[0].1) * t;\n        }\n    }\n    BAR_APPLE[BAR_APPLE.len() - 1].1\n}\n\n/// p582: the Siri wave's own numbers, from the Siri27SiriAnimation shader by Will Suo (MIT License,\n/// Copyright (c) 2026 Will Suo; https://github.com/WillSuo-Github/Siri27SiriAnimation), a Metal port of the Siri GLSL\n", 'p598 src/launcher/mac27.rs 2')
    hunk('src/launcher/mac27.rs', "            let u = un(x);\n            let d = (u * u + v * v).sqrt();\n            let cover = ((1.0 - d) * edge_px + 0.5).clamp(0.0, 1.0);\n            // the soft shadow round the ball (a little lower than it), where the ball does not cover\n            let sd = (u * u + (v - 0.08) * (v - 0.08)).sqrt();\n            let shadow = 0.18 * (1.0 - ss(0.90, 1.22, sd)) * (1.0 - cover);\n            // (a faint glow just outside the glass's edge)\n            let og = 0.06 * ss(1.04, 1.0, d) * (1.0 - cover);\n            if cover <= 0.0 {\n                *out = (to8(shadow + og) << 24) | (to8(og * 0.92) << 16) | (to8(og * 0.94) << 8) | to8(og);\n                continue;\n            }\n            // the glass: dark, a little more toward the top (the launcher's glass lies under it)\n            let mut a = 0.34 + 0.30 * ss(0.25, -0.85, v);\n            // (p583: quiet, as Apple's listening orb: the glass above the horizon is nearly black)\n            a += 0.12 * s * (1.0 - open) * ss(0.0, -0.5, v);\n            let mut l = [0f32; 3];\n            let mid = mids[x];\n            let dv = v - mid;\n", "            let u = un(x);\n            let d = (u * u + v * v).sqrt();\n            let cover = ((1.0 - d) * edge_px + 0.5).clamp(0.0, 1.0);\n            // p598: under the streak the ball is clear glass\n            let clear = ss(CLEAR_FROM, CLEAR_TO, v - mids[x]);\n            // (and a crisp line round it marks its shape: bright just inside the edge, faintly dark just outside)\n            let ring = cover - ((1.0 - d) * edge_px + 0.5 - RING_PX).clamp(0.0, 1.0);\n            let halo = RING_DARK * (((1.0 - d) * edge_px + 1.5).clamp(0.0, 1.0) - cover);\n            // the soft shadow round the ball (a little lower than it), where the ball does not cover\n            // (p598: none round the clear glass)\n            let sd = (u * u + (v - 0.08) * (v - 0.08)).sqrt();\n            let shadow = 0.18 * (1.0 - ss(0.90, 1.22, sd)) * (1.0 - cover) * (1.0 - clear);\n            // (a faint glow just outside the glass's edge)\n            let og = 0.06 * ss(1.04, 1.0, d) * (1.0 - cover) * (1.0 - clear);\n            if cover <= 0.0 {\n                *out = (to8(shadow + og + halo) << 24) | (to8(og * 0.92) << 16) | (to8(og * 0.94) << 8) | to8(og);\n                continue;\n            }\n            // the glass: dark, a little more toward the top (the launcher's glass lies under it)\n            let mut a = 0.34 + 0.30 * ss(0.25, -0.85, v);\n            // (p583: quiet, as Apple's listening orb: the glass above the horizon is nearly black)\n            a += 0.12 * s * (1.0 - open) * ss(0.0, -0.5, v);\n            // p598: the launcher's dark glass is no longer under the ball, so its top carries that dark itself (as dark\n            // as the two were together); the clear glass under the streak has none\n            a = 1.0 - (1.0 - a) * (1.0 - bar_dark((v + 1.0) * 0.5)) * (1.0 - PANE_DARK);\n            a *= 1.0 - clear;\n            let mut l = [0f32; 3];\n            let mid = mids[x];\n            let dv = v - mid;\n", 'p598 src/launcher/mac27.rs 3')
    hunk('src/launcher/mac27.rs', "                    }\n                }\n            }\n            // the ball's own soft edge, as a glass marble's: a little brighter toward the top left\n            let face = (-(0.5 * u + 0.85 * v) / d.max(1e-3)).max(0.0);\n            let edge = (0.0 + 0.04 * face) * (1.0 - open) * ss(0.86, 0.99, d) * (1.0 - ss(0.994, 1.0, d));\n", "                    }\n                }\n            }\n            // p598: quiet, nothing lights the clear glass under the streak (talking, the three lights still fill the\n            // ball)\n            let keep = 1.0 - clear * (1.0 - ss(0.0, 0.3, open));\n            l = l.map(|c| c * keep);\n            // the ball's own soft edge, as a glass marble's: a little brighter toward the top left\n            let face = (-(0.5 * u + 0.85 * v) / d.max(1e-3)).max(0.0);\n            let edge = (0.0 + 0.04 * face) * (1.0 - open) * ss(0.86, 0.99, d) * (1.0 - ss(0.994, 1.0, d));\n", 'p598 src/launcher/mac27.rs 4')
    hunk('src/launcher/mac27.rs', '                * (1.0 - ss(0.994, 1.0, d))\n                * ss(0.0, 0.5, v)\n                * ss(0.2, -0.6, u);\n            l[0] += rw;\n            l[1] += rw * 0.72;\n            l[2] += rw * 0.45;\n', '                * (1.0 - ss(0.994, 1.0, d))\n                * ss(0.0, 0.5, v)\n                * ss(0.2, -0.6, u);\n            // (p598: on the clear glass the line round the ball takes their place)\n            let (rw, edge) = (rw * (1.0 - clear), edge * (1.0 - clear));\n            l[0] += rw;\n            l[1] += rw * 0.72;\n            l[2] += rw * 0.45;\n', 'p598 src/launcher/mac27.rs 5')
    hunk('src/launcher/mac27.rs', '            let rgb = l.map(|c| c.min(1.0));\n            let m = rgb[0].max(rgb[1]).max(rgb[2]);\n            a = a * (1.0 - m) + m;\n            *out = (to8(a * cover + shadow) << 24)\n                | (to8(rgb[0] * cover) << 16)\n                | (to8(rgb[1] * cover) << 8)\n                | to8(rgb[2] * cover);\n', '            let rgb = l.map(|c| c.min(1.0));\n            let m = rgb[0].max(rgb[1]).max(rgb[2]);\n            a = a * (1.0 - m) + m;\n            // p598: the line round the ball, white light over the glass\n            let w = RING_LIGHT * ring / cover.max(1e-3);\n            let rgb = rgb.map(|c| c + w * (1.0 - c));\n            a += w * (1.0 - a);\n            *out = (to8(a * cover + shadow + halo) << 24)\n                | (to8(rgb[0] * cover) << 16)\n                | (to8(rgb[1] * cover) << 8)\n                | to8(rgb[2] * cover);\n', 'p598 src/launcher/mac27.rs 6')
    hunk('src/launcher/mac27.rs', "    p.line(cx, cy - e, cx, cy + e, w, c);\n}\n\n/// mic.fill: a filled capsule, its holder round under it and the stand. `s` is the symbol's height.\npub(super) fn sf_mic(p: &mut Painter, cx: f32, cy: f32, s: f32, c: Color) {\n    let (cw, ch) = (s * 0.36, s * 0.56);\n    let top = cy - s * 0.5;\n    p.fill_rounded(Rect::new(cx - cw * 0.5, top, cw, ch), cw * 0.5, c);\n    let w = (s * 0.085).max(1.3);\n    let hr = s * 0.30;\n    let hy = top + ch - cw * 0.5;\n    p.arc(cx, hy, hr, std::f32::consts::FRAC_PI_2, std::f32::consts::PI, w, c);\n    p.line(cx, hy + hr, cx, cy + s * 0.5, w, c);\n}\n\n/// square.and.pencil: a rounded square open at its top right, a pencil going into it from there.\n", "    p.line(cx, cy - e, cx, cy + e, w, c);\n}\n\n/// mic.fill: a filled capsule, the U-shaped holder round its lower half (its arms reaching up beside it), the stem and a\n/// short foot. `s` is the symbol's height.\n/// p598: drawn as one shape, filled once: its parts were drawn one over another, so where they met the see-through\n/// white doubled into bright blots, and the holder had no arms (it read as a wine glass, not a microphone).\npub(super) fn sf_mic(p: &mut Painter, cx: f32, cy: f32, s: f32, c: Color) {\n    use std::f32::consts::PI;\n    let w = (s * 0.095).max(1.4);\n    let h = w * 0.5;\n    let (cw, ch) = (s * 0.38, s * 0.58);\n    let top = cy - s * 0.5;\n    // (the holder's middle line: a little gap round the capsule)\n    let hr = cw * 0.5 + s * 0.07 + h;\n    let hy = top + ch - cw * 0.5;\n    let arm = hy - s * 0.12;\n    let foot = cy + s * 0.5 - h;\n    let fw = s * 0.40;\n    // (every part runs clockwise, so where they overlap they still fill once)\n    let shape = p.path(|b| {\n        b.rounded_rect(Rect::new(cx - cw * 0.5, top, cw, ch), cw * 0.5, true);\n        b.rounded_rect(Rect::new(cx - hr - h, arm - h, w, hy - arm + w), h, true);\n        b.rounded_rect(Rect::new(cx + hr - h, arm - h, w, hy - arm + w), h, true);\n        b.arc_stroke(cx, hy, hr, PI * 0.5, PI, w);\n        b.rounded_rect(Rect::new(cx - h, hy + hr - h, w, foot - hy - hr + w), h, true);\n        b.rounded_rect(Rect::new(cx - fw * 0.5 - h, foot - h, fw + w, w), h, true);\n    });\n    if let Some(g) = shape {\n        p.fill_geometry(&g, c);\n    }\n}\n\n/// square.and.pencil: a rounded square open at its top right, a pencil going into it from there.\n", 'p598 src/launcher/mac27.rs 7')
    hunk('src/launcher/mac27.rs', "                    styles.push(6);\n                }\n            }\n            // p579: the Siri orb's lower half is a glass ball that bends what is behind it (upside down), with the same\n            // liquid glass setting as the dock: only when the dock's glass bends, as strongly\n            let ball_k = {\n                let q = ((1.25 - shape.w / shape.h.max(1.0)) / 0.20).clamp(0.0, 1.0);\n                let round = q * q * (3.0 - 2.0 * q);\n                // (as the dock decides: the clear glass look, or the dock's own bend switch)\n                let dock_bends = crate::menubar::clear_glass() || crate::host::dock_bend();\n                if dock_bends && crate::host::bend_level() > 0.001 {\n                    orb_raw * round * round\n                } else {\n                    0.0\n                }\n            };\n            if ball_k > 0.01 {\n                // (after the bar's, the panel's and the buttons' pieces)\n", "                    styles.push(6);\n                }\n            }\n            // p579: the Siri orb's lower half is a glass ball that bends what is behind it (upside down)\n            // p598: always, whatever the dock's glass does (its lower half is clear glass, barely blurred)\n            let ball_k = {\n                let q = ((1.25 - shape.w / shape.h.max(1.0)) / 0.20).clamp(0.0, 1.0);\n                let round = q * q * (3.0 - 2.0 * q);\n                orb_raw * round * round\n            };\n            if ball_k > 0.01 {\n                // (after the bar's, the panel's and the buttons' pieces)\n", 'p598 src/launcher/mac27.rs 8')
    hunk('src/launcher/mac27.rs', "                        ],\n                    );\n                }\n                // p595: the Control Center's rim round the results\n                // p597: the launcher has no rims, only one along the bottom edge of the results, half as thick as the\n                // Control Center's\n                crate::menubar::cc_rim_bottom(&p, pr, pan_r);\n                p.push_clip(pr);\n                let head = match panel {\n                    Panel::Cats => CAT_HEAD,\n", '                        ],\n                    );\n                }\n                // p598: no rim on the results at all (nor anywhere on the launcher)\n                p.push_clip(pr);\n                let head = match panel {\n                    Panel::Cats => CAT_HEAD,\n', 'p598 src/launcher/mac27.rs 9')
    hunk('src/launcher/mac27.rs', "            // (p553: the bar's shadow falls in the gap, never over the results)\n            let hole = if lh > 8.0 && panel != Panel::None { Some((pr, pan_r)) } else { None };\n            soft_shadow(&mut p, shape, shape_r, self.cfg.glass_shadow * (1.0 - orb_raw), light_bg, hole);\n            pane(&mut p, g_img, g_whole, g_native, shape, shape_r, 0.12);\n            // (the buttons that are lenses are cut out of the black, so their own glass shows through)\n            let holes: Vec<(Rect, f32)> = lens.iter().filter(|l| l.2).map(|l| (l.0, l.1)).collect();\n            if let Some(g) = p.path(|b| {\n", "            // (p553: the bar's shadow falls in the gap, never over the results)\n            let hole = if lh > 8.0 && panel != Panel::None { Some((pr, pan_r)) } else { None };\n            soft_shadow(&mut p, shape, shape_r, self.cfg.glass_shadow * (1.0 - orb_raw), light_bg, hole);\n            // p598: as the pill turns into the round orb its dark glass goes from under it: the orb carries that dark over\n            // its top itself, and its lower half is clear glass (the screen behind it, bent by the glass ball and barely\n            // blurred). The same amount the orb is drawn with, so the two hand over evenly.\n            let orb_in = {\n                let q = ((1.25 - shape.w / shape.h.max(1.0)) / 0.20).clamp(0.0, 1.0);\n                orb_raw * q * q * (3.0 - 2.0 * q)\n            };\n            pane(&mut p, g_img, g_whole, g_native, shape, shape_r, 0.12 * (1.0 - orb_in));\n            // (the buttons that are lenses are cut out of the black, so their own glass shows through)\n            let holes: Vec<(Rect, f32)> = lens.iter().filter(|l| l.2).map(|l| (l.0, l.1)).collect();\n            if let Some(g) = p.path(|b| {\n", 'p598 src/launcher/mac27.rs 10')
    hunk('src/launcher/mac27.rs', "                // (while it waits the dark lies at the left, behind the dots, and fades out toward the right)\n                let wk = self.sp.a_work.clamp(0.0, 1.0);\n                let a0 = p.alpha;\n                p.alpha = a0 * (1.0 - wk);\n                // p553: Apple's bar: 0.95 easing to 0.50 at the bottom (Siri's card keeps its own fall)\n                p.fill_geometry_vgrad(&g, shape.y, shape.bottom(), &bar_fade(card_t, floor));\n                if wk > 0.001 {\n                    p.alpha = a0 * wk;\n                    // p557: the thinking pill is liquid glass: a light tint (darkest behind the dots) lets the live,\n                    // blurred glass under it show, like the rest of the launcher\n                    p.fill_geometry_hgrad(\n", "                // (while it waits the dark lies at the left, behind the dots, and fades out toward the right)\n                let wk = self.sp.a_work.clamp(0.0, 1.0);\n                let a0 = p.alpha;\n                p.alpha = a0 * (1.0 - wk) * (1.0 - orb_in);\n                // p553: Apple's bar: 0.95 easing to 0.50 at the bottom (Siri's card keeps its own fall)\n                p.fill_geometry_vgrad(&g, shape.y, shape.bottom(), &bar_fade(card_t, floor));\n                if wk > 0.001 {\n                    p.alpha = a0 * wk * (1.0 - orb_in);\n                    // p557: the thinking pill is liquid glass: a light tint (darkest behind the dots) lets the live,\n                    // blurred glass under it show, like the rest of the launcher\n                    p.fill_geometry_hgrad(\n", 'p598 src/launcher/mac27.rs 11')
    hunk('src/launcher/mac27.rs', "            // (a thin, sharp, very dim edge round the launcher)\n            // (p554: no edge round the bar, as in macOS 27)\n            // (no light line under the glass: its edge stays clean)\n            // p595: the Control Center's rim round the bar and Siri's card (fading out as it turns into the orb)\n            // p597: no rims on the launcher, only one along the bottom edge of the bar, half as thick as the Control\n            // Center's\n            if orb_raw < 0.99 {\n                let a0 = p.alpha;\n                p.alpha = a0 * (1.0 - orb_raw);\n                crate::menubar::cc_rim_bottom(&p, shape, shape_r);\n                p.alpha = a0;\n            }\n\n            if orb_raw > 0.02 {\n                // how loud the microphone is: the orb moves with the voice (louder more, softer less)\n", "            // (a thin, sharp, very dim edge round the launcher)\n            // (p554: no edge round the bar, as in macOS 27)\n            // (no light line under the glass: its edge stays clean)\n            // p598: no rim on the bar or Siri's card at all (nor anywhere on the launcher)\n\n            if orb_raw > 0.02 {\n                // how loud the microphone is: the orb moves with the voice (louder more, softer less)\n", 'p598 src/launcher/mac27.rs 12')
    hunk('src/menubar.rs', "    } else {\n        p.stroke_rounded(r.inset(0.5), (rad - 0.5).max(0.0), 1.0, Color::white(0.07));\n    }\n    crate::gfx::set_rim_squeeze(old);\n    crate::gfx::set_full_rims(was);\n}\n\n/// p597: only the bottom edge of the Control Center's rim, half as thick, every other value the same (the launcher's\n/// bar and its results): the band of light along the bottom edge of `thick_edge`, both of its lines, the whole band\n/// half as wide so the two lines still touch (no gap between them), fading out up the sides just before the corners as\n/// every rim outside the Control Center does (p596). The rest of that rim (its light along the top, the dark line down\n/// the sides, the breath of shadow round it) is left off, as it runs all the way round.\npub(crate) fn cc_rim_bottom(p: &Painter, r: Rect, rad: f32) {\n    if r.w <= 1.0 || r.h <= 1.0 {\n        return;\n    }\n    // (drawn at the Control Center's own width, then the whole band halved, its lines in step)\n    let was = crate::gfx::full_rims();\n    crate::gfx::set_full_rims(true);\n    let old_k = rim_scale();\n    set_rim_scale(old_k * 0.5);\n    let old = crate::gfx::rim_squeeze();\n    crate::gfx::set_rim_squeeze((CORNER_REACH * rad.min(r.w * 0.5).min(r.h * 0.5) / (0.2 * r.h).max(0.01)).min(1.0));\n    // (the lower half: the light is gone well before the middle of the sides, so nothing is cut off)\n    p.push_clip(Rect::new(r.x - 4.0, r.cy(), r.w + 8.0, r.h * 0.5 + 6.0));\n    if thick_glass() {\n        thick_light(p, r, rad, rim_scale());\n    } else {\n        // (the thick look off: the clear glass's thin dim edge, half as wide, along the bottom)\n        p.stroke_rounded(r.inset(0.25), (rad - 0.25).max(0.0), 0.5, Color::white(0.07));\n    }\n    p.pop_clip();\n    crate::gfx::set_rim_squeeze(old);\n    set_rim_scale(old_k);\n    crate::gfx::set_full_rims(was);\n}\n\n/// p596: how far from the edge the rim's light has faded out, in corner radii (the Control Center's 173-point tiles with\n", "    } else {\n        p.stroke_rounded(r.inset(0.5), (rad - 0.5).max(0.0), 1.0, Color::white(0.07));\n    }\n    crate::gfx::set_rim_squeeze(old);\n    crate::gfx::set_full_rims(was);\n}\n\n/// p596: how far from the edge the rim's light has faded out, in corner radii (the Control Center's 173-point tiles with\n", 'p598 src/menubar.rs 1')

group("598", p598_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p598 could not apply:", n)
    print("!! Nothing was changed (598 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p598 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.598"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p598_notes.md <<'NOTES'
# Dynamic Notch 3.0.598

- The launcher has no rims at all now: the last thin lines of light along the bottom of the search bar and of the
  results are gone too.
- The launcher's microphone is redrawn as a clean microphone: a rounded head, the U-shaped holder with its arms up
  beside it, the stem and a short foot, all one shape. It was drawn in pieces that overlapped into bright blots, and its
  holder had no arms, so it looked like a wine glass.
- The Siri orb's bottom half is clear glass: no dark tint, no haze, only the screen behind it, bent by the glass ball
  (upside down, as a real glass ball shows it) with the lightest blur there is, about one pixel. A thin bright line, with
  a faint dark edge just outside it, marks the ball's shape on light and dark screens alike. The top half keeps its dark
  glass and its streak of light. While Siri hears you talk, the coloured lights still move through the whole ball.
- The glass ball under the orb is always on now (it used to be there only while the dock's glass bending was on).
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
{ echo "Update $V"; echo; cat /tmp/p598_notes.md; } > /tmp/p598_msg.txt
git commit -q -F /tmp/p598_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p598_rel && mkdir -p /tmp/p598_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p598_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p598_rel/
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
  gh release upload "v$V" /tmp/p598_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p598_notes.md && REL=1
else
  gh release create "v$V" /tmp/p598_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p598_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 598 built"
EOF
