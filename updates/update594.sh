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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut" "p588: the rim light" "p589: as Apple's, measured close up" "p590: a grey as it shows now" "p591: Siri's card rounder" "p592: Siri's card with half the smoothing" "p593: the tile every icon in the launcher sits on" "p594: (x, y) is where the outline already is"; do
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
rm -rf /tmp/p594_bak && mkdir -p /tmp/p594_bak
cp -r src /tmp/p594_bak/src
cp Cargo.toml /tmp/p594_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p594_bak/Cargo.lock
restore() {
  [ -d /tmp/p594_bak/src ] && rm -rf src && cp -r /tmp/p594_bak/src src
  cp /tmp/p594_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p594_bak/Cargo.lock ] && cp /tmp/p594_bak/Cargo.lock Cargo.lock
  echo "!! update 594 was undone, your files are as they were"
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
    # (already in: this part of 594 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS593 = "p593: the tile every icon in the launcher sits on" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS593 = False
if not HAS593:
    print("!! Update 593 isn't in your files yet. Run the 593 block first, then this one.")
    sys.exit(1)

# ====================== update 594 ======================
def p594_all():
    hunk('src/gfx/mod.rs', '                sink: sink.clone(),\n                open: std::cell::Cell::new(false),\n                smoothing: self.smoothing.clamp(0.0, 1.0),\n            };\n            build(&b);\n            b.finish();\n', '                sink: sink.clone(),\n                open: std::cell::Cell::new(false),\n                smoothing: self.smoothing.clamp(0.0, 1.0),\n                at: std::cell::Cell::new((0.0, 0.0)),\n                from: std::cell::Cell::new((0.0, 0.0)),\n            };\n            build(&b);\n            b.finish();\n', 'p594 src/gfx/mod.rs 1')
    hunk('src/gfx/mod.rs', '        piece(&pics[1].0, [xr, y0, x1, yt], [n - rw, 0.0, n, th]);\n        piece(&pics[2].0, [x0, yb, xl, y1], [0.0, n - bh, lw, n]);\n        piece(&pics[3].0, [xr, yb, x1, y1], [n - rw, n - bh, n, n]);\n        piece(&pics[0].0, [xl, y0, xr, yt], [c, 0.0, c + 1.0, th]);\n        piece(&pics[2].0, [xl, yb, xr, y1], [c, n - bh, c + 1.0, n]);\n        piece(&pics[0].0, [x0, yt, xl, yb], [0.0, c, lw, c + 1.0]);\n        piece(&pics[1].0, [xr, yt, x1, yb], [n - rw, c, n, c + 1.0]);\n    }\n\n    /// p565: a round lens of clear glass over what is already drawn in the window, centred at (`cx`, `cy`), `rad` its\n', "        piece(&pics[1].0, [xr, y0, x1, yt], [n - rw, 0.0, n, th]);\n        piece(&pics[2].0, [x0, yb, xl, y1], [0.0, n - bh, lw, n]);\n        piece(&pics[3].0, [xr, yb, x1, y1], [n - rw, n - bh, n, n]);\n        // p594: each edge from three of its middle columns (or rows), all the same (the picture reaches two px past\n        // the corner's curve), smoothed as the corners are: so the edge and the corners come out of the same filter and\n        // meet with no step in their light whether or not the glass lies on whole pixels (from one column, copied\n        // as it was, the edge kept its light at full strength where a corner drawn between pixels lost some)\n        piece(&pics[0].0, [xl, y0, xr, yt], [c - 1.0, 0.0, c + 2.0, th]);\n        piece(&pics[2].0, [xl, yb, xr, y1], [c - 1.0, n - bh, c + 2.0, n]);\n        piece(&pics[0].0, [x0, yt, xl, yb], [0.0, c - 1.0, lw, c + 2.0]);\n        piece(&pics[1].0, [xr, yt, x1, yb], [n - rw, c - 1.0, n, c + 2.0]);\n    }\n\n    /// p565: a round lens of clear glass over what is already drawn in the window, centred at (`cx`, `cy`), `rad` its\n", 'p594 src/gfx/mod.rs 2')
    hunk('src/gfx/mod.rs', "    open: std::cell::Cell<bool>,\n    /// p592: the painter's smoothing for smooth corners.\n    smoothing: f32,\n}\n\nimpl PathBuilder {\n    pub fn move_to(&self, x: f32, y: f32) {\n        unsafe {\n            if self.open.get() {\n", "    open: std::cell::Cell<bool>,\n    /// p592: the painter's smoothing for smooth corners.\n    smoothing: f32,\n    /// p594: where the outline has got to (see `here`), and where it began (see `end`).\n    at: std::cell::Cell<(f32, f32)>,\n    from: std::cell::Cell<(f32, f32)>,\n}\n\nimpl PathBuilder {\n    /// p594: (x, y) is where the outline already is. A piece that goes nowhere is left out: Direct2D works out the soft\n    /// edge from each piece's direction, and one of no length has none, so the edge came out bent where it sat (a\n    /// capsule's round ends a part of a pixel higher than its flat middle, and the bottom edge's softness sloping off).\n    fn here(&self, x: f32, y: f32) -> bool {\n        let (ax, ay) = self.at.get();\n        // (a hundredth of a dip: far too little to see, and more than the rounding of a far-off point)\n        self.open.get() && (x - ax).abs() < 0.01 && (y - ay).abs() < 0.01\n    }\n    /// p594: a piece's end, put exactly on the outline's start when it comes back there (rounding left it a hair off,\n    /// and the closing piece between was one of no length).\n    fn end(&self, x: f32, y: f32) -> (f32, f32) {\n        let (fx, fy) = self.from.get();\n        if self.open.get() && (x - fx).abs() < 0.01 && (y - fy).abs() < 0.01 {\n            (fx, fy)\n        } else {\n            (x, y)\n        }\n    }\n    pub fn move_to(&self, x: f32, y: f32) {\n        unsafe {\n            if self.open.get() {\n", 'p594 src/gfx/mod.rs 3')
    hunk('src/gfx/mod.rs', '            self.sink.BeginFigure(v2(x, y), D2D1_FIGURE_BEGIN_FILLED);\n        }\n        self.open.set(true);\n    }\n    pub fn line_to(&self, x: f32, y: f32) {\n        unsafe { self.sink.AddLine(v2(x, y)) }\n    }\n    /// Circular arc to (x, y).\n    pub fn arc_to(&self, x: f32, y: f32, radius: f32, clockwise: bool) {\n        unsafe {\n            self.sink.AddArc(&D2D1_ARC_SEGMENT {\n                point: v2(x, y),\n', '            self.sink.BeginFigure(v2(x, y), D2D1_FIGURE_BEGIN_FILLED);\n        }\n        self.open.set(true);\n        self.at.set((x, y));\n        self.from.set((x, y));\n    }\n    pub fn line_to(&self, x: f32, y: f32) {\n        let (x, y) = self.end(x, y);\n        if self.here(x, y) {\n            return;\n        }\n        unsafe { self.sink.AddLine(v2(x, y)) }\n        self.at.set((x, y));\n    }\n    /// Circular arc to (x, y).\n    pub fn arc_to(&self, x: f32, y: f32, radius: f32, clockwise: bool) {\n        let (x, y) = self.end(x, y);\n        if self.here(x, y) {\n            return;\n        }\n        self.at.set((x, y));\n        unsafe {\n            self.sink.AddArc(&D2D1_ARC_SEGMENT {\n                point: v2(x, y),\n', 'p594 src/gfx/mod.rs 4')
    hunk('src/gfx/mod.rs', '        }\n    }\n    pub fn arc_to_ex(&self, x: f32, y: f32, radius: f32, clockwise: bool, large: bool) {\n        unsafe {\n            self.sink.AddArc(&D2D1_ARC_SEGMENT {\n                point: v2(x, y),\n', '        }\n    }\n    pub fn arc_to_ex(&self, x: f32, y: f32, radius: f32, clockwise: bool, large: bool) {\n        let (x, y) = self.end(x, y);\n        if self.here(x, y) {\n            return;\n        }\n        self.at.set((x, y));\n        unsafe {\n            self.sink.AddArc(&D2D1_ARC_SEGMENT {\n                point: v2(x, y),\n', 'p594 src/gfx/mod.rs 5')
    hunk('src/gfx/mod.rs', '    }\n\n    pub fn cubic_to(&self, x1: f32, y1: f32, x2: f32, y2: f32, x: f32, y: f32) {\n        unsafe {\n            self.sink.AddBezier(&D2D1_BEZIER_SEGMENT { point1: v2(x1, y1), point2: v2(x2, y2), point3: v2(x, y) })\n        }\n    }\n    pub fn quad_to(&self, cx: f32, cy: f32, x: f32, y: f32) {\n        unsafe { self.sink.AddQuadraticBezier(&D2D1_QUADRATIC_BEZIER_SEGMENT { point1: v2(cx, cy), point2: v2(x, y) }) }\n    }\n    pub fn close(&self) {\n        if self.open.get() {\n', "    }\n\n    pub fn cubic_to(&self, x1: f32, y1: f32, x2: f32, y2: f32, x: f32, y: f32) {\n        // (p594: a curve of no length (a capsule's smooth corner has two) is left out, as a line of none is)\n        let (x, y) = self.end(x, y);\n        if self.here(x, y) && self.here(x1, y1) && self.here(x2, y2) {\n            return;\n        }\n        unsafe {\n            self.sink.AddBezier(&D2D1_BEZIER_SEGMENT { point1: v2(x1, y1), point2: v2(x2, y2), point3: v2(x, y) })\n        }\n        self.at.set((x, y));\n    }\n    pub fn quad_to(&self, cx: f32, cy: f32, x: f32, y: f32) {\n        let (x, y) = self.end(x, y);\n        if self.here(x, y) && self.here(cx, cy) {\n            return;\n        }\n        unsafe { self.sink.AddQuadraticBezier(&D2D1_QUADRATIC_BEZIER_SEGMENT { point1: v2(cx, cy), point2: v2(x, y) }) }\n        self.at.set((x, y));\n    }\n    pub fn close(&self) {\n        if self.open.get() {\n", 'p594 src/gfx/mod.rs 6')
    hunk('src/gfx/mod.rs', '        let path = f.as_ref()?.CreatePathGeometry().ok()?;\n        let sink = path.Open().ok()?;\n        sink.SetFillMode(D2D1_FILL_MODE_WINDING);\n        let b = PathBuilder { sink: sink.clone(), open: std::cell::Cell::new(false), smoothing: sm.clamp(0.0, 1.0) };\n        b.smooth_rounded_rect(r, rad);\n        b.finish();\n        sink.Close().ok()?;\n', '        let path = f.as_ref()?.CreatePathGeometry().ok()?;\n        let sink = path.Open().ok()?;\n        sink.SetFillMode(D2D1_FILL_MODE_WINDING);\n        let b = PathBuilder {\n            sink: sink.clone(),\n            open: std::cell::Cell::new(false),\n            smoothing: sm.clamp(0.0, 1.0),\n            at: std::cell::Cell::new((0.0, 0.0)),\n            from: std::cell::Cell::new((0.0, 0.0)),\n        };\n        b.smooth_rounded_rect(r, rad);\n        b.finish();\n        sink.Close().ok()?;\n', 'p594 src/gfx/mod.rs 7')
    hunk('src/gfx/mod.rs', "            pts.push((rad + rad * t.cos(), rad + rad * t.sin()));\n        }\n    }\n    cubic(&mut pts, e2, (0.0, p - a - b), (0.0, p - a), (0.0, p));\n    pts.push((0.0, far));\n    // -- the picture: the corner, plus one straight row and column, plus the other three corners mirrored\n    // (the picture reaches `o` px outside the shape too, so the edge's line is smooth there)\n    let o = (1.6 * px1).ceil() as usize;\n    let of = o as f32;\n    let cpx = (p.max(band + 3.0 * px1).ceil() as usize) + 2 + o;\n", "            pts.push((rad + rad * t.cos(), rad + rad * t.sin()));\n        }\n    }\n    cubic(&mut pts, e2, (0.0, p - a - b), (0.0, p - a), (0.0, p));\n    pts.push((0.0, far));\n    // (p594: points that repeat (a capsule's corner curves have no length) are dropped: a piece of no length has no\n    // direction, and the light worked out from it went dark there)\n    pts.dedup_by(|q, k| (q.0 - k.0).abs() < 1e-4 && (q.1 - k.1).abs() < 1e-4);\n    // -- the picture: the corner, plus one straight row and column, plus the other three corners mirrored\n    // (the picture reaches `o` px outside the shape too, so the edge's line is smooth there)\n    let o = (1.6 * px1).ceil() as usize;\n    let of = o as f32;\n    let cpx = (p.max(band + 3.0 * px1).ceil() as usize) + 2 + o;\n", 'p594 src/gfx/mod.rs 8')
    hunk('src/gfx/mod.rs', "            pts.push((rad + rad * t.cos(), rad + rad * t.sin()));\n        }\n    }\n    cubic(&mut pts, e2, (0.0, p - a - b), (0.0, p - a), (0.0, p));\n    pts.push((0.0, far));\n    // -- the picture: the corner, plus one straight row and column, plus the other three corners mirrored\n    // (the picture reaches `o` px outside the shape too, so the edge's line is smooth there)\n    let o = (1.6 * px1).ceil() as usize;\n    let of = o as f32;\n    // p582: how far along the outline each point is: from the end of the top edge's straight part (`s0`) round the curve\n", "            pts.push((rad + rad * t.cos(), rad + rad * t.sin()));\n        }\n    }\n    cubic(&mut pts, e2, (0.0, p - a - b), (0.0, p - a), (0.0, p));\n    pts.push((0.0, far));\n    // (p594: points that repeat (a capsule's corner curves have no length) are dropped: a piece of no length has no\n    // direction, and the light worked out from it went dark there)\n    pts.dedup_by(|q, k| (q.0 - k.0).abs() < 1e-4 && (q.1 - k.1).abs() < 1e-4);\n    // -- the picture: the corner, plus one straight row and column, plus the other three corners mirrored\n    // (the picture reaches `o` px outside the shape too, so the edge's line is smooth there)\n    let o = (1.6 * px1).ceil() as usize;\n    let of = o as f32;\n    // p582: how far along the outline each point is: from the end of the top edge's straight part (`s0`) round the curve\n", 'p594 src/gfx/mod.rs 9')
    hunk('src/launcher/mac27.rs', "}\n\n/// The icon in front of a result: the program's own icon (p593: on the user's dark tile, smaller, as on their reference\n/// icon), or a plain symbol on the same tile.\nfn glyph(p: &mut Painter, r: Rect, h: &Hit, img: Option<&ImageData>) {\n    // (a picture's preview stays a picture: it is not an icon)\n    if let (Some(i), true) = (img, h.kind == Kind::File && is_image(&h.path)) {\n        p.image(i, r, r.w * 0.22, 1.0);\n        return;\n    }\n    let inner = tile_under(p, r);\n    if h.kind == Kind::Folder {\n", "}\n\n/// The icon in front of a result: the program's own icon (p593: on the user's dark tile, smaller, as on their reference\n/// icon; p594: an app's own picture whole, without it), or a plain symbol on the same tile.\nfn glyph(p: &mut Painter, r: Rect, h: &Hit, img: Option<&ImageData>) {\n    // (a picture's preview stays a picture: it is not an icon)\n    if let (Some(i), true) = (img, h.kind == Kind::File && is_image(&h.path)) {\n        p.image(i, r, r.w * 0.22, 1.0);\n        return;\n    }\n    // p594: an app with a picture of its own (one in the dock-icons folder, or Siri's) brings its own background: it is\n    // drawn whole, as before 593, with no dark tile behind it; only Windows' plain icons sit on the tile\n    if h.kind == Kind::App {\n        if let Some(i) = img.filter(|i| !crate::dock::is_plain_icon(i.id)) {\n            p.image(i, r, 0.0, 1.0);\n            return;\n        }\n    }\n    let inner = tile_under(p, r);\n    if h.kind == Kind::Folder {\n", 'p594 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', '                    let c = Rect::new(cx - 68.0, shape.bottom() + 8.0 - 8.0 * (1.0 - k), 136.0, 30.0);\n                    p.alpha = base * a_find * k;\n                    let lk = lens_at(c.cx(), c.cy());\n                    p.fill_rounded(\n                        grow(c, 0.94 + 0.06 * pop(self.sp.ck)),\n                        15.0,\n                        Color::rgba(0.10, 0.10, 0.11, 0.85 - 0.55 * lk),\n                    );\n                    if lk > 0.01 {\n                        lit_rim(&mut p, c, 15.0, lk);\n                    }\n                    rim(&mut p, c, 15.0, 1.0);\n                    let sw = (self.sp.chip_at.elapsed().as_secs_f32() / 0.26).clamp(0.0, 1.0);\n                    let ic = 18.0;\n                    let slot = |i: usize| c.x + 9.0 + ic * 0.5 + i as f32 * ic * 0.62;\n', "                    let c = Rect::new(cx - 68.0, shape.bottom() + 8.0 - 8.0 * (1.0 - k), 136.0, 30.0);\n                    p.alpha = base * a_find * k;\n                    let lk = lens_at(c.cx(), c.cy());\n                    // (p594: the rim goes on the button as it pops, not on where it ends up)\n                    let g = grow(c, 0.94 + 0.06 * pop(self.sp.ck));\n                    p.fill_rounded(g, 15.0, Color::rgba(0.10, 0.10, 0.11, 0.85 - 0.55 * lk));\n                    if lk > 0.01 {\n                        lit_rim(&mut p, g, 15.0, lk);\n                    }\n                    // p594: a real rim, as the Control Center's glass has (a band of light along the top and the\n                    // bottom, a dark line down the ends, a breath of shadow outside), where it had only a hairline\n                    crate::menubar::thick_edge(&p, g, 15.0 * g.h / c.h);\n                    let sw = (self.sp.chip_at.elapsed().as_secs_f32() / 0.26).clamp(0.0, 1.0);\n                    let ic = 18.0;\n                    let slot = |i: usize| c.x + 9.0 + ic * 0.5 + i as f32 * ic * 0.62;\n", 'p594 src/launcher/mac27.rs 2')
    hunk('src/menubar.rs', '        tahoe_rim(p, r, rad);\n        return;\n    }\n    for (d, a) in [(1.0f32, 0.06f32), (2.2, 0.03)] {\n        p.stroke_rounded(r.expand(d - 0.5).translate(0.0, d * 0.35), rad + d - 0.5, 1.4, Color::black(a));\n    }\n', '        tahoe_rim(p, r, rad);\n        return;\n    }\n    thick_edge(p, r, rad);\n}\n\n/// p594: that edge whichever look is set (the launcher\'s "Show Results" button has it: a real rim, not a hairline).\npub(crate) fn thick_edge(p: &Painter, r: Rect, rad: f32) {\n    for (d, a) in [(1.0f32, 0.06f32), (2.2, 0.03)] {\n        p.stroke_rounded(r.expand(d - 0.5).translate(0.0, d * 0.35), rad + d - 0.5, 1.4, Color::black(a));\n    }\n', 'p594 src/menubar.rs 1')

group("594", p594_all)


bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p594 could not apply:", n)
    print("!! Nothing was changed (594 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p594 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.594"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p594_notes.md <<'NOTES'
# Dynamic Notch 3.0.594

- Fixed the rough edges on capsules: the launcher's filter chips (All, Apps, Folders, Web), the "Show Results" button,
  selection highlights and every other pill shape. Zoomed in, their round ends sat part of a pixel higher than their
  flat middle and the bottom edge's softness sloped off. The cause: the smooth-corner outline gave Windows' drawing
  engine pieces of zero length where a round end meets a flat edge, and it can't work out an edge direction from
  those. Every shape in the app is now built without them, so the fix reaches everything drawn with a rounded outline.
- The light rim on the glass meets its corners with no step: the straight edges now come out of the same filter as
  the corners, even while the glass is moving or scaling.
- Apps with icons of their own (the ones in your dock-icons folder, and Siri's) no longer get the dark tile behind
  them. They're drawn full size, as before 593. Windows' plain icons, files and folders keep the tile.
- The "Show Results" button has a real glass rim now (a band of light along the top and bottom and a dark line down
  the ends, like Control Center's glass) instead of a thin outline. The rim also grows with the button as it pops in.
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
{ echo "Update $V"; echo; cat /tmp/p594_notes.md; } > /tmp/p594_msg.txt
git commit -q -F /tmp/p594_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p594_rel && mkdir -p /tmp/p594_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p594_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p594_rel/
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
  gh release upload "v$V" /tmp/p594_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p594_notes.md && REL=1
else
  gh release create "v$V" /tmp/p594_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p594_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 594 built"
EOF
