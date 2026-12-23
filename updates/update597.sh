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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing" "p593: the tile every icon in the launcher sits on" "p594: (x, y) is where the outline already is" "p595: asked by the Control Center's rim" "p596: how far a lit outline's light reaches" "p597: the Control Center's rim drawn from now on"; do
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
rm -rf /tmp/p597_bak && mkdir -p /tmp/p597_bak
cp -r src /tmp/p597_bak/src
cp Cargo.toml /tmp/p597_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p597_bak/Cargo.lock
restore() {
  [ -d /tmp/p597_bak/src ] && rm -rf src && cp -r /tmp/p597_bak/src src
  cp /tmp/p597_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p597_bak/Cargo.lock ] && cp /tmp/p597_bak/Cargo.lock Cargo.lock
  echo "!! update 597 was undone, your files are as they were"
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
    # (already in: this part of 597 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS596 = "p596: how far a lit outline's light reaches" in rd("src/gfx/mod.rs")
except KeyError:
    HAS596 = False
if not HAS596:
    print("!! Update 596 isn't in your files yet. Run the 596 block first, then this one.")
    sys.exit(1)

# ====================== update 597 ======================
def p597_all():
    hunk('src/dock.rs', "            }\n            if clear {\n                // (the clear look: the live glass shows through, lifted a touch, with a hairline edge)\n                crate::menubar::glass_skin(&p, bar, radius);\n            } else if self.cfg.glass {\n                // cheap liquid glass: Windows' own blur behind, a black wash (the slider), a soft light along the\n                // top and a thin highlight just inside the edge (no screen copy, so it costs next to nothing)\n", "            }\n            if clear {\n                // (the clear look: the live glass shows through, lifted a touch, with a hairline edge)\n                thin_rims(|| crate::menubar::glass_skin(&p, bar, radius));\n            } else if self.cfg.glass {\n                // cheap liquid glass: Windows' own blur behind, a black wash (the slider), a soft light along the\n                // top and a thin highlight just inside the edge (no screen copy, so it costs next to nothing)\n", 'p597 src/dock.rs 1')
    hunk('src/dock.rs', "                    }\n                } else {\n                    // p595: the Control Center's rim\n                    crate::menubar::cc_rim(&p, bar, radius);\n                }\n            }\n            let icon_bottom = bar.bottom() - pad;\n", "                    }\n                } else {\n                    // p595: the Control Center's rim\n                    thin_rims(|| crate::menubar::cc_rim(&p, bar, radius));\n                }\n            }\n            let icon_bottom = bar.bottom() - pad;\n", 'p597 src/dock.rs 2')
    hunk('src/dock.rs', "                let lx = (cx - lw * 0.5).clamp(4.0, (self.win_w - lw - 4.0).max(4.0));\n                let pill = Rect::new(lx, (top - lh - 8.0).max(2.0), lw, lh);\n                p.fill_rounded(pill, lh * 0.5, Color::rgba(0.06, 0.06, 0.08, 0.80));\n                crate::menubar::cc_rim(&p, pill, lh * 0.5);\n                p.text(&text, pill, &st);\n            }\n            if let (Some(mr), Some(m)) = (menu_r, self.dmenu.as_ref()) {\n                // p561: the glass right-click menu, as Apple's: rounded groups of rows on a piece of glass\n                p.set_local(1.0, 0.0, 0.0, 0.0, 0.0);\n                if clear {\n                    crate::menubar::glass_skin(&p, mr, MENU_R);\n                } else {\n                    p.fill_rounded(mr, MENU_R, Color::rgba(0.08, 0.08, 0.10, if self.cfg.glass { 0.62 } else { 0.96 }));\n                    crate::menubar::cc_rim(&p, mr, MENU_R);\n                }\n                let mut y = mr.y + MENU_PAD;\n                for g in &m.groups {\n                    let gh = g.len() as f32 * MENU_ROW + 2.0 * MENU_IN;\n                    let gr = Rect::new(mr.x + MENU_PAD, y, mr.w - 2.0 * MENU_PAD, gh);\n                    p.fill_rounded(gr, MENU_R - MENU_PAD, Color::white(0.07));\n                    crate::menubar::cc_rim(&p, gr, MENU_R - MENU_PAD);\n                    for (k, (cmd, ic, words, red)) in g.iter().enumerate() {\n                        let row = Rect::new(gr.x + 4.0, gr.y + MENU_IN + k as f32 * MENU_ROW, gr.w - 8.0, MENU_ROW);\n                        let col = if *red { Color::rgba(1.0, 0.36, 0.36, 0.96) } else { Color::white(0.94) };\n", "                let lx = (cx - lw * 0.5).clamp(4.0, (self.win_w - lw - 4.0).max(4.0));\n                let pill = Rect::new(lx, (top - lh - 8.0).max(2.0), lw, lh);\n                p.fill_rounded(pill, lh * 0.5, Color::rgba(0.06, 0.06, 0.08, 0.80));\n                thin_rims(|| crate::menubar::cc_rim(&p, pill, lh * 0.5));\n                p.text(&text, pill, &st);\n            }\n            if let (Some(mr), Some(m)) = (menu_r, self.dmenu.as_ref()) {\n                // p561: the glass right-click menu, as Apple's: rounded groups of rows on a piece of glass\n                p.set_local(1.0, 0.0, 0.0, 0.0, 0.0);\n                if clear {\n                    thin_rims(|| crate::menubar::glass_skin(&p, mr, MENU_R));\n                } else {\n                    p.fill_rounded(mr, MENU_R, Color::rgba(0.08, 0.08, 0.10, if self.cfg.glass { 0.62 } else { 0.96 }));\n                    thin_rims(|| crate::menubar::cc_rim(&p, mr, MENU_R));\n                }\n                let mut y = mr.y + MENU_PAD;\n                for g in &m.groups {\n                    let gh = g.len() as f32 * MENU_ROW + 2.0 * MENU_IN;\n                    let gr = Rect::new(mr.x + MENU_PAD, y, mr.w - 2.0 * MENU_PAD, gh);\n                    p.fill_rounded(gr, MENU_R - MENU_PAD, Color::white(0.07));\n                    thin_rims(|| crate::menubar::cc_rim(&p, gr, MENU_R - MENU_PAD));\n                    for (k, (cmd, ic, words, red)) in g.iter().enumerate() {\n                        let row = Rect::new(gr.x + 4.0, gr.y + MENU_IN + k as f32 * MENU_ROW, gr.w - 8.0, MENU_ROW);\n                        let col = if *red { Color::rgba(1.0, 0.36, 0.36, 0.96) } else { Color::white(0.94) };\n", 'p597 src/dock.rs 3')
    hunk('src/dock.rs', "    load_icon(&it, &icons_dir())\n}\n\n/// The white rim of the melted dock as one filled outline: round top corners, straight sides and\n/// concave feet that flare out and end flat on the screen edge (the notch's shape, upside down).\n/// The outline continues below the window, so no line shows along the screen edge.\n", "    load_icon(&it, &icons_dir())\n}\n\n/// p597: the dock's rims a little thinner than the Control Center's: their lines this share as wide, every other value\n/// the same.\nconst DOCK_RIM: f32 = 0.75;\n\n/// p597: draw with the dock's thinner rims, then put the width back as it was.\nfn thin_rims(draw: impl FnOnce()) {\n    let old = crate::menubar::rim_scale();\n    crate::menubar::set_rim_scale(old * DOCK_RIM);\n    draw();\n    crate::menubar::set_rim_scale(old);\n}\n\n/// The white rim of the melted dock as one filled outline: round top corners, straight sides and\n/// concave feet that flare out and end flat on the screen edge (the notch's shape, upside down).\n/// The outline continues below the window, so no line shows along the screen edge.\n", 'p597 src/dock.rs 4')
    hunk('src/launcher/mac27.rs', "    static SP_HIT: std::cell::Cell<(f32, f32, f32, f32)> = const { std::cell::Cell::new((0.0, 0.0, 0.0, 0.0)) };\n}\n\nfn rim_moving() -> f32 {\n    RIM_MOTION.with(|c| c.get().0)\n}\n\n/// Apple's adaptive shadow: a soft shadow just outside the glass (not under it), lighter over a light background.\n/// p553: Apple's launcher shadow (measured in the macOS 27 video): about 0.34 dark right under the glass, fading out over\n/// ~35 px below, ~25 px at the sides and hardly any above. One soft shadow picture (made once), drawn 1.6 times larger,\n", "    static SP_HIT: std::cell::Cell<(f32, f32, f32, f32)> = const { std::cell::Cell::new((0.0, 0.0, 0.0, 0.0)) };\n}\n\n/// Apple's adaptive shadow: a soft shadow just outside the glass (not under it), lighter over a light background.\n/// p553: Apple's launcher shadow (measured in the macOS 27 video): about 0.34 dark right under the glass, fading out over\n/// ~35 px below, ~25 px at the sides and hardly any above. One soft shadow picture (made once), drawn 1.6 times larger,\n", 'p597 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', "        *o = (u, Color::rgba(0.0, 0.0, 0.0, v));\n    }\n    out\n}\n\nfn lit_rim(p: &mut Painter, r: Rect, rad: f32, k: f32) {\n    use std::sync::atomic::Ordering::Relaxed;\n    if k <= 0.01 || r.w < 2.0 || r.h < 2.0 {\n        return;\n    }\n    // (the rim follows the glass: the more it bends, the brighter and wider the light and the further it reaches round\n    // the corners; it lights up while the launcher moves and settles after, as the orb's edge does)\n    let refr = crate::host::bend_level().clamp(0.0, 1.0);\n    let mv = rim_moving();\n    // (bigger glass is thicker: a wider rim; smaller glass a thinner one)\n    let thick = (r.w.min(r.h) / 56.0).clamp(0.75, 1.35);\n    let width = f32::from_bits(EDGE_W.load(Relaxed)) * (0.75 + 0.5 * refr + 0.7 * mv) * thick;\n    let b = f32::from_bits(EDGE_B.load(Relaxed)) * (0.65 + 0.55 * refr + 0.5 * mv);\n    let f = (f32::from_bits(EDGE_F.load(Relaxed)) * (0.8 + 0.5 * refr + 0.4 * mv)).min(0.48);\n    if b <= 0.001 {\n        return;\n    }\n    // light at the top left and the bottom right corners, gone `f` along the diagonal from each\n    let a = |v: f32| Color::rgba(1.0, 1.0, 1.0, (v * b).min(1.0));\n    // (a faint line of light all the way round, brighter at the corners, as in macOS 27)\n    let stops = [\n        (0.0, a(0.66)),\n        (f * 0.385, a(0.30)),\n        (f, a(0.13)),\n        (1.0 - f, a(0.13)),\n        (1.0 - f * 0.385, a(0.28)),\n        (1.0, a(0.58)),\n    ];\n    let rad = rad.min(r.w * 0.5).min(r.h * 0.5);\n    let inset = width * 0.5;\n    let base = p.alpha;\n    p.alpha = base * k.min(1.0);\n    match crate::gfx::pointer().filter(|_| crate::glasscap::light_follow()) {\n        Some((lx, ly)) => {\n            // (bright on the side facing the light, its reflection on the far side fainter, as in Apple's glass)\n            let s: Vec<(f32, Color)> =\n                stops.iter().map(|(t, c)| (*t, if *t > 0.5 { c.alpha(1.0 - 0.9 * (t - 0.5)) } else { *c })).collect();\n            p.stroke_rounded_lit_from(r.inset(inset), (rad - inset).max(0.0), width, &s, lx, ly)\n        }\n        None => p.stroke_rounded_lit(r.inset(inset), (rad - inset).max(0.0), width, &stops),\n    }\n    p.alpha = base;\n}\n\n/// The lower lip of a piece of glass: light gathers along the bottom edge the way it does in a thick lens, with\n", '        *o = (u, Color::rgba(0.0, 0.0, 0.0, v));\n    }\n    out\n}\n\n/// The lower lip of a piece of glass: light gathers along the bottom edge the way it does in a thick lens, with\n', 'p597 src/launcher/mac27.rs 2')
    hunk('src/launcher/mac27.rs', "    /// p573: how loud this speaker usually talks (the orb's own loudness scale) and the last frame's time; kept from\n    /// one time Siri listens to the next.\n    static ORB_GAIN: std::cell::Cell<[f32; 2]> = const { std::cell::Cell::new([1.15, -1.0]) };\n    /// The orb's picture, kept from frame to frame so it is not made again each time.\n    static ORB_PX: std::cell::RefCell<Vec<u32>> = const { std::cell::RefCell::new(Vec::new()) };\n}\n", "    /// p573: how loud this speaker usually talks (the orb's own loudness scale) and the last frame's time; kept from\n    /// one time Siri listens to the next.\n    static ORB_GAIN: std::cell::Cell<[f32; 2]> = const { std::cell::Cell::new([1.15, -1.0]) };\n    /// p597: how fast this speaker talks: whether the loudness is going up, how high (or low) it got, when the last beat\n    /// was, the beats a second, how calm the light is for that (eased), the usual loudness while talking and the last\n    /// frame's time; kept from one time Siri listens to the next.\n    static ORB_PACE: std::cell::Cell<[f32; 7]> = const { std::cell::Cell::new([1.0, 0.0, -1.0, 4.0, 1.0, 1.15, -1.0]) };\n    /// The orb's picture, kept from frame to frame so it is not made again each time.\n    static ORB_PX: std::cell::RefCell<Vec<u32>> = const { std::cell::RefCell::new(Vec::new()) };\n}\n", 'p597 src/launcher/mac27.rs 3')
    hunk('src/launcher/mac27.rs', '            }\n        })\n    });\n    // p572: what the voice sounds like, eased; the orb is sure of it once the voice is clearly heard, and lets go after\n    // a moment of quiet\n    let voice = ORB_VOICE.with(|o| {\n', "            }\n        })\n    });\n    // p597: how fast this person is talking: the beats in the loudness, about one a syllable (a normal pace is about four\n    // a second). Slower talk calms the light: it rolls slower, swells less and is less restless; at a normal pace or\n    // faster nothing changes. (1: as always; down to 0.35 for very slow talk.)\n    let [pace, usual_lvl] = ORB_PACE.with(|o| {\n        let [mut rising, mut ext, mut beat, mut rate, mut pace, mut mean, last] = o.get();\n        let dt = if last < 0.0 { 0.0 } else { (t - last).clamp(0.0, 0.1) };\n        if beat > t {\n            // (the launcher's clock started again)\n            beat = -1.0;\n        }\n        if let Some(v) = heard {\n            if rising > 0.5 {\n                ext = ext.max(v);\n                if v < ext - PACE_TURN {\n                    // the loudness turned back down: a beat, if it was clearly talking\n                    if ext > 0.75 {\n                        let gap = if beat >= 0.0 { t - beat } else { 99.0 };\n                        if (0.12..=1.0).contains(&gap) {\n                            rate += (1.0 / gap - rate) * 0.22;\n                        }\n                        beat = t;\n                    }\n                    rising = 0.0;\n                    ext = v;\n                }\n            } else {\n                ext = ext.min(v);\n                if v > ext + PACE_TURN {\n                    rising = 1.0;\n                    ext = v;\n                }\n            }\n            // (a long drawn-out sound with no beat in it slows the count; a pause in the talk does not)\n            if beat >= 0.0 && v > 0.6 {\n                let gap = t - beat;\n                if gap > 1.0 / rate.max(0.5) {\n                    rate += (1.0 / gap - rate) * (1.0 - (-dt * 1.2).exp());\n                }\n            }\n            rate = rate.clamp(0.8, 8.0);\n            if v > 0.4 {\n                mean += (v - mean) * (1.0 - (-dt * 0.8).exp());\n            }\n        }\n        let want = if heard.is_some() {\n            let x = ((rate - 1.6) / 1.8).clamp(0.0, 1.0);\n            0.35 + 0.65 * x * x * (3.0 - 2.0 * x)\n        } else {\n            1.0\n        };\n        pace += (want - pace) * (1.0 - (-dt * 1.0).exp());\n        o.set([rising, ext, beat, rate, pace, mean, t]);\n        [pace, mean]\n    });\n    // (how quickly the light follows the voice: a little slower for slow talk)\n    let follow = 0.4 + 0.6 * pace;\n    // p572: what the voice sounds like, eased; the orb is sure of it once the voice is clearly heard, and lets go after\n    // a moment of quiet\n    let voice = ORB_VOICE.with(|o| {\n", 'p597 src/launcher/mac27.rs 4')
    hunk('src/launcher/mac27.rs', '        let ease = |rate: f32| 1.0 - (-dt * rate).exp();\n        let sure = match (heard, tone) {\n            (Some(v), Some([b, tr, pi])) => {\n                bass += (b.clamp(0.0, 1.0) - bass) * ease(8.0);\n                treb += (tr.clamp(0.0, 1.0) - treb) * ease(8.0);\n                if pi >= 0.0 {\n                    // (partly how high the voice is, partly how high it is for this speaker)\n                    usual += (pi - usual) * ease(0.25);\n                    let own = (0.5 + 1.5 * (pi - usual)).clamp(0.0, 1.0);\n                    pitch += (0.6 * pi + 0.4 * own - pitch) * ease(5.0);\n                }\n                if v > 0.6 {\n                    quiet = 0.0;\n', '        let ease = |rate: f32| 1.0 - (-dt * rate).exp();\n        let sure = match (heard, tone) {\n            (Some(v), Some([b, tr, pi])) => {\n                bass += (b.clamp(0.0, 1.0) - bass) * ease(8.0 * follow);\n                treb += (tr.clamp(0.0, 1.0) - treb) * ease(8.0 * follow);\n                if pi >= 0.0 {\n                    // (partly how high the voice is, partly how high it is for this speaker)\n                    usual += (pi - usual) * ease(0.25);\n                    let own = (0.5 + 1.5 * (pi - usual)).clamp(0.0, 1.0);\n                    pitch += (0.6 * pi + 0.4 * own - pitch) * ease(5.0 * follow);\n                }\n                if v > 0.6 {\n                    quiet = 0.0;\n', 'p597 src/launcher/mac27.rs 5')
    hunk('src/launcher/mac27.rs', '        let (target, lively, rate) = match heard {\n            Some(v) => {\n                // how much the voice just changed: a lively voice makes the light restless\n                let jump = ((v - prev).abs() * 3.0).min(1.0);\n                prev = v;\n                (v.max(0.08), jump, if v > lvl { 13.0 } else { 8.0 })\n            }\n            None if live >= 0.5 => (\n                // listening, but the loudness is not known: it moves the way talking does, on its own\n', '        let (target, lively, rate) = match heard {\n            Some(v) => {\n                // how much the voice just changed: a lively voice makes the light restless\n                // (p597: slow talk: less restless, its swells a little smaller and gentler)\n                let jump = ((v - prev).abs() * 3.0).min(1.0) * pace;\n                prev = v;\n                let talk = ((v - 0.25) / 0.45).clamp(0.0, 1.0);\n                let v = v + (usual_lvl - v) * 0.6 * (1.0 - pace) * talk * talk * (3.0 - 2.0 * talk);\n                (v.max(0.08), jump, (if v > lvl { 13.0 } else { 8.0 }) * follow)\n            }\n            None if live >= 0.5 => (\n                // listening, but the loudness is not known: it moves the way talking does, on its own\n', 'p597 src/launcher/mac27.rs 6')
    hunk('src/launcher/mac27.rs', '        let lv = lvl.min(2.2) / 1.6;\n        // (p572: a higher voice or more treble a little faster, a deeper one slower)\n        let sound = voice[3] * (0.6 * voice[2] + 0.5 * voice[1] - 0.6 * voice[0]);\n        ph += dt * (2.9 + 1.9 * lv.min(1.0) + 0.8 * ((lv - 1.0) / 0.375).clamp(0.0, 1.0) + exc + sound);\n        if ph > 2000.0 {\n            // a whole number of turns for every wave, so nothing jumps\n            ph -= 200.0 * std::f32::consts::PI;\n', '        let lv = lvl.min(2.2) / 1.6;\n        // (p572: a higher voice or more treble a little faster, a deeper one slower)\n        let sound = voice[3] * (0.6 * voice[2] + 0.5 * voice[1] - 0.6 * voice[0]);\n        // (p597: what talking adds to the speed, less for slow talk)\n        let talking = 1.9 * lv.min(1.0) + 0.8 * ((lv - 1.0) / 0.375).clamp(0.0, 1.0) + exc + sound;\n        ph += dt * (2.9 + talking * (0.3 + 0.7 * pace));\n        if ph > 2000.0 {\n            // a whole number of turns for every wave, so nothing jumps\n            ph -= 200.0 * std::f32::consts::PI;\n', 'p597 src/launcher/mac27.rs 7')
    hunk('src/launcher/mac27.rs', "    /// p570: when the ball finished turning round (seconds on the launcher's clock; below 0: not yet)\n    static ORB_LIT: std::cell::Cell<f32> = const { std::cell::Cell::new(-1.0) };\n}\n\n/// The orb's picture is at most this many pixels across (it is soft, so the graphics card can stretch it).\nconst ORB_MAX: usize = 176;\n", "    /// p570: when the ball finished turning round (seconds on the launcher's clock; below 0: not yet)\n    static ORB_LIT: std::cell::Cell<f32> = const { std::cell::Cell::new(-1.0) };\n}\n\n/// p597: how far the loudness has to turn back for a beat of talking to count (about 3 dB).\nconst PACE_TURN: f32 = 0.2;\n\n/// The orb's picture is at most this many pixels across (it is soft, so the graphics card can stretch it).\nconst ORB_MAX: usize = 176;\n", 'p597 src/launcher/mac27.rs 8')
    hunk('src/launcher/mac27.rs', "    if lk > 0.01 {\n        p.fill_circle(cx, cy, rad, Color::white(0.05 * lk));\n    }\n    // its rim: p595, the Control Center's (the same whether it is a lens or not)\n    crate::menubar::cc_rim(p, r, rad);\n}\n\n/// p561: Siri's card: a round button of dark glass over the card itself (it blurs the card, not the screen, so on\n", "    if lk > 0.01 {\n        p.fill_circle(cx, cy, rad, Color::white(0.05 * lk));\n    }\n    // (its rim: p597, none: the launcher has no rims)\n}\n\n/// p561: Siri's card: a round button of dark glass over the card itself (it blurs the card, not the screen, so on\n", 'p597 src/launcher/mac27.rs 9')
    hunk('src/launcher/mac27.rs', '            }\n            // (p554: no bright rim on the bar and the results, as in macOS 27)\n            // p595: the thin line Windows draws under the glass, as the Control Center has it\n            self.host.set_no_rim(false);\n            self.host.set_glass_styles(&styles);\n            crate::glasscap::set_probe(self.hwnd.0 as isize);\n            self.host.set_glass(&glass);\n', "            }\n            // (p554: no bright rim on the bar and the results, as in macOS 27)\n            // p595: the thin line Windows draws under the glass, as the Control Center has it\n            // p597: no rims on the launcher (not even Windows' hairline round its glass)\n            self.host.set_no_rim(true);\n            self.host.set_glass_styles(&styles);\n            crate::glasscap::set_probe(self.hwnd.0 as isize);\n            self.host.set_glass(&glass);\n", 'p597 src/launcher/mac27.rs 10')
    hunk('src/launcher/mac27.rs', "                    );\n                }\n                // p595: the Control Center's rim round the results\n                crate::menubar::cc_rim(&p, pr, pan_r);\n                p.push_clip(pr);\n                let head = match panel {\n                    Panel::Cats => CAT_HEAD,\n", "                    );\n                }\n                // p595: the Control Center's rim round the results\n                // p597: the launcher has no rims, only one along the bottom edge of the results, half as thick as the\n                // Control Center's\n                crate::menubar::cc_rim_bottom(&p, pr, pan_r);\n                p.push_clip(pr);\n                let head = match panel {\n                    Panel::Cats => CAT_HEAD,\n", 'p597 src/launcher/mac27.rs 11')
    hunk('src/launcher/mac27.rs', '                                let r = Rect::new(cx0, pr.y + 12.0, w, 24.0);\n                                let on = k == cat;\n                                p.fill_rounded(r, 12.0, if on { Color::white(0.22) } else { Color::white(0.08) });\n                                rim(&mut p, r, 12.0, 1.0);\n                                p.text(label, r, &st.clone().center());\n                                chips.push((r, k));\n                                cx0 = r.right() + 6.0;\n', '                                let r = Rect::new(cx0, pr.y + 12.0, w, 24.0);\n                                let on = k == cat;\n                                p.fill_rounded(r, 12.0, if on { Color::white(0.22) } else { Color::white(0.08) });\n                                p.text(label, r, &st.clone().center());\n                                chips.push((r, k));\n                                cx0 = r.right() + 6.0;\n', 'p597 src/launcher/mac27.rs 12')
    hunk('src/launcher/mac27.rs', "            // (p554: no edge round the bar, as in macOS 27)\n            // (no light line under the glass: its edge stays clean)\n            // p595: the Control Center's rim round the bar and Siri's card (fading out as it turns into the orb)\n            if orb_raw < 0.99 {\n                let a0 = p.alpha;\n                p.alpha = a0 * (1.0 - orb_raw);\n                crate::menubar::cc_rim(&p, shape, shape_r);\n                p.alpha = a0;\n            }\n\n", "            // (p554: no edge round the bar, as in macOS 27)\n            // (no light line under the glass: its edge stays clean)\n            // p595: the Control Center's rim round the bar and Siri's card (fading out as it turns into the orb)\n            // p597: no rims on the launcher, only one along the bottom edge of the bar, half as thick as the Control\n            // Center's\n            if orb_raw < 0.99 {\n                let a0 = p.alpha;\n                p.alpha = a0 * (1.0 - orb_raw);\n                crate::menubar::cc_rim_bottom(&p, shape, shape_r);\n                p.alpha = a0;\n            }\n\n", 'p597 src/launcher/mac27.rs 13')
    hunk('src/launcher/mac27.rs', "                    let g = grow(c, 0.94 + 0.06 * pop(self.sp.ck));\n                    p.fill_rounded(g, 15.0, Color::rgba(0.10, 0.10, 0.11, 0.85 - 0.55 * lk));\n                    if lk > 0.01 {\n                        lit_rim(&mut p, g, 15.0, lk);\n                    }\n                    // p594: a real rim, as the Control Center's glass has (a band of light along the top and the\n                    // bottom, a dark line down the ends, a breath of shadow outside), where it had only a hairline\n                    // (p595: the Control Center's own rim, full width as it draws it)\n                    crate::menubar::cc_rim(&p, g, 15.0 * g.h / c.h);\n                    let sw = (self.sp.chip_at.elapsed().as_secs_f32() / 0.26).clamp(0.0, 1.0);\n                    let ic = 18.0;\n                    let slot = |i: usize| c.x + 9.0 + ic * 0.5 + i as f32 * ic * 0.62;\n", "                    let g = grow(c, 0.94 + 0.06 * pop(self.sp.ck));\n                    p.fill_rounded(g, 15.0, Color::rgba(0.10, 0.10, 0.11, 0.85 - 0.55 * lk));\n                    if lk > 0.01 {\n                        let _ = lk; // (p597: no rim: the launcher has none)\n                    }\n                    // p594: a real rim, as the Control Center's glass has (a band of light along the top and the\n                    // bottom, a dark line down the ends, a breath of shadow outside), where it had only a hairline\n                    // (p595: the Control Center's own rim, full width as it draws it)\n                    // (p597: no rim: the launcher has none)\n                    let sw = (self.sp.chip_at.elapsed().as_secs_f32() / 0.26).clamp(0.0, 1.0);\n                    let ic = 18.0;\n                    let slot = |i: usize| c.x + 9.0 + ic * 0.5 + i as f32 * ic * 0.62;\n", 'p597 src/launcher/mac27.rs 14')
    hunk('src/launcher/mac27.rs', '                for (name, thumb) in &chips {\n                    let chip = Rect::new(x, row_y, cw, 40.0);\n                    p.fill_rounded(chip, 20.0, Color::rgba(0.04, 0.04, 0.05, 0.94));\n                    lit(&mut p, chip, 20.0, 1.4);\n                    let tr = Rect::new(chip.x + 4.0, chip.y + 4.0, 32.0, 32.0);\n                    match thumb {\n                        Some(img) => {\n                            p.image(img, tr, 16.0, 1.0);\n                            lit(&mut p, tr, 16.0, 1.0);\n                        }\n                        None => {\n                            p.fill_circle(tr.cx(), tr.cy(), 16.0, Color::white(0.12));\n', '                for (name, thumb) in &chips {\n                    let chip = Rect::new(x, row_y, cw, 40.0);\n                    p.fill_rounded(chip, 20.0, Color::rgba(0.04, 0.04, 0.05, 0.94));\n                    let tr = Rect::new(chip.x + 4.0, chip.y + 4.0, 32.0, 32.0);\n                    match thumb {\n                        Some(img) => {\n                            p.image(img, tr, 16.0, 1.0);\n                        }\n                        None => {\n                            p.fill_circle(tr.cx(), tr.cy(), 16.0, Color::white(0.12));\n', 'p597 src/launcher/mac27.rs 15')
    hunk('src/launcher/mac27.rs', '                if chips.len() < 6 {\n                    let add = Rect::new(x, row_y, 40.0, 40.0);\n                    p.fill_circle(add.cx(), add.cy(), 20.0, Color::rgba(0.04, 0.04, 0.05, 0.94));\n                    lit(&mut p, add, 20.0, 1.4);\n                    kglyph(&mut p, KG::Plus, add.cx(), add.cy(), 7.5, Color::white(0.9), Color::white(0.0));\n                    add_hit = add;\n                }\n', '                if chips.len() < 6 {\n                    let add = Rect::new(x, row_y, 40.0, 40.0);\n                    p.fill_circle(add.cx(), add.cy(), 20.0, Color::rgba(0.04, 0.04, 0.05, 0.94));\n                    kglyph(&mut p, KG::Plus, add.cx(), add.cy(), 7.5, Color::white(0.9), Color::white(0.0));\n                    add_hit = add;\n                }\n', 'p597 src/launcher/mac27.rs 16')
    hunk('src/launcher/mac27.rs', '                        p.fill_circle(bx, by, d * 0.5 + 6.0, Color::white(0.05));\n                    }\n                    p.fill_circle(bx, by, d * 0.5, fill);\n                    lit(&mut p, br, d * 0.5, if on { 1.8 } else { 1.3 });\n                    kglyph(&mut p, *glyph, bx, by, d * 0.20, Color::white(if on { 0.98 } else { 0.86 }), fill);\n                    if i < 9 {\n                        p.text(\n', '                        p.fill_circle(bx, by, d * 0.5 + 6.0, Color::white(0.05));\n                    }\n                    p.fill_circle(bx, by, d * 0.5, fill);\n                    kglyph(&mut p, *glyph, bx, by, d * 0.20, Color::white(if on { 0.98 } else { 0.86 }), fill);\n                    if i < 9 {\n                        p.text(\n', 'p597 src/launcher/mac27.rs 17')
    hunk('src/launcher/mac27.rs', '                let (tw, _) = p.measure(label, &st);\n                let cap = Rect::centered(cx, yc + 68.0, tw + 40.0, 28.0);\n                p.fill_rounded(cap, 14.0, Color::rgba(0.04, 0.04, 0.05, 0.94));\n                lit(&mut p, cap, 14.0, 1.2);\n                p.text(label, cap, &st);\n                p.alpha = base;\n            }\n', '                let (tw, _) = p.measure(label, &st);\n                let cap = Rect::centered(cx, yc + 68.0, tw + 40.0, 28.0);\n                p.fill_rounded(cap, 14.0, Color::rgba(0.04, 0.04, 0.05, 0.94));\n                p.text(label, cap, &st);\n                p.alpha = base;\n            }\n', 'p597 src/launcher/mac27.rs 18')
    hunk('src/menubar.rs', "    }\n    // (the light comes straight from above, so the gradients run from the top edge to the bottom edge)\n    let (lx, ly) = (r.cx(), r.y - 100_000.0);\n    p.stroke_rounded_lit_from(r.inset(1.0), (rad - 1.0).max(0.0), 2.0, &THICK_SIDE, lx, ly);\n    let half: Vec<(f32, Color)> = THICK_TOPBOT.iter().map(|(t, c)| (*t, c.alpha(0.45))).collect();\n    p.stroke_rounded_lit_from(r.inset(1.9), (rad - 1.9).max(0.0), 1.0, &half, lx, ly);\n    p.stroke_rounded_lit_from(r.inset(0.75), (rad - 0.75).max(0.0), 1.5, &THICK_TOPBOT, lx, ly);\n}\n\n/// p595: the Control Center's own rim, for every piece of glass in the app. It is the very code the Control Center's\n", "    }\n    // (the light comes straight from above, so the gradients run from the top edge to the bottom edge)\n    let (lx, ly) = (r.cx(), r.y - 100_000.0);\n    // p597: the whole band of lines `k` as wide (the dock's a little thinner): each line's width and its place from the\n    // edge shrink together, so the lines still touch and no gap opens between them (1: exactly as always)\n    let k = rim_scale();\n    p.stroke_rounded_lit_from(r.inset(k), (rad - k).max(0.0), 2.0 * k, &THICK_SIDE, lx, ly);\n    thick_light(p, r, rad, k);\n}\n\n/// p597: the band of light along the top and the bottom edge of `thick_edge`, its two lines touching, `k` as wide.\nfn thick_light(p: &Painter, r: Rect, rad: f32, k: f32) {\n    let (lx, ly) = (r.cx(), r.y - 100_000.0);\n    let half: Vec<(f32, Color)> = THICK_TOPBOT.iter().map(|(t, c)| (*t, c.alpha(0.45))).collect();\n    p.stroke_rounded_lit_from(r.inset(1.9 * k), (rad - 1.9 * k).max(0.0), k, &half, lx, ly);\n    p.stroke_rounded_lit_from(r.inset(0.75 * k), (rad - 0.75 * k).max(0.0), 1.5 * k, &THICK_TOPBOT, lx, ly);\n}\n\nthread_local! {\n    /// p597: how wide the Control Center's rim is drawn now, as a share of its own width (1: as it is).\n    static RIM_SCALE: std::cell::Cell<f32> = const { std::cell::Cell::new(1.0) };\n}\n\n/// p597: the Control Center's rim drawn from now on `k` as wide, all its lines in step (1: as it always was).\npub(crate) fn set_rim_scale(k: f32) {\n    RIM_SCALE.with(|c| c.set(if k.is_finite() { k.clamp(0.1, 1.0) } else { 1.0 }));\n}\n\n/// p597: how wide the Control Center's rim is drawn now (see `set_rim_scale`).\npub(crate) fn rim_scale() -> f32 {\n    RIM_SCALE.with(|c| c.get())\n}\n\n/// p595: the Control Center's own rim, for every piece of glass in the app. It is the very code the Control Center's\n", 'p597 src/menubar.rs 1')
    hunk('src/menubar.rs', '        p.stroke_rounded(r.inset(0.5), (rad - 0.5).max(0.0), 1.0, Color::white(0.07));\n    }\n    crate::gfx::set_rim_squeeze(old);\n    crate::gfx::set_full_rims(was);\n}\n\n', "        p.stroke_rounded(r.inset(0.5), (rad - 0.5).max(0.0), 1.0, Color::white(0.07));\n    }\n    crate::gfx::set_rim_squeeze(old);\n    crate::gfx::set_full_rims(was);\n}\n\n/// p597: only the bottom edge of the Control Center's rim, half as thick, every other value the same (the launcher's\n/// bar and its results): the band of light along the bottom edge of `thick_edge`, both of its lines, the whole band\n/// half as wide so the two lines still touch (no gap between them), fading out up the sides just before the corners as\n/// every rim outside the Control Center does (p596). The rest of that rim (its light along the top, the dark line down\n/// the sides, the breath of shadow round it) is left off, as it runs all the way round.\npub(crate) fn cc_rim_bottom(p: &Painter, r: Rect, rad: f32) {\n    if r.w <= 1.0 || r.h <= 1.0 {\n        return;\n    }\n    // (drawn at the Control Center's own width, then the whole band halved, its lines in step)\n    let was = crate::gfx::full_rims();\n    crate::gfx::set_full_rims(true);\n    let old_k = rim_scale();\n    set_rim_scale(old_k * 0.5);\n    let old = crate::gfx::rim_squeeze();\n    crate::gfx::set_rim_squeeze((CORNER_REACH * rad.min(r.w * 0.5).min(r.h * 0.5) / (0.2 * r.h).max(0.01)).min(1.0));\n    // (the lower half: the light is gone well before the middle of the sides, so nothing is cut off)\n    p.push_clip(Rect::new(r.x - 4.0, r.cy(), r.w + 8.0, r.h * 0.5 + 6.0));\n    if thick_glass() {\n        thick_light(p, r, rad, rim_scale());\n    } else {\n        // (the thick look off: the clear glass's thin dim edge, half as wide, along the bottom)\n        p.stroke_rounded(r.inset(0.25), (rad - 0.25).max(0.0), 0.5, Color::white(0.07));\n    }\n    p.pop_clip();\n    crate::gfx::set_rim_squeeze(old);\n    set_rim_scale(old_k);\n    crate::gfx::set_full_rims(was);\n}\n\n", 'p597 src/menubar.rs 2')

group("597", p597_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p597 could not apply:", n)
    print("!! Nothing was changed (597 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p597 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.597"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p597_notes.md <<'NOTES'
# Dynamic Notch 3.0.597

- The launcher has no rims now, except one thin line of light along the bottom edge of the search bar and one along the
  bottom edge of the results. Each is Control Center's rim at half thickness, with every other value the same. The whole
  band was halved, not each line in place, so its two lines still touch and there's no dark gap between them.
- The launcher's other rims are gone: the Show Results button, the category chips, the round copy buttons, the file
  chips over the bar, the Ctrl+K beads and Windows' own hairline round the launcher. Quick Look, the Siri conversation
  and Siri's "allow this command?" box keep theirs.
- The dock's rims are a little thinner: 3/4 as wide, every line shrunk in step so they still touch. Brightness is the same.
- The Siri orb moves less when you talk slowly. It counts the beats in your voice (about one per syllable). At a normal
  pace or faster it moves exactly as before; slower talk makes the light roll slower, swell less and be less restless,
  calmer the slower you talk. It learns your pace in about a second and a half and remembers it.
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
{ echo "Update $V"; echo; cat /tmp/p597_notes.md; } > /tmp/p597_msg.txt
git commit -q -F /tmp/p597_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p597_rel && mkdir -p /tmp/p597_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p597_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p597_rel/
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
  gh release upload "v$V" /tmp/p597_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p597_notes.md && REL=1
else
  gh release create "v$V" /tmp/p597_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p597_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 597 built"
EOF
