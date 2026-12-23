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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing" "p593: the tile every icon in the launcher sits on" "p594: (x, y) is where the outline already is" "p595: asked by the Control Center's rim"; do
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
rm -rf /tmp/p595_bak && mkdir -p /tmp/p595_bak
cp -r src /tmp/p595_bak/src
cp Cargo.toml /tmp/p595_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p595_bak/Cargo.lock
restore() {
  [ -d /tmp/p595_bak/src ] && rm -rf src && cp -r /tmp/p595_bak/src src
  cp /tmp/p595_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p595_bak/Cargo.lock ] && cp /tmp/p595_bak/Cargo.lock Cargo.lock
  echo "!! update 595 was undone, your files are as they were"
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
    # (already in: this part of 595 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS594 = "p594: (x, y) is where the outline already is" in rd("src/gfx/mod.rs")
except KeyError:
    HAS594 = False
if not HAS594:
    print("!! Update 594 isn't in your files yet. Run the 594 block first, then this one.")
    sys.exit(1)

# ====================== update 595 ======================
def p595_all():
    hunk('src/alerts.rs', '                    ],\n                );\n            }\n            p.stroke_rounded(\n                card.inset(0.5),\n                CARD_R - 0.5,\n                1.0,\n                if dark { Color::white(0.13) } else { Color::rgba(0.0, 0.0, 0.0, 0.10) },\n            );\n            let mut y = card.y + 20.0;\n            if let Some(img) = icon.as_ref() {\n                p.image(img, Rect::new(cx - ICON * 0.5, y, ICON, ICON), 0.0, 1.0);\n', "                    ],\n                );\n            }\n            // p595: dark, the Control Center's rim (its light would not show on a light card)\n            if dark {\n                crate::menubar::cc_rim(&p, card, CARD_R);\n            } else {\n                p.stroke_rounded(card.inset(0.5), CARD_R - 0.5, 1.0, Color::rgba(0.0, 0.0, 0.0, 0.10));\n            }\n            let mut y = card.y + 20.0;\n            if let Some(img) = icon.as_ref() {\n                p.image(img, Rect::new(cx - ICON * 0.5, y, ICON, ICON), 0.0, 1.0);\n", 'p595 src/alerts.rs 1')
    hunk('src/alerts.rs', "                    )\n                };\n                p.fill_rounded(r, BTN_H * 0.5, fill);\n                if b.primary {\n                    // (the glass's own light along the top of the blue)\n                    p.stroke_rounded(r.inset(0.5), BTN_H * 0.5 - 0.5, 1.0, Color::white(0.18));\n                }\n", "                    )\n                };\n                p.fill_rounded(r, BTN_H * 0.5, fill);\n                if dark {\n                    // p595: the Control Center's rim on every button\n                    crate::menubar::cc_rim(&p, r, BTN_H * 0.5);\n                } else if b.primary {\n                    // (the glass's own light along the top of the blue)\n                    p.stroke_rounded(r.inset(0.5), BTN_H * 0.5 - 0.5, 1.0, Color::white(0.18));\n                }\n", 'p595 src/alerts.rs 2')
    hunk('src/clipbar.rs', '        }\n        p.fill_geometry_vgrad(&g, panel.y, panel.bottom(), &st);\n    }\n    p.stroke_rounded(panel.inset(0.5), PANEL_R - 0.5, 1.0, Color::white(0.09));\n    paint_head(p, v);\n\n    // the cards, cut off at both ends of the panel\n', "        }\n        p.fill_geometry_vgrad(&g, panel.y, panel.bottom(), &st);\n    }\n    // p595: the Control Center's rim\n    crate::menubar::cc_rim(p, panel, PANEL_R);\n    paint_head(p, v);\n\n    // the cards, cut off at both ends of the panel\n", 'p595 src/clipbar.rs 1')
    hunk('src/clipbar.rs', '/// A small round dark button on a card.\nfn dark_pill(p: &mut Painter, b: Rect) {\n    p.fill_rounded(b, 9.5, Color::black(0.78));\n    p.stroke_rounded(b.inset(0.5), 9.0, 1.0, Color::white(0.16));\n}\n\n/// A badge that pops in (with a little overshoot) when it is switched on and shrinks away when it is off.\n', '/// A small round dark button on a card.\nfn dark_pill(p: &mut Painter, b: Rect) {\n    p.fill_rounded(b, 9.5, Color::black(0.78));\n    crate::menubar::cc_rim(p, b, 9.5);\n}\n\n/// A badge that pops in (with a little overshoot) when it is switched on and shrinks away when it is off.\n', 'p595 src/clipbar.rs 2')
    hunk('src/clipbar.rs', '    p.alpha = keep * a;\n    p.shadow(m.rect, 10.0, 0.6);\n    p.fill_rounded(m.rect, 10.0, Color::hex(0x000000));\n    p.stroke_rounded(m.rect.inset(0.5), 9.5, 1.0, Color::white(0.16));\n    if m.hot_a > 0.01 {\n        p.alpha = keep * a * m.hot_a;\n        p.fill_rounded(Rect::new(m.rect.x + 5.0, m.hot_y, m.rect.w - 10.0, MENU_ROW), 6.0, Color::white(0.14));\n', '    p.alpha = keep * a;\n    p.shadow(m.rect, 10.0, 0.6);\n    p.fill_rounded(m.rect, 10.0, Color::hex(0x000000));\n    crate::menubar::cc_rim(p, m.rect, 10.0);\n    if m.hot_a > 0.01 {\n        p.alpha = keep * a * m.hot_a;\n        p.fill_rounded(Rect::new(m.rect.x + 5.0, m.hot_y, m.rect.w - 10.0, MENU_ROW), 6.0, Color::white(0.14));\n', 'p595 src/clipbar.rs 3')
    hunk('src/desk.rs', "                    }\n                    // (the thick look's rim, or the old thin light)\n                    if crate::menubar::thick_glass() {\n                        crate::menubar::thick_rim(&p, r.inset(1.0), corner);\n                    } else {\n                        p.stroke_rounded_lit(r.inset(0.75), corner - 0.75, 1.6, &LIT);\n                    }\n", "                    }\n                    // (the thick look's rim, or the old thin light)\n                    if crate::menubar::thick_glass() {\n                        crate::menubar::cc_rim(&p, r.inset(1.0), corner);\n                    } else {\n                        p.stroke_rounded_lit(r.inset(0.75), corner - 0.75, 1.6, &LIT);\n                    }\n", 'p595 src/desk.rs 1')
    hunk('src/desk.rs', '    } else {\n        p.fill_rounded(z, rad, wa(0.24));\n    }\n    p.glass_rim(z, rad, 0.6, (0.0, -1.0));\n}\n\nfn siri(p: &mut Painter, size: u8, r: Rect) {\n', "    } else {\n        p.fill_rounded(z, rad, wa(0.24));\n    }\n    // p595: the Control Center's rim\n    crate::menubar::cc_rim(p, z, rad);\n}\n\nfn siri(p: &mut Painter, size: u8, r: Rect) {\n", 'p595 src/desk.rs 2')
    hunk('src/dock.rs', '                        p.fill_geometry(&g, Color::white(self.cfg.rim_bright));\n                    }\n                } else {\n                    p.stroke_rounded(\n                        bar.inset(rw * 0.5),\n                        (radius - rw * 0.5).max(0.0),\n                        rw,\n                        Color::white(self.cfg.rim_bright),\n                    );\n                }\n            }\n            let icon_bottom = bar.bottom() - pad;\n', "                        p.fill_geometry(&g, Color::white(self.cfg.rim_bright));\n                    }\n                } else {\n                    // p595: the Control Center's rim\n                    crate::menubar::cc_rim(&p, bar, radius);\n                }\n            }\n            let icon_bottom = bar.bottom() - pad;\n", 'p595 src/dock.rs 1')
    hunk('src/dock.rs', '                let lx = (cx - lw * 0.5).clamp(4.0, (self.win_w - lw - 4.0).max(4.0));\n                let pill = Rect::new(lx, (top - lh - 8.0).max(2.0), lw, lh);\n                p.fill_rounded(pill, lh * 0.5, Color::rgba(0.06, 0.06, 0.08, 0.80));\n                p.stroke_rounded(pill.inset(0.5), lh * 0.5 - 0.5, 1.0, Color::white(0.16));\n                p.text(&text, pill, &st);\n            }\n            if let (Some(mr), Some(m)) = (menu_r, self.dmenu.as_ref()) {\n', '                let lx = (cx - lw * 0.5).clamp(4.0, (self.win_w - lw - 4.0).max(4.0));\n                let pill = Rect::new(lx, (top - lh - 8.0).max(2.0), lw, lh);\n                p.fill_rounded(pill, lh * 0.5, Color::rgba(0.06, 0.06, 0.08, 0.80));\n                crate::menubar::cc_rim(&p, pill, lh * 0.5);\n                p.text(&text, pill, &st);\n            }\n            if let (Some(mr), Some(m)) = (menu_r, self.dmenu.as_ref()) {\n', 'p595 src/dock.rs 2')
    hunk('src/dock.rs', '                    crate::menubar::glass_skin(&p, mr, MENU_R);\n                } else {\n                    p.fill_rounded(mr, MENU_R, Color::rgba(0.08, 0.08, 0.10, if self.cfg.glass { 0.62 } else { 0.96 }));\n                    p.glass_rim(mr, MENU_R, 0.8, (0.0, -1.0));\n                }\n                let mut y = mr.y + MENU_PAD;\n                for g in &m.groups {\n                    let gh = g.len() as f32 * MENU_ROW + 2.0 * MENU_IN;\n                    let gr = Rect::new(mr.x + MENU_PAD, y, mr.w - 2.0 * MENU_PAD, gh);\n                    p.fill_rounded(gr, MENU_R - MENU_PAD, Color::white(0.07));\n                    p.glass_rim(gr, MENU_R - MENU_PAD, 0.55, (0.0, -1.0));\n                    for (k, (cmd, ic, words, red)) in g.iter().enumerate() {\n                        let row = Rect::new(gr.x + 4.0, gr.y + MENU_IN + k as f32 * MENU_ROW, gr.w - 8.0, MENU_ROW);\n                        let col = if *red { Color::rgba(1.0, 0.36, 0.36, 0.96) } else { Color::white(0.94) };\n', '                    crate::menubar::glass_skin(&p, mr, MENU_R);\n                } else {\n                    p.fill_rounded(mr, MENU_R, Color::rgba(0.08, 0.08, 0.10, if self.cfg.glass { 0.62 } else { 0.96 }));\n                    crate::menubar::cc_rim(&p, mr, MENU_R);\n                }\n                let mut y = mr.y + MENU_PAD;\n                for g in &m.groups {\n                    let gh = g.len() as f32 * MENU_ROW + 2.0 * MENU_IN;\n                    let gr = Rect::new(mr.x + MENU_PAD, y, mr.w - 2.0 * MENU_PAD, gh);\n                    p.fill_rounded(gr, MENU_R - MENU_PAD, Color::white(0.07));\n                    crate::menubar::cc_rim(&p, gr, MENU_R - MENU_PAD);\n                    for (k, (cmd, ic, words, red)) in g.iter().enumerate() {\n                        let row = Rect::new(gr.x + 4.0, gr.y + MENU_IN + k as f32 * MENU_ROW, gr.w - 8.0, MENU_ROW);\n                        let col = if *red { Color::rgba(1.0, 0.36, 0.36, 0.96) } else { Color::white(0.94) };\n', 'p595 src/dock.rs 3')
    hunk('src/gfx/mod.rs', '}\n\n/// p568: whether rims are drawn as they were before 564 now.\nfn full_rims() -> bool {\n    FULL_RIMS.with(|c| c.get())\n}\n\n', "}\n\n/// p568: whether rims are drawn as they were before 564 now.\n/// (p595: asked by the Control Center's rim, so it can draw itself the same anywhere)\npub fn full_rims() -> bool {\n    FULL_RIMS.with(|c| c.get())\n}\n\n", 'p595 src/gfx/mod.rs 1')
    hunk('src/launcher/mac27.rs', '    Picture,\n}\n\n/// The white light on the rim of the glass (the same as on the widgets and the Control Center buttons).\nconst KLIT: [(f32, Color); 6] = [\n    (0.00, Color::rgba(1.0, 1.0, 1.0, 0.85)),\n    (0.14, Color::rgba(1.0, 1.0, 1.0, 0.42)),\n    (0.34, Color::rgba(1.0, 1.0, 1.0, 0.08)),\n    (0.66, Color::rgba(1.0, 1.0, 1.0, 0.08)),\n    (0.86, Color::rgba(1.0, 1.0, 1.0, 0.38)),\n    (1.00, Color::rgba(1.0, 1.0, 1.0, 0.75)),\n];\n\n/// A lit rim round `r` (a round shape for a square `r` with `rad` half its side).\nfn lit(p: &mut Painter, r: Rect, rad: f32, w: f32) {\n    p.stroke_rounded_lit(r.inset(w * 0.5), (rad - w * 0.5).max(0.0), w, &KLIT);\n}\n\n/// Where and how a glyph is drawn: its centre, the unit (half the glyph), the line width and the colours.\n', "    Picture,\n}\n\n/// A lit rim round `r` (a round shape for a square `r` with `rad` half its side).\n/// (p595: the Control Center's rim, whatever width was asked)\nfn lit(p: &mut Painter, r: Rect, rad: f32, _w: f32) {\n    crate::menubar::cc_rim(p, r, rad);\n}\n\n/// Where and how a glyph is drawn: its centre, the unit (half the glyph), the line width and the colours.\n", 'p595 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', "\n/// The edge of a piece of glass: Apple's Liquid Glass rim (a fine line of light, brightest where it faces the light,\n/// and a soft glow inside it).\nfn rim(p: &mut Painter, r: Rect, rad: f32, k: f32) {\n    p.glass_rim(r, rad, 0.6 * k, GLASS_LIGHT);\n}\n\n/// Where the light on the launcher's glass comes from (the top right, as its lit edges have it).\n// (p561: from the top left, as everywhere else)\nconst GLASS_LIGHT: (f32, f32) = (0.0, -1.0);\n\n/// The edge of the launcher's glass the way the control center's tiles have it: light at the top left and the\n/// bottom right corners, fading out toward the middle of each side.\n", "\n/// The edge of a piece of glass: Apple's Liquid Glass rim (a fine line of light, brightest where it faces the light,\n/// and a soft glow inside it).\n/// (p595: the Control Center's rim, as strong as its own: `_k` no longer dims it)\nfn rim(p: &mut Painter, r: Rect, rad: f32, _k: f32) {\n    crate::menubar::cc_rim(p, r, rad);\n}\n\n/// The edge of the launcher's glass the way the control center's tiles have it: light at the top left and the\n/// bottom right corners, fading out toward the middle of each side.\n", 'p595 src/launcher/mac27.rs 2')
    hunk('src/launcher/mac27.rs', '    if k <= 0.01 || rad < 3.0 {\n        return;\n    }\n    p.glass_rim(Rect::centered(cx, cy, rad * 2.0, rad * 2.0), rad, k, GLASS_LIGHT);\n}\n\n/// A round button of dark glass: it blurs what is behind it (the blurred copy of the screen, when there is one),\n', "    if k <= 0.01 || rad < 3.0 {\n        return;\n    }\n    // p595: the Control Center's rim\n    crate::menubar::cc_rim(p, Rect::centered(cx, cy, rad * 2.0, rad * 2.0), rad);\n}\n\n/// A round button of dark glass: it blurs what is behind it (the blurred copy of the screen, when there is one),\n", 'p595 src/launcher/mac27.rs 3')
    hunk('src/launcher/mac27.rs', "    p.fill_circle(cx, cy, rad, Color::rgba(0.05, 0.05, 0.06, dark + (0.30 - dark) * lk));\n    if lk > 0.01 {\n        p.fill_circle(cx, cy, rad, Color::white(0.05 * lk));\n        lens_rims(p, cx, cy, rad, lk);\n    }\n    // its rim: the real glass edge (handed over to the lens's as it comes in)\n    p.glass_rim(r, rad, 0.85 * (1.0 - lk), GLASS_LIGHT);\n}\n\n/// p561: Siri's card: a round button of dark glass over the card itself (it blurs the card, not the screen, so on\n", "    p.fill_circle(cx, cy, rad, Color::rgba(0.05, 0.05, 0.06, dark + (0.30 - dark) * lk));\n    if lk > 0.01 {\n        p.fill_circle(cx, cy, rad, Color::white(0.05 * lk));\n    }\n    // its rim: p595, the Control Center's (the same whether it is a lens or not)\n    crate::menubar::cc_rim(p, r, rad);\n}\n\n/// p561: Siri's card: a round button of dark glass over the card itself (it blurs the card, not the screen, so on\n", 'p595 src/launcher/mac27.rs 4')
    hunk('src/launcher/mac27.rs', "        p.alpha = base;\n        return;\n    }\n    // (p588: the rim light, redone in 589)\n    // p589: as Apple's, measured close up (macOS 27's Siri panel buttons, pixel by pixel round the edge): the sides\n    // darken softly into the edge (the dome turning away), a soft glow lies just inside the rim (stronger at the\n    // bottom), and a crisp line of light about a point wide runs over the top and the bottom, gone at the sides\n    if let Some(g) = ring(p, rad, rad - 2.5) {\n        p.fill_geometry_hgrad(\n            &g,\n            cx - rad,\n            cx + rad,\n            &[\n                (0.0, Color::black(0.16)),\n                (0.1, Color::black(0.04)),\n                (0.2, Color::black(0.0)),\n                (0.8, Color::black(0.0)),\n                (0.9, Color::black(0.04)),\n                (1.0, Color::black(0.16)),\n            ],\n        );\n    }\n    let glow = |a: f32| -> [(f32, Color); 6] {\n        [\n            (0.0, Color::white(0.06 * a)),\n            (0.1, Color::white(0.035 * a)),\n            (0.25, Color::white(0.0)),\n            (0.75, Color::white(0.0)),\n            (0.9, Color::white(0.055 * a)),\n            (1.0, Color::white(0.09 * a)),\n        ]\n    };\n    if rad >= 8.0 {\n        if let Some(g) = ring(p, rad - 1.2, rad - 2.4) {\n            p.fill_geometry_vgrad(&g, cy - rad, cy + rad, &glow(1.0));\n        }\n        if let Some(g) = ring(p, rad - 2.4, rad - 4.2) {\n            p.fill_geometry_vgrad(&g, cy - rad, cy + rad, &glow(0.45));\n        }\n    }\n    if let Some(g) = ring(p, rad, rad - 1.2) {\n        p.fill_geometry_vgrad(\n            &g,\n            cy - rad,\n            cy + rad,\n            &[\n                (0.0, Color::white(0.27)),\n                (0.03, Color::white(0.24)),\n                (0.067, Color::white(0.11)),\n                (0.12, Color::white(0.06)),\n                (0.25, Color::white(0.015)),\n                (0.5, Color::white(0.0)),\n                (0.75, Color::white(0.02)),\n                (0.88, Color::white(0.07)),\n                (0.933, Color::white(0.13)),\n                (0.97, Color::white(0.25)),\n                (1.0, Color::white(0.27)),\n            ],\n        );\n    }\n    p.alpha = base;\n}\n\n", "        p.alpha = base;\n        return;\n    }\n    // p595: the Control Center's rim\n    crate::menubar::cc_rim(p, Rect::centered(cx, cy, rad * 2.0, rad * 2.0), rad);\n    p.alpha = base;\n}\n\n", 'p595 src/launcher/mac27.rs 5')
    hunk('src/launcher/mac27.rs', '                styles.push(3);\n            }\n            // (p554: no bright rim on the bar and the results, as in macOS 27)\n            self.host.set_no_rim(true);\n            self.host.set_glass_styles(&styles);\n            crate::glasscap::set_probe(self.hwnd.0 as isize);\n            self.host.set_glass(&glass);\n', '                styles.push(3);\n            }\n            // (p554: no bright rim on the bar and the results, as in macOS 27)\n            // p595: the thin line Windows draws under the glass, as the Control Center has it\n            self.host.set_no_rim(false);\n            self.host.set_glass_styles(&styles);\n            crate::glasscap::set_probe(self.hwnd.0 as isize);\n            self.host.set_glass(&glass);\n', 'p595 src/launcher/mac27.rs 6')
    hunk('src/launcher/mac27.rs', '                        ],\n                    );\n                }\n                p.push_clip(pr);\n                let head = match panel {\n                    Panel::Cats => CAT_HEAD,\n', "                        ],\n                    );\n                }\n                // p595: the Control Center's rim round the results\n                crate::menubar::cc_rim(&p, pr, pan_r);\n                p.push_clip(pr);\n                let head = match panel {\n                    Panel::Cats => CAT_HEAD,\n", 'p595 src/launcher/mac27.rs 7')
    hunk('src/launcher/mac27.rs', '            // (a thin, sharp, very dim edge round the launcher)\n            // (p554: no edge round the bar, as in macOS 27)\n            // (no light line under the glass: its edge stays clean)\n\n            if orb_raw > 0.02 {\n                // how loud the microphone is: the orb moves with the voice (louder more, softer less)\n', "            // (a thin, sharp, very dim edge round the launcher)\n            // (p554: no edge round the bar, as in macOS 27)\n            // (no light line under the glass: its edge stays clean)\n            // p595: the Control Center's rim round the bar and Siri's card (fading out as it turns into the orb)\n            if orb_raw < 0.99 {\n                let a0 = p.alpha;\n                p.alpha = a0 * (1.0 - orb_raw);\n                crate::menubar::cc_rim(&p, shape, shape_r);\n                p.alpha = a0;\n            }\n\n            if orb_raw > 0.02 {\n                // how loud the microphone is: the orb moves with the voice (louder more, softer less)\n", 'p595 src/launcher/mac27.rs 8')
    hunk('src/launcher/mac27.rs', "                    }\n                    // p594: a real rim, as the Control Center's glass has (a band of light along the top and the\n                    // bottom, a dark line down the ends, a breath of shadow outside), where it had only a hairline\n                    crate::menubar::thick_edge(&p, g, 15.0 * g.h / c.h);\n                    let sw = (self.sp.chip_at.elapsed().as_secs_f32() / 0.26).clamp(0.0, 1.0);\n                    let ic = 18.0;\n                    let slot = |i: usize| c.x + 9.0 + ic * 0.5 + i as f32 * ic * 0.62;\n", "                    }\n                    // p594: a real rim, as the Control Center's glass has (a band of light along the top and the\n                    // bottom, a dark line down the ends, a breath of shadow outside), where it had only a hairline\n                    // (p595: the Control Center's own rim, full width as it draws it)\n                    crate::menubar::cc_rim(&p, g, 15.0 * g.h / c.h);\n                    let sw = (self.sp.chip_at.elapsed().as_secs_f32() / 0.26).clamp(0.0, 1.0);\n                    let ic = 18.0;\n                    let slot = |i: usize| c.x + 9.0 + ic * 0.5 + i as f32 * ic * 0.62;\n", 'p595 src/launcher/mac27.rs 9')
    hunk('src/launcher/mac27.rs', '                    let (ow_w, _) = p.measure(&look.open_with, &ow_st);\n                    let open = Rect::new(c.right() - 14.0 - (ow_w + 22.0), c.y + 8.0, ow_w + 22.0, BAR - 16.0);\n                    p.fill_rounded(open, open.h * 0.5, Color::white(0.12));\n                    p.stroke_rounded(open, open.h * 0.5, 0.75, Color::white(0.14));\n                    p.text(&look.open_with, open, &ow_st);\n                    hot.chip = open;\n                    let name_x = close.right() + 10.0;\n', '                    let (ow_w, _) = p.measure(&look.open_with, &ow_st);\n                    let open = Rect::new(c.right() - 14.0 - (ow_w + 22.0), c.y + 8.0, ow_w + 22.0, BAR - 16.0);\n                    p.fill_rounded(open, open.h * 0.5, Color::white(0.12));\n                    crate::menubar::cc_rim(&p, open, open.h * 0.5);\n                    p.text(&look.open_with, open, &ow_st);\n                    hot.chip = open;\n                    let name_x = close.right() + 10.0;\n', 'p595 src/launcher/mac27.rs 10')
    hunk('src/launcher/mac27.rs', '                    if clipped {\n                        p.pop_round_clip();\n                    }\n                    p.pop_local(sc_prev);\n                    p.pop_local(mv);\n                    p.alpha = base;\n', "                    if clipped {\n                        p.pop_round_clip();\n                    }\n                    // p595: the Control Center's rim\n                    crate::menubar::cc_rim(&p, c, LR);\n                    p.pop_local(sc_prev);\n                    p.pop_local(mv);\n                    p.alpha = base;\n", 'p595 src/launcher/mac27.rs 11')
    hunk('src/launcher/mac27.rs', '                let cmd = ask_pending().unwrap_or_default();\n                let boxr = Rect::new(r.x + 22.0, r.y + 66.0, r.w - 44.0, 62.0);\n                p.fill_rounded(boxr, 12.0, Color::rgba(0.0, 0.0, 0.0, 0.42));\n                p.stroke_rounded(boxr.inset(0.5), 11.5, 1.0, Color::white(0.08));\n                p.push_clip(boxr.inset(1.0));\n                p.text(&cmd, boxr.inset(10.0), &TextStyle::new(12.0, Color::white(0.82)).top().wrap());\n                p.pop_clip();\n', '                let cmd = ask_pending().unwrap_or_default();\n                let boxr = Rect::new(r.x + 22.0, r.y + 66.0, r.w - 44.0, 62.0);\n                p.fill_rounded(boxr, 12.0, Color::rgba(0.0, 0.0, 0.0, 0.42));\n                crate::menubar::cc_rim(&p, boxr, 12.0);\n                p.push_clip(boxr.inset(1.0));\n                p.text(&cmd, boxr.inset(10.0), &TextStyle::new(12.0, Color::white(0.82)).top().wrap());\n                p.pop_clip();\n', 'p595 src/launcher/mac27.rs 12')
    hunk('src/launcher/siri.rs', "                let solid = if light { Color::rgba(1.0, 1.0, 1.0, 1.0) } else { Color::rgba(DB, DB, DB, 1.0) };\n                p.fill_geometry(&g, solid);\n            }\n            let edge = if light { Color::black(0.16) } else { Color::white(0.14) };\n            p.stroke_rounded(body.inset(0.25), (body_r - 0.25).max(0.0), 0.5, edge);\n            // (in light mode everything drawn on it from here on has its greys turned round: black words on white)\n            crate::gfx::set_grey_flip(light);\n            // p588: the side list: a floating panel of soft glass (Apple's Siri app), a faint tint and a fine edge over\n", "                let solid = if light { Color::rgba(1.0, 1.0, 1.0, 1.0) } else { Color::rgba(DB, DB, DB, 1.0) };\n                p.fill_geometry(&g, solid);\n            }\n            // p595: dark, the Control Center's rim (its light would not show on white)\n            if light {\n                p.stroke_rounded(body.inset(0.25), (body_r - 0.25).max(0.0), 0.5, Color::black(0.16));\n            } else {\n                crate::menubar::cc_rim(&p, body, body_r);\n            }\n            // (in light mode everything drawn on it from here on has its greys turned round: black words on white)\n            crate::gfx::set_grey_flip(light);\n            // p588: the side list: a floating panel of soft glass (Apple's Siri app), a faint tint and a fine edge over\n", 'p595 src/launcher/siri.rs 1')
    hunk('src/launcher/siri.rs', '                    (false, false) => Color::rgba(0.15, 0.15, 0.17, 1.0),\n                };\n                p.fill_rounded(pan, pan_r, tint);\n                if let Some(g) = p.path(|b| {\n                    b.rounded_rect(pan, pan_r, true);\n                    b.rounded_rect(pan.inset(1.0), (pan_r - 1.0).max(0.0), false);\n                }) {\n                    let stops: &[(f32, Color)] = if light {\n                        &[(0.0, Color::black(0.06)), (1.0, Color::black(0.10))]\n                    } else {\n                        &[\n                            (0.0, Color::white(0.16)),\n                            (0.3, Color::white(0.06)),\n                            (0.7, Color::white(0.05)),\n                            (1.0, Color::white(0.10)),\n                        ]\n                    };\n                    p.fill_geometry_vgrad(&g, pan.y, pan.bottom(), stops);\n                }\n                p.alpha = base;\n                // (p563: the edge can be dragged: a line shows while the pointer is on it)\n', "                    (false, false) => Color::rgba(0.15, 0.15, 0.17, 1.0),\n                };\n                p.fill_rounded(pan, pan_r, tint);\n                // p595: dark, the Control Center's rim\n                if !light {\n                    crate::menubar::cc_rim(&p, pan, pan_r);\n                } else if let Some(g) = p.path(|b| {\n                    b.rounded_rect(pan, pan_r, true);\n                    b.rounded_rect(pan.inset(1.0), (pan_r - 1.0).max(0.0), false);\n                }) {\n                    p.fill_geometry_vgrad(\n                        &g,\n                        pan.y,\n                        pan.bottom(),\n                        &[(0.0, Color::black(0.06)), (1.0, Color::black(0.10))],\n                    );\n                }\n                p.alpha = base;\n                // (p563: the edge can be dragged: a line shows while the pointer is on it)\n", 'p595 src/launcher/siri.rs 2')
    hunk('src/launcher/siri.rs', '    let light = crate::gfx::grey_flip();\n    crate::gfx::set_grey_flip(false);\n    p.fill_rounded(r, rad, if light { Color::black(0.03) } else { Color::white(0.075) });\n    if let Some(g) = p.path(|b| {\n        b.rounded_rect(r, rad, true);\n        b.rounded_rect(r.inset(1.0), (rad - 1.0).max(0.0), false);\n    }) {\n        let stops: &[(f32, Color)] = if light {\n            &[(0.0, Color::black(0.06)), (0.5, Color::black(0.07)), (1.0, Color::black(0.11))]\n        } else {\n            &[\n                (0.0, Color::white(0.15)),\n                (0.3, Color::white(0.05)),\n                (0.7, Color::white(0.05)),\n                (1.0, Color::white(0.11)),\n            ]\n        };\n        p.fill_geometry_vgrad(&g, r.y, r.bottom(), stops);\n    }\n    crate::gfx::set_grey_flip(light);\n}\n', "    let light = crate::gfx::grey_flip();\n    crate::gfx::set_grey_flip(false);\n    p.fill_rounded(r, rad, if light { Color::black(0.03) } else { Color::white(0.075) });\n    // p595: dark, the Control Center's rim\n    if !light {\n        crate::menubar::cc_rim(p, r, rad);\n    } else if let Some(g) = p.path(|b| {\n        b.rounded_rect(r, rad, true);\n        b.rounded_rect(r.inset(1.0), (rad - 1.0).max(0.0), false);\n    }) {\n        p.fill_geometry_vgrad(\n            &g,\n            r.y,\n            r.bottom(),\n            &[(0.0, Color::black(0.06)), (0.5, Color::black(0.07)), (1.0, Color::black(0.11))],\n        );\n    }\n    crate::gfx::set_grey_flip(light);\n}\n", 'p595 src/launcher/siri.rs 3')
    hunk('src/menubar.rs', '}\n/// How dark the glass over the live blur is (menus, the control center, its widgets).\nconst GLASS_A: f32 = 0.17;\n/// No lit rims round the glass (a clean Apple edge).\nconst NO_RIMS: bool = true;\n/// Processor and memory use of the whole computer, in percent (read once a second).\nstatic CPU_PCT: AtomicI32 = AtomicI32::new(0);\nstatic RAM_PCT: AtomicI32 = AtomicI32::new(0);\n', '}\n/// How dark the glass over the live blur is (menus, the control center, its widgets).\nconst GLASS_A: f32 = 0.17;\n/// Processor and memory use of the whole computer, in percent (read once a second).\nstatic CPU_PCT: AtomicI32 = AtomicI32::new(0);\nstatic RAM_PCT: AtomicI32 = AtomicI32::new(0);\n', 'p595 src/menubar.rs 1')
    hunk('src/menubar.rs', '    p.stroke_rounded_lit_from(r.inset(0.75), (rad - 0.75).max(0.0), 1.5, &THICK_TOPBOT, lx, ly);\n}\n\n/// A Control Center tile being held swells: its rim is drawn swollen with it (by the rims), not here.\nfn swollen(r: Rect) -> bool {\n    CC_BULGE.lock().ok().and_then(|g| g.iter().find(|(q, _)| *q == r).map(|(_, k)| (*k - 1.0).abs() > 0.0005))\n', '    p.stroke_rounded_lit_from(r.inset(0.75), (rad - 0.75).max(0.0), 1.5, &THICK_TOPBOT, lx, ly);\n}\n\n/// p595: the Control Center\'s own rim, for every piece of glass in the app. It is the very code the Control Center\'s\n/// tiles draw with (`thick_rim`: with the macOS 26 look off, `thick_edge`), drawn full width as the Control Center draws\n/// it (its "full rims", p568) instead of the thinner rim everything else had since 564. With the thick look off, the\n/// clear glass\'s thin dim edge, as the tiles have then.\npub(crate) fn cc_rim(p: &Painter, r: Rect, rad: f32) {\n    let was = crate::gfx::full_rims();\n    crate::gfx::set_full_rims(true);\n    if thick_glass() {\n        thick_rim(p, r, rad);\n    } else {\n        p.stroke_rounded(r.inset(0.5), (rad - 0.5).max(0.0), 1.0, Color::white(0.07));\n    }\n    crate::gfx::set_full_rims(was);\n}\n\n/// A Control Center tile being held swells: its rim is drawn swollen with it (by the rims), not here.\nfn swollen(r: Rect) -> bool {\n    CC_BULGE.lock().ok().and_then(|g| g.iter().find(|(q, _)| *q == r).map(|(_, k)| (*k - 1.0).abs() > 0.0005))\n', 'p595 src/menubar.rs 2')
    hunk('src/menubar.rs', '        }\n    }\n    // (the thick look: its own rim instead of the thin edge)\n    if thick_glass() {\n        if !swollen(r) {\n            thick_rim(p, r, rad);\n        }\n        return;\n    }\n', "        }\n    }\n    // (the thick look: its own rim instead of the thin edge)\n    // (p595: the Control Center's rim, full width wherever it is)\n    if thick_glass() {\n        if !swollen(r) {\n            cc_rim(p, r, rad);\n        }\n        return;\n    }\n", 'p595 src/menubar.rs 3')
    hunk('src/menubar.rs', '    // a soft band of light just inside the rim (top left and bottom right), so it reads as thick glass\n    if thick_glass() {\n        if !swollen(r) {\n            thick_rim(p, r, rad);\n        }\n    } else if CC_RIMS.load(Ordering::Relaxed) {\n        lit_edge(p, r.inset(2.5), (rad - 2.5).max(0.0), 3.5, &LIT_SOFT);\n', '    // a soft band of light just inside the rim (top left and bottom right), so it reads as thick glass\n    if thick_glass() {\n        if !swollen(r) {\n            cc_rim(p, r, rad);\n        }\n    } else if CC_RIMS.load(Ordering::Relaxed) {\n        lit_edge(p, r.inset(2.5), (rad - 2.5).max(0.0), 3.5, &LIT_SOFT);\n', 'p595 src/menubar.rs 4')
    hunk('src/menubar.rs', "    (1.00, Color::rgba(1.0, 1.0, 1.0, 0.48)),\n];\n\nfn rim(p: &Painter, r: Rect, rad: f32) {\n    if NO_RIMS {\n        return;\n    }\n    lit_edge(p, r.inset(0.5), (rad - 0.5).max(0.0), 1.5, &LIT);\n}\n\n/// A glass edge's light: from the pointer (the setting), else at the top left and the bottom right corners.\nfn lit_edge(p: &Painter, r: Rect, rad: f32, w: f32, stops: &[(f32, Color)]) {\n    match crate::gfx::pointer().filter(|_| crate::glasscap::light_follow()) {\n", "    (1.00, Color::rgba(1.0, 1.0, 1.0, 0.48)),\n];\n\n/// A glass edge's light: from the pointer (the setting), else at the top left and the bottom right corners.\nfn lit_edge(p: &Painter, r: Rect, rad: f32, w: f32, stops: &[(f32, Color)]) {\n    match crate::gfx::pointer().filter(|_| crate::glasscap::light_follow()) {\n", 'p595 src/menubar.rs 5')
    hunk('src/menubar.rs', "                &[(0.0, Color::white(0.07)), (0.4, Color::white(0.035)), (1.0, Color::white(0.025))],\n            );\n        }\n        // (the thick look's rim on the frosted lists too)\n        if thick_glass() {\n            thick_rim(p, panel, MENU_R);\n        }\n        rim(p, panel, MENU_R);\n    }\n    // (Apple's interactive light: a soft glow under the pointer across the menu, brighter while it is pressed)\n    if let Some((lx, ly)) = crate::gfx::pointer() {\n", "                &[(0.0, Color::white(0.07)), (0.4, Color::white(0.035)), (1.0, Color::white(0.025))],\n            );\n        }\n        // (the thick look's rim on the frosted lists too: p595, the Control Center's)\n        if thick_glass() {\n            cc_rim(p, panel, MENU_R);\n        }\n    }\n    // (Apple's interactive light: a soft glow under the pointer across the menu, brighter while it is pressed)\n    if let Some((lx, ly)) = crate::gfx::pointer() {\n", 'p595 src/menubar.rs 6')
    hunk('src/menubar.rs', "            );\n        }\n    }\n    // (the thick look's rim on the notification center's widgets)\n    if thick_glass() && !swollen(r) {\n        thick_rim(p, r, 36.0);\n    }\n    match w {\n        Wid::Calendar => match sz {\n", "            );\n        }\n    }\n    // (the thick look's rim on the notification center's widgets: p595, the Control Center's)\n    if thick_glass() && !swollen(r) {\n        cc_rim(p, r, 36.0);\n    }\n    match w {\n        Wid::Calendar => match sz {\n", 'p595 src/menubar.rs 7')
    hunk('src/menubar.rs', '        );\n        let gear = Rect::new(win_w - 174.7, y, 29.3, 29.3);\n        p.fill_circle(gear.cx(), gear.cy(), 14.65, Color::rgba(0.0, 0.0, 0.0, 0.30));\n        rim(p, gear, 14.65);\n        p.icon(Icon::Settings, gear.center_square(17.0), white);\n        lay.hits.push((gear, Hit::Gear));\n        end = y + 29.3;\n', '        );\n        let gear = Rect::new(win_w - 174.7, y, 29.3, 29.3);\n        p.fill_circle(gear.cx(), gear.cy(), 14.65, Color::rgba(0.0, 0.0, 0.0, 0.30));\n        cc_rim(p, gear, 14.65);\n        p.icon(Icon::Settings, gear.center_square(17.0), white);\n        lay.hits.push((gear, Hit::Gear));\n        end = y + 29.3;\n', 'p595 src/menubar.rs 8')
    hunk('src/openwith.rs', '                    ],\n                );\n            }\n            p.stroke_rounded(\n                card.inset(0.5),\n                CARD_R - 0.5,\n                1.0,\n                if dark { Color::white(0.13) } else { Color::rgba(0.0, 0.0, 0.0, 0.10) },\n            );\n            let mut y = card.y + 20.0;\n            if let Some(img) = file_icon.as_ref() {\n                p.image(img, Rect::new(cx - FILE_ICON * 0.5, y, FILE_ICON, FILE_ICON), 6.0, 1.0);\n', "                    ],\n                );\n            }\n            // p595: dark, the Control Center's rim (its light would not show on a light card)\n            if dark {\n                crate::menubar::cc_rim(&p, card, CARD_R);\n            } else {\n                p.stroke_rounded(card.inset(0.5), CARD_R - 0.5, 1.0, Color::rgba(0.0, 0.0, 0.0, 0.10));\n            }\n            let mut y = card.y + 20.0;\n            if let Some(img) = file_icon.as_ref() {\n                p.image(img, Rect::new(cx - FILE_ICON * 0.5, y, FILE_ICON, FILE_ICON), 6.0, 1.0);\n", 'p595 src/openwith.rs 1')
    hunk('src/openwith.rs', '            // the list: an inset well, the picked app blue as macOS picks\n            list_r = Rect::new(card.x + PAD, y, inner, list_h + 8.0);\n            p.fill_rounded(list_r, 10.0, if dark { Color::white(0.06) } else { Color::rgba(0.0, 0.0, 0.0, 0.045) });\n            p.stroke_rounded(\n                list_r.inset(0.5),\n                9.5,\n                1.0,\n                if dark { Color::white(0.08) } else { Color::rgba(0.0, 0.0, 0.0, 0.06) },\n            );\n            let rows_box = Rect::new(list_r.x + 4.0, list_r.y + 4.0, list_r.w - 8.0, list_h);\n            p.push_clip(rows_box);\n            for (i, row) in rows.iter().enumerate() {\n', '            // the list: an inset well, the picked app blue as macOS picks\n            list_r = Rect::new(card.x + PAD, y, inner, list_h + 8.0);\n            p.fill_rounded(list_r, 10.0, if dark { Color::white(0.06) } else { Color::rgba(0.0, 0.0, 0.0, 0.045) });\n            if dark {\n                crate::menubar::cc_rim(&p, list_r, 10.0);\n            } else {\n                p.stroke_rounded(list_r.inset(0.5), 9.5, 1.0, Color::rgba(0.0, 0.0, 0.0, 0.06));\n            }\n            let rows_box = Rect::new(list_r.x + 4.0, list_r.y + 4.0, list_r.w - 8.0, list_h);\n            p.push_clip(rows_box);\n            for (i, row) in rows.iter().enumerate() {\n', 'p595 src/openwith.rs 2')
    hunk('src/openwith.rs', '                    )\n                };\n                p.fill_rounded(r, BTN_H * 0.5, fill);\n                if primary {\n                    p.stroke_rounded(r.inset(0.5), BTN_H * 0.5 - 0.5, 1.0, Color::white(0.18));\n                }\n                p.text(label, r, &TextStyle::new(13.0, txt).medium().center());\n', "                    )\n                };\n                p.fill_rounded(r, BTN_H * 0.5, fill);\n                if dark {\n                    // p595: the Control Center's rim on every button\n                    crate::menubar::cc_rim(&p, r, BTN_H * 0.5);\n                } else if primary {\n                    p.stroke_rounded(r.inset(0.5), BTN_H * 0.5 - 0.5, 1.0, Color::white(0.18));\n                }\n                p.text(label, r, &TextStyle::new(13.0, txt).medium().center());\n", 'p595 src/openwith.rs 3')

group("595", p595_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p595 could not apply:", n)
    print("!! Nothing was changed (595 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p595 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.595"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p595_notes.md <<'NOTES'
# Dynamic Notch 3.0.595

- Every piece of glass in the app now has Control Center's rim: a band of light along the top and bottom edges, a
  thin dark line down the sides, and a soft shadow just outside. It's the very same code Control Center draws with,
  not a look-alike, so they always match. If you change the macOS 26 look or the thick look in Settings, everything
  follows Control Center together.
- Why they looked different before: Control Center drew its rim lines at full width, and everywhere else drew the
  same rim at about half width (a change from update 564). Now everything uses the full width.
- It's on: the dock, its right-click menu and its name labels; the menu bar's lists and the notification center's
  widgets and gear button; desktop widgets and their buttons; the volume pop-up and the app switcher; the launcher's
  search bar, results panel, filter chips, Show Results button and round buttons; Siri's card and its buttons; the
  Siri window, its side list, Ask Siri box, chat cards and buttons; Quick Look; alerts and Open With (in dark mode);
  and the clipboard bar.
- The launcher's glass also gets the thin line Windows draws under Control Center's glass.
- Control Center itself is unchanged: same rims, same code.
- Left as they were: selection and focus outlines, the dark tiles behind launcher icons (they match your reference
  icon), picture and screenshot frames, and light mode's edges. Control Center's rim is made of light, so it wouldn't
  show on a white window.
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
{ echo "Update $V"; echo; cat /tmp/p595_notes.md; } > /tmp/p595_msg.txt
git commit -q -F /tmp/p595_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p595_rel && mkdir -p /tmp/p595_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p595_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p595_rel/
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
  gh release upload "v$V" /tmp/p595_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p595_notes.md && REL=1
else
  gh release create "v$V" /tmp/p595_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p595_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 595 built"
EOF
