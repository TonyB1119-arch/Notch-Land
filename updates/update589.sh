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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up"; do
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
rm -rf /tmp/p589_bak && mkdir -p /tmp/p589_bak
cp -r src /tmp/p589_bak/src
cp Cargo.toml /tmp/p589_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p589_bak/Cargo.lock
restore() {
  [ -d /tmp/p589_bak/src ] && rm -rf src && cp -r /tmp/p589_bak/src src
  cp /tmp/p589_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p589_bak/Cargo.lock ] && cp /tmp/p589_bak/Cargo.lock Cargo.lock
  echo "!! update 589 was undone, your files are as they were"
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
    # (already in: this part of 589 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS588 = "p588: the rim light" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS588 = False
if not HAS588:
    print("!! Update 588 isn't in your files yet. Run the 588 block first, then this one.")
    sys.exit(1)

# ====================== update 589 ======================
def p589_all():
    hunk('src/launcher/mac27.rs', "    // p567: lit a little while the pointer is on it (the Siri panel's buttons; eased in and out)\n    let hk = lhov(p, Rect::centered(cx, cy, rad * 2.0, rad * 2.0));\n    // (p588: 34 of 255 over the card's black, as Apple's)\n    p.fill_circle(cx, cy, rad, Color::white(0.125 + 0.07 * hk));\n    dome(p, cx, cy, rad, 1.0);\n    glass_shadow(p, cx, cy, rad, 0.16);\n}", "    // p567: lit a little while the pointer is on it (the Siri panel's buttons; eased in and out)\n    let hk = lhov(p, Rect::centered(cx, cy, rad * 2.0, rad * 2.0));\n    // (p588: 34 of 255 over the card's black, as Apple's)\n    p.fill_circle(cx, cy, rad, Color::white(0.13 + 0.07 * hk));\n    dome(p, cx, cy, rad, 1.0);\n    glass_shadow(p, cx, cy, rad, 0.16);\n}", 'p589 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', "    }\n    let base = p.alpha;\n    p.alpha = base * k.min(1.0);\n    if let Some(g) = p.path(|b| {\n        b.circle(cx, cy, rad, true);\n        b.circle(cx, cy, (rad - 1.0).max(0.5), false);\n    }) {\n        let stops: &[(f32, Color)] = if light {\n            &[(0.0, Color::black(0.05)), (0.5, Color::black(0.065)), (1.0, Color::black(0.10))]\n        } else {\n            // p588: as Apple's measure (macOS 27's Siri panel, its close, expand, speaker and keyboard buttons): about\n            // a quarter white right at the top and the bottom, a tenth a twelfth of the way round, and nothing at the sides\n            &[\n                (0.0, Color::white(0.27)),\n                (0.067, Color::white(0.11)),\n                (0.25, Color::white(0.02)),\n                (0.5, Color::white(0.0)),\n                (0.75, Color::white(0.025)),\n                (0.933, Color::white(0.12)),\n                (1.0, Color::white(0.28)),\n            ]\n        };\n        p.fill_geometry_vgrad(&g, cy - rad, cy + rad, stops);\n    }\n    // p588: the rim light: a faint glow just inside the rim at the top and the bottom, as Apple's (dark buttons only)\n    if !light && rad >= 8.0 {\n        if let Some(g) = p.path(|b| {\n            b.circle(cx, cy, rad - 0.8, true);\n            b.circle(cx, cy, (rad - 0.8 - rad * 0.22).max(1.0), false);\n        }) {\n            p.fill_geometry_vgrad(\n                &g,\n                cy - rad,\n                cy + rad,\n                &[\n                    (0.0, Color::white(0.055)),\n                    (0.12, Color::white(0.025)),\n                    (0.3, Color::white(0.0)),\n                    (0.7, Color::white(0.0)),\n                    (0.88, Color::white(0.03)),\n                    (1.0, Color::white(0.06)),\n                ],\n            );\n        }\n    }\n    p.alpha = base;\n}", "    }\n    let base = p.alpha;\n    p.alpha = base * k.min(1.0);\n    let ring = |p: &mut Painter, r0: f32, r1: f32| {\n        p.path(|b| {\n            b.circle(cx, cy, r0, true);\n            b.circle(cx, cy, r1.max(0.5), false);\n        })\n    };\n    if light {\n        if let Some(g) = ring(p, rad, rad - 1.0) {\n            p.fill_geometry_vgrad(\n                &g,\n                cy - rad,\n                cy + rad,\n                &[(0.0, Color::black(0.05)), (0.5, Color::black(0.065)), (1.0, Color::black(0.10))],\n            );\n        }\n        p.alpha = base;\n        return;\n    }\n    // (p588: the rim light, redone in 589)\n    // p589: as Apple's, measured close up (macOS 27's Siri panel buttons, pixel by pixel round the edge): the sides\n    // darken softly into the edge (the dome turning away), a soft glow lies just inside the rim (stronger at the\n    // bottom), and a crisp line of light about a point wide runs over the top and the bottom, gone at the sides\n    if let Some(g) = ring(p, rad, rad - 2.5) {\n        p.fill_geometry_hgrad(\n            &g,\n            cx - rad,\n            cx + rad,\n            &[\n                (0.0, Color::black(0.16)),\n                (0.1, Color::black(0.04)),\n                (0.2, Color::black(0.0)),\n                (0.8, Color::black(0.0)),\n                (0.9, Color::black(0.04)),\n                (1.0, Color::black(0.16)),\n            ],\n        );\n    }\n    let glow = |a: f32| -> [(f32, Color); 6] {\n        [\n            (0.0, Color::white(0.06 * a)),\n            (0.1, Color::white(0.035 * a)),\n            (0.25, Color::white(0.0)),\n            (0.75, Color::white(0.0)),\n            (0.9, Color::white(0.055 * a)),\n            (1.0, Color::white(0.09 * a)),\n        ]\n    };\n    if rad >= 8.0 {\n        if let Some(g) = ring(p, rad - 1.2, rad - 2.4) {\n            p.fill_geometry_vgrad(&g, cy - rad, cy + rad, &glow(1.0));\n        }\n        if let Some(g) = ring(p, rad - 2.4, rad - 4.2) {\n            p.fill_geometry_vgrad(&g, cy - rad, cy + rad, &glow(0.45));\n        }\n    }\n    if let Some(g) = ring(p, rad, rad - 1.2) {\n        p.fill_geometry_vgrad(\n            &g,\n            cy - rad,\n            cy + rad,\n            &[\n                (0.0, Color::white(0.27)),\n                (0.03, Color::white(0.24)),\n                (0.067, Color::white(0.11)),\n                (0.12, Color::white(0.06)),\n                (0.25, Color::white(0.015)),\n                (0.5, Color::white(0.0)),\n                (0.75, Color::white(0.02)),\n                (0.88, Color::white(0.07)),\n                (0.933, Color::white(0.13)),\n                (0.97, Color::white(0.25)),\n                (1.0, Color::white(0.27)),\n            ],\n        );\n    }\n    p.alpha = base;\n}", 'p589 src/launcher/mac27.rs 2')
    hunk('src/launcher/mac27.rs', '    for (i, f) in [0.5f32, 0.34, 0.17].iter().enumerate() {\n        let y = cy + (i as f32 - 1.0) * gap;\n        p.line(cx - s * f, y, cx + s * f, y, w, c);\n    }\n}\n', '    for (i, f) in [0.5f32, 0.34, 0.17].iter().enumerate() {\n        let y = cy + (i as f32 - 1.0) * gap;\n        p.line(cx - s * f, y, cx + s * f, y, w, c);\n    }\n}\n\n/// p589: square.grid.2x2: four rounded squares (the squircle cards).\npub(super) fn sf_grid(p: &mut Painter, cx: f32, cy: f32, s: f32, c: Color) {\n    let w = (s * 0.085).clamp(1.2, 1.8);\n    let q = s * 0.40;\n    let g = s * 0.12;\n    for (dx, dy) in [(-1.0f32, -1.0f32), (1.0, -1.0), (-1.0, 1.0), (1.0, 1.0)] {\n        let r = Rect::new(cx + dx * (g * 0.5 + q * 0.5) - q * 0.5, cy + dy * (g * 0.5 + q * 0.5) - q * 0.5, q, q);\n        p.stroke_rounded(r, q * 0.3, w, c);\n    }\n}\n\n/// p589: list.bullet: three rows, a dot and a line each (the rows).\npub(super) fn sf_list_rows(p: &mut Painter, cx: f32, cy: f32, s: f32, c: Color) {\n    let w = (s * 0.085).clamp(1.2, 1.8);\n    for i in 0..3 {\n        let y = cy + (i as f32 - 1.0) * s * 0.30;\n        p.fill_circle(cx - s * 0.40, y, w * 0.95, c);\n        p.line(cx - s * 0.20, y, cx + s * 0.48, y, w, c);\n    }\n}\n', 'p589 src/launcher/mac27.rs 3')
    hunk('src/launcher/siri.rs', "    side_search: Option<Rect>,\n    /// p563: the side list's button (puts it away, or brings it back).\n    side_toggle: Option<Rect>,\n    /// p566: the yellow and green window lights (the red one is `close`).\n    min: Option<Rect>,\n    zoom: Option<Rect>,", "    side_search: Option<Rect>,\n    /// p563: the side list's button (puts it away, or brings it back).\n    side_toggle: Option<Rect>,\n    /// p589: rows or squircle cards.\n    side_mode: Option<Rect>,\n    /// p566: the yellow and green window lights (the red one is `close`).\n    min: Option<Rect>,\n    zoom: Option<Rect>,", 'p589 src/launcher/siri.rs 1')
    hunk('src/launcher/siri.rs', "    static KEPT: RefCell<(u64, Vec<(String, String)>)> = const { RefCell::new((0, Vec::new())) };\n    /// p563: the side list's width and whether it was put away (kept while the app runs).\n    static SIDE_PREF: std::cell::Cell<(f32, bool)> = const { std::cell::Cell::new((SIDE_W, false)) };\n    /// p576: the size the window was last given by its edges (dips; kept while the app runs)\n    static SIZE_PREF: std::cell::Cell<Option<(f32, f32)>> = const { std::cell::Cell::new(None) };\n}", "    static KEPT: RefCell<(u64, Vec<(String, String)>)> = const { RefCell::new((0, Vec::new())) };\n    /// p563: the side list's width and whether it was put away (kept while the app runs).\n    static SIDE_PREF: std::cell::Cell<(f32, bool)> = const { std::cell::Cell::new((SIDE_W, false)) };\n    /// p589: the side list shows its chats as squircle cards (else as rows, as Apple's).\n    static SIDE_CARDS: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };\n    /// p576: the size the window was last given by its edges (dips; kept while the app runs)\n    static SIZE_PREF: std::cell::Cell<Option<(f32, f32)>> = const { std::cell::Cell::new(None) };\n}", 'p589 src/launcher/siri.rs 2')
    hunk('src/launcher/siri.rs', '                    self.hot.compose,\n                    self.hot.side_search,\n                    self.hot.side_toggle,\n                    self.hot.min,\n                    self.hot.zoom,\n                ]', '                    self.hot.compose,\n                    self.hot.side_search,\n                    self.hot.side_toggle,\n                    self.hot.side_mode,\n                    self.hot.min,\n                    self.hot.zoom,\n                ]', 'p589 src/launcher/siri.rs 3')
    hunk('src/launcher/siri.rs', '                    return (Some(LRESULT(0)), false);\n                }\n                // p563: the side list\'s button puts it away, or brings it back (from where it peeks in, if it does)\n                if self.split && self.hot.side_toggle.is_some_and(|r| r.contains(x, y)) {\n                    super::btn_fire("s-side");\n                    self.side_hide = !self.side_hide;', '                    return (Some(LRESULT(0)), false);\n                }\n                // p563: the side list\'s button puts it away, or brings it back (from where it peeks in, if it does)\n                // p589: rows or squircle cards in the side list\n                if self.split && self.hot.side_mode.is_some_and(|r| r.contains(x, y)) {\n                    super::btn_fire("s-mode");\n                    SIDE_CARDS.with(|c| c.set(!c.get()));\n                    self.side_scroll = 0.0;\n                    self.draw(gfx);\n                    return (Some(LRESULT(0)), false);\n                }\n                if self.split && self.hot.side_toggle.is_some_and(|r| r.contains(x, y)) {\n                    super::btn_fire("s-side");\n                    self.side_hide = !self.side_hide;', 'p589 src/launcher/siri.rs 4')
    hunk('src/launcher/siri.rs', '        let pan_r = (body_r - 8.0).max(12.0);\n        let side_glass = self.split && open_k > 0.001 && gt >= 1.0;\n        self.host.set_glass_bend(0.0);\n        self.host.set_glass_styles(&[0]);\n        if side_glass {\n            self.host.set_glass(&[(Rect::new(pan.x * sc, pan.y * sc, pan.w * sc, pan.h * sc), pan_r * sc, open_k)]);', "        let pan_r = (body_r - 8.0).max(12.0);\n        let side_glass = self.split && open_k > 0.001 && gt >= 1.0;\n        self.host.set_glass_bend(0.0);\n        // (p589: frostier, as Apple's sidebar: Windows' blur blurred more on top)\n        self.host.set_glass_heavy(16.0 * sc);\n        self.host.set_glass_styles(&[0]);\n        if side_glass {\n            self.host.set_glass(&[(Rect::new(pan.x * sc, pan.y * sc, pan.w * sc, pan.h * sc), pan_r * sc, open_k)]);", 'p589 src/launcher/siri.rs 5')
    hunk('src/launcher/siri.rs', '                let base = p.alpha;\n                p.alpha = base * open_k;\n                let tint = match (light, side_glass) {\n                    (true, true) => Color::rgba(0.97, 0.97, 0.98, 0.55),\n                    (true, false) => Color::rgba(0.95, 0.95, 0.96, 1.0),\n                    (false, true) => Color::rgba(0.13, 0.13, 0.15, 0.50),\n                    (false, false) => Color::rgba(0.15, 0.15, 0.17, 1.0),\n                };\n                p.fill_rounded(pan, pan_r, tint);', '                let base = p.alpha;\n                p.alpha = base * open_k;\n                let tint = match (light, side_glass) {\n                    (true, true) => Color::rgba(0.97, 0.97, 0.98, 0.62),\n                    (true, false) => Color::rgba(0.95, 0.95, 0.96, 1.0),\n                    (false, true) => Color::rgba(0.13, 0.13, 0.15, 0.58),\n                    (false, false) => Color::rgba(0.15, 0.15, 0.17, 1.0),\n                };\n                p.fill_rounded(pan, pan_r, tint);', 'p589 src/launcher/siri.rs 6')
    hunk('src/launcher/siri.rs', '                        white,\n                    );\n                    hot.side_toggle = Some(tb.expand(4.0));\n                }\n                if !self.split && (!listing || !self.turns.is_empty()) {\n                    // (p566: right of the window lights)', '                        white,\n                    );\n                    hot.side_toggle = Some(tb.expand(4.0));\n                    // p589: beside it, the button that shows the chats as rows or as squircle cards (it shows what it\n                    // turns them into); it comes and goes with the side list\n                    if open_k > 0.02 {\n                        let mb = Rect::centered(tb.cx() - 44.0, 30.0, 36.0, 36.0);\n                        let base = p.alpha;\n                        p.alpha = base * open_k;\n                        glass_btn(&mut p, mb, false);\n                        let mk = super::btn_press(super::btn_age("s-mode"));\n                        if SIDE_CARDS.with(|c| c.get()) {\n                            super::sf_list_rows(&mut p, mb.cx(), mb.cy(), 16.0 * mk, white);\n                        } else {\n                            super::sf_grid(&mut p, mb.cx(), mb.cy(), 15.0 * mk, white);\n                        }\n                        p.alpha = base;\n                        if open_k > 0.9 {\n                            hot.side_mode = Some(mb.expand(3.0));\n                        }\n                    }\n                }\n                if !self.split && (!listing || !self.turns.is_empty()) {\n                    // (p566: right of the window lights)', 'p589 src/launcher/siri.rs 7')
    hunk('src/launcher/siri.rs', '    hot: &mut Hot,\n    die: &[(u64, f32)],\n) -> (f32, f32) {\n    // p588: as Apple\'s Siri app: the chats as rows under "Today", "Yesterday" and so on (a bold title, then two lines\n    // of the answer in grey, a hairline between them), the open one on a soft lighter rounded strip; a deleted one fades,\n    // slides a little to the left and folds away, the rows under it sliding up. Its search is the box at the top right.', '    hot: &mut Hot,\n    die: &[(u64, f32)],\n) -> (f32, f32) {\n    // p589: the squircle cards when they are chosen (the button beside the side list\'s)\n    if SIDE_CARDS.with(|c| c.get()) {\n        return side_cards(p, side, shown, open_id, searching, q, scroll, h, sw, _pulse, _hwnd, hot, die);\n    }\n    // p588: as Apple\'s Siri app: the chats as rows under "Today", "Yesterday" and so on (a bold title, then two lines\n    // of the answer in grey, a hairline between them), the open one on a soft lighter rounded strip; a deleted one fades,\n    // slides a little to the left and folds away, the rows under it sliding up. Its search is the box at the top right.', 'p589 src/launcher/siri.rs 8')
    hunk('src/launcher/siri.rs', '        f.insert(key, out.clone());\n    });\n    out\n}\n\n/// p563: eased (slow at both ends).', '        f.insert(key, out.clone());\n    });\n    out\n}\n\nfn side_cards(\n    p: &mut Painter,\n    side: &[super::SavedChat],\n    shown: &[usize],\n    open_id: u64,\n    searching: bool,\n    q: &str,\n    scroll: f32,\n    h: f32,\n    sw: f32,\n    pulse: f32,\n    hwnd: HWND,\n    hot: &mut Hot,\n    die: &[(u64, f32)],\n) -> (f32, f32) {\n    const GAP: f32 = 10.0;\n    const PAD: f32 = 14.0;\n    // p566: the side list\'s top holds the window lights at the left and its own button at the right, as Apple\'s Siri\n    // app (no title; its search is at the top right of the chat now)\n    let top = HEAD + 4.0;\n    let _ = pulse;\n    let area = Rect::new(PAD, top, sw - PAD * 2.0 - 2.0, (h - top - 20.0).max(10.0));\n    // (p563: one column of cards once the list is narrow)\n    let two = area.w >= 300.0;\n    let cw = if two { ((area.w - GAP) * 0.5).floor() } else { area.w };\n    // p568: the cards\' heights come from their titles as they really wrap (measured once each and kept) and from how\n    // long their first words are\n    let title_st = TextStyle::new(15.0, Color::white(0.96)).weight(700).top().wrap();\n    let mut lay: Vec<(Rect, usize, Option<String>)> = Vec::with_capacity(shown.len());\n    let mut col_y = [0.0f32, 0.0];\n    for &i in shown {\n        let c = &side[i];\n        let tag = c.turns.iter().find_map(|(_, a)| super::pic_tags(a).into_iter().next());\n        let th = title_h(p, &c.title, &title_st, cw - 24.0, 4.0);\n        let extra = if tag.is_some() {\n            8.0 + cw * 0.78\n        } else {\n            let n = c.turns.first().map(|(_, a)| a.chars().count().min(150)).unwrap_or(0);\n            let pl = ((n as f32 * 6.2 / (cw - 24.0).max(20.0)).ceil()).clamp(0.0, 5.0);\n            if pl > 0.0 {\n                8.0 + pl * 15.0\n            } else {\n                0.0\n            }\n        };\n        let ch = (36.0 + th + extra + 14.0).max(if two { cw * 0.9 } else { 120.0 });\n        let k = if two && col_y[1] < col_y[0] { 1 } else { 0 };\n        lay.push((Rect::new(k as f32 * (cw + GAP), col_y[k], cw, ch), i, tag));\n        col_y[k] += ch + GAP;\n    }\n    let total = col_y[0].max(col_y[1]) + 28.0;\n    let max = (total - area.h).max(0.0);\n    let scroll = scroll.clamp(0.0, max);\n    if shown.is_empty() {\n        let (big, small) = if searching && !q.trim().is_empty() {\n            ("No results", "Try other words.")\n        } else {\n            ("No conversations yet", "Every chat with Siri is kept here.")\n        };\n        let cy = area.y + area.h * 0.40;\n        p.text(\n            big,\n            Rect::new(area.x, cy - 24.0, area.w, 24.0),\n            &TextStyle::new(16.0, Color::white(0.80)).semibold().center(),\n        );\n        p.text(small, Rect::new(area.x, cy + 2.0, area.w, 20.0), &TextStyle::new(12.0, Color::white(0.42)).center());\n    }\n    let prev_st = TextStyle::new(12.0, Color::white(0.50)).top().wrap();\n    let when_st = TextStyle::new(11.0, Color::white(0.45)).semibold();\n    p.push_clip(area);\n    // (pictures are only asked for while their card shows, a few at a time)\n    let mut asked = 0;\n    for (lr, i, tag) in &lay {\n        let r = Rect::new(area.x + lr.x, area.y + lr.y - scroll, lr.w, lr.h);\n        // only what shows is drawn (a long list stays cheap)\n        if r.y > area.bottom() || r.bottom() < area.y {\n            continue;\n        }\n        let c = &side[*i];\n        // p589: deleted: it shrinks and fades away\n        let dk = die.iter().find(|d| d.0 == c.id).map_or(0.0, |d| side_ease(d.1));\n        let a_card = p.alpha;\n        p.alpha = a_card * (1.0 - dk);\n        let shrink = p.push_scale(1.0 - 0.18 * dk, r.cx(), r.cy());\n        // p567: a little lighter while the pointer is on it\n        p.fill_rounded(r, 22.0, Color::white(0.075 + 0.04 * shov(p, r)));\n        // (p583: the chat cards keep 582\'s rim, lit as Apple\'s icons)\n        crate::gfx::set_icon_rims(true);\n        super::rim(p, r, 22.0, 0.4);\n        crate::gfx::set_icon_rims(false);\n        if c.id == open_id {\n            p.stroke_rounded(r.inset(1.0), 21.0, 2.0, Color::rgba(0.26, 0.53, 1.0, 1.0));\n        }\n        p.text(&super::chat_when(c.at), Rect::new(r.x + 12.0, r.y + 11.0, r.w - 40.0, 15.0), &when_st);\n        // p568: the title\'s real height, so the picture or the words under it never cover it (and a title longer than\n        // its four lines stops cleanly at the last one)\n        let th = title_h(p, &c.title, &title_st, r.w - 24.0, 4.0);\n        let inner = Rect::new(r.x + 12.0, r.y + 30.0, r.w - 24.0, (th + 1.0).min((r.h - 40.0).max(1.0)));\n        p.push_clip(inner);\n        p.text(&c.title, Rect::new(inner.x, inner.y, inner.w, th + 4.0), &title_st);\n        p.pop_clip();\n        let by = r.y + 30.0 + th + 8.0;\n        let below = Rect::new(r.x + 8.0, by, r.w - 16.0, (r.bottom() - 8.0 - by).max(0.0));\n        match tag {\n            Some(g) => {\n                if asked < 6 {\n                    super::pic_request(g, hwnd);\n                    asked += 1;\n                }\n                match super::pic_ready(g) {\n                    Some(img) => p.image(&img, below, 16.0, 1.0),\n                    None => p.fill_rounded(below, 16.0, Color::white(0.05)),\n                }\n            }\n            None => {\n                if let Some((_, a)) = c.turns.first() {\n                    let pv = preview(a);\n                    p.push_clip(below);\n                    p.text(&pv, Rect::new(below.x + 4.0, below.y, below.w - 8.0, below.h + 40.0), &prev_st);\n                    p.pop_clip();\n                }\n            }\n        }\n        let del = Rect::centered(r.right() - 17.0, r.y + 18.0, 22.0, 22.0);\n        p.icon(Icon::Trash, del.inset(5.5), Color::white(0.28 + 0.5 * shov(p, del)));\n        p.pop_local(shrink);\n        p.alpha = a_card;\n        if dk <= 0.0 {\n            hot.side_dels.push((del.expand(2.0), *i));\n            hot.side_rows.push((r, *i));\n        }\n    }\n    p.pop_clip();\n    (max, scroll)\n}\n\n/// p563: eased (slow at both ends).', 'p589 src/launcher/siri.rs 9')
    hunk('src/host.rs', "    lens_amt: f32,\n    /// How much this window's pieces of glass bend at their edges (None: the setting for all of them).\n    piece_amt: Option<f32>,\n    /// How each piece of glass bends (by its place in the list; 0 = the usual way).\n    styles: Vec<u8>,\n    lens_failed: bool,", "    lens_amt: f32,\n    /// How much this window's pieces of glass bend at their edges (None: the setting for all of them).\n    piece_amt: Option<f32>,\n    /// p589: how much more this window's glass is blurred than Windows' own blur (0: not).\n    heavy: f32,\n    /// How each piece of glass bends (by its place in the list; 0 = the usual way).\n    styles: Vec<u8>,\n    lens_failed: bool,", 'p589 src/host.rs 1')
    hunk('src/host.rs', '                lens_last2: [f32::NAN; 6],\n                lens_amt: 0.0,\n                piece_amt: None,\n                styles: Vec::new(),\n                lens_failed: false,\n                _content: content,', '                lens_last2: [f32::NAN; 6],\n                lens_amt: 0.0,\n                piece_amt: None,\n                heavy: 0.0,\n                styles: Vec::new(),\n                lens_failed: false,\n                _content: content,', 'p589 src/host.rs 2')
    hunk('src/host.rs', '    fn make_glass(&self) -> Result<Glass> {\n        let c = &self.compositor;\n        let sprite = c.CreateSpriteVisual()?;\n        sprite.SetBrush(&c.CreateHostBackdropBrush()?)?;\n        sprite.SetRelativeSizeAdjustment(v2(1.0, 1.0))?;\n        let geom = c.CreateRoundedRectangleGeometry()?;\n        sprite.SetClip(&c.CreateGeometricClipWithGeometry(&geom)?)?;', "    fn make_glass(&self) -> Result<Glass> {\n        let c = &self.compositor;\n        let sprite = c.CreateSpriteVisual()?;\n        let hb = c.CreateHostBackdropBrush()?;\n        // p589: this window's glass frostier (see `set_glass_heavy`), else Windows' own blur\n        match (self.heavy > 0.0).then(|| glassfx::blur_brush(c, &hb, self.heavy).ok()).flatten() {\n            Some(b) => sprite.SetBrush(&b)?,\n            None => sprite.SetBrush(&hb)?,\n        }\n        sprite.SetRelativeSizeAdjustment(v2(1.0, 1.0))?;\n        let geom = c.CreateRoundedRectangleGeometry()?;\n        sprite.SetClip(&c.CreateGeometricClipWithGeometry(&geom)?)?;", 'p589 src/host.rs 3')
    hunk('src/host.rs', '\n    /// CLSID_D2D1Saturation: one source, one float property (the saturation).\n    const SATURATION: GUID = GUID::from_u128(0x5cb2d9cf_327d_459f_a0ce_40c0b2086bf7);\n\n    #[implement(IGraphicsEffect, IGraphicsEffectSource, IGraphicsEffectD2D1Interop)]\n    struct Saturate {', '\n    /// CLSID_D2D1Saturation: one source, one float property (the saturation).\n    const SATURATION: GUID = GUID::from_u128(0x5cb2d9cf_327d_459f_a0ce_40c0b2086bf7);\n    /// p589: CLSID_D2D1GaussianBlur: properties standard deviation (0), optimization (1), border mode (2).\n    const GAUSSIAN: GUID = GUID::from_u128(0x1feb6d69_2fe6_4ac9_8c58_1d7f93e7a6a5);\n\n    /// p589: a further soft blur over Windows\' own (a frostier glass, as Apple\'s sidebars).\n    #[implement(IGraphicsEffect, IGraphicsEffectSource, IGraphicsEffectD2D1Interop)]\n    struct Blur {\n        sigma: f32,\n        source: IGraphicsEffectSource,\n        name: RefCell<HSTRING>,\n    }\n\n    impl IGraphicsEffect_Impl for Blur_Impl {\n        fn Name(&self) -> Result<HSTRING> {\n            Ok(self.name.borrow().clone())\n        }\n        fn SetName(&self, name: &HSTRING) -> Result<()> {\n            *self.name.borrow_mut() = name.clone();\n            Ok(())\n        }\n    }\n\n    impl IGraphicsEffectSource_Impl for Blur_Impl {}\n\n    impl IGraphicsEffectD2D1Interop_Impl for Blur_Impl {\n        fn GetEffectId(&self) -> Result<GUID> {\n            Ok(GAUSSIAN)\n        }\n        fn GetNamedPropertyMapping(\n            &self,\n            _name: &PCWSTR,\n            _index: *mut u32,\n            _mapping: *mut GRAPHICS_EFFECT_PROPERTY_MAPPING,\n        ) -> Result<()> {\n            Err(E_NOTIMPL.into())\n        }\n        fn GetPropertyCount(&self) -> Result<u32> {\n            Ok(3)\n        }\n        fn GetProperty(&self, index: u32) -> Result<IPropertyValue> {\n            match index {\n                0 => PropertyValue::CreateSingle(self.sigma)?.cast(),\n                // (balanced; the edges clamped, so the glass never fades out at its sides)\n                1 => PropertyValue::CreateUInt32(1)?.cast(),\n                _ => PropertyValue::CreateUInt32(1)?.cast(),\n            }\n        }\n        fn GetSource(&self, index: u32) -> Result<IGraphicsEffectSource> {\n            if index == 0 {\n                Ok(self.source.clone())\n            } else {\n                Err(E_INVALIDARG.into())\n            }\n        }\n        fn GetSourceCount(&self) -> Result<u32> {\n            Ok(1)\n        }\n    }\n\n    /// p589: a brush that shows `host` (the live blur) blurred `sigma` more.\n    pub fn blur_brush(c: &Compositor, host: &CompositionBackdropBrush, sigma: f32) -> Result<CompositionEffectBrush> {\n        let name = HSTRING::from("backdrop");\n        let source: IGraphicsEffectSource = CompositionEffectSourceParameter::Create(&name)?.cast()?;\n        let effect: IGraphicsEffect = Blur { sigma, source, name: RefCell::new(HSTRING::new()) }.into();\n        let brush = c.CreateEffectFactory(&effect)?.CreateBrush()?;\n        brush.SetSourceParameter(&name, host)?;\n        Ok(brush)\n    }\n\n    #[implement(IGraphicsEffect, IGraphicsEffectSource, IGraphicsEffectD2D1Interop)]\n    struct Saturate {', 'p589 src/host.rs 4')
    hunk('src/host.rs', "    pub fn set_glass_bend(&mut self, amount: f32) {\n        self.piece_amt = Some(amount.clamp(0.0, 1.0));\n    }\n}\n\n/// The live layer over a piece of glass, its shape and the picture it shows, and the glass's thin bright rim (a", "    pub fn set_glass_bend(&mut self, amount: f32) {\n        self.piece_amt = Some(amount.clamp(0.0, 1.0));\n    }\n\n    /// p589: this window's pieces of glass blurred `sigma` more than Windows' own blur (a frostier glass; 0 is\n    /// Windows' own). Set once; the pieces made from then on take it, and those there now are given it.\n    pub fn set_glass_heavy(&mut self, sigma: f32) {\n        if (sigma - self.heavy).abs() < 0.01 {\n            return;\n        }\n        self.heavy = sigma.max(0.0);\n        let c = self.compositor.clone();\n        for g in self.glass.iter_mut() {\n            let Ok(hb) = c.CreateHostBackdropBrush() else {\n                return;\n            };\n            let _ = match (self.heavy > 0.0).then(|| glassfx::blur_brush(&c, &hb, self.heavy).ok()).flatten() {\n                Some(b) => g.sprite.SetBrush(&b),\n                None => g.sprite.SetBrush(&hb),\n            };\n        }\n    }\n}\n\n/// The live layer over a piece of glass, its shape and the picture it shows, and the glass's thin bright rim (a", 'p589 src/host.rs 5')
group("p589 Apple's button rims, rows or cards, frostier side list", p589_all)

bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p589 could not apply:", n)
    print("!! Nothing was changed (589 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p589 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.589"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p589_notes.md <<'NOTES'
# Dynamic Notch 3.0.589

- Round glass buttons (Siri panel and window) rebuilt from a close, pixel-by-pixel look at Apple's: a crisp line of
  light over the top and the bottom, the sides softly darker (the dome turning away), and a soft glow just inside the
  rim, stronger at the bottom.
- Siri window: the button to show the chats as rows or as squircle cards is back (beside the side list's button).
- Siri window: the side list's glass is frostier (Windows' blur blurred more on top) and a little more tinted.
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
{ echo "Update $V"; echo; cat /tmp/p589_notes.md; } > /tmp/p589_msg.txt
git commit -q -F /tmp/p589_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p589_rel && mkdir -p /tmp/p589_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p589_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p589_rel/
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
  gh release upload "v$V" /tmp/p589_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p589_notes.md && REL=1
else
  gh release create "v$V" /tmp/p589_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p589_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 589 built"
EOF
