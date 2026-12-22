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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files"; do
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
rm -rf /tmp/p585_bak && mkdir -p /tmp/p585_bak
cp -r src /tmp/p585_bak/src
cp Cargo.toml /tmp/p585_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p585_bak/Cargo.lock
restore() {
  [ -d /tmp/p585_bak/src ] && rm -rf src && cp -r /tmp/p585_bak/src src
  cp /tmp/p585_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p585_bak/Cargo.lock ] && cp /tmp/p585_bak/Cargo.lock Cargo.lock
  echo "!! update 585 was undone, your files are as they were"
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
    # (already in: this part of 585 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS584 = "p584: what a file is about" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS584 = False
if not HAS584:
    print("!! Update 584 isn't in your files yet. Run the 584 block first, then this one.")
    sys.exit(1)

# ====================== update 585 ======================
def p585_all():
    hunk('src/launcher/mac27.rs', "    (!out.is_empty()).then_some(out)\n}\n\n/// p584: the user's documents that are about `q` (best first): Windows' own search index, which has read inside Word\n/// files, PDFs, slides and the like in the user's folders, and then a look through the plain text files that are\n/// listed in `index`, for the words of the question. Each result: its name, its full path and a line from it.", '    (!out.is_empty()).then_some(out)\n}\n\n/// p585: files and folders in the user\'s own folder whose names hold every one of `words`, from Windows\' own search\n/// index (for the Siri window, which has no list of the files of its own). Each: its name, full path, and whether it\n/// is a folder.\nfn search_names(words: &[&str]) -> Vec<serde_json::Value> {\n    let like: Vec<String> = words\n        .iter()\n        .take(6)\n        .map(|w| {\n            let w: String = w.chars().filter(|c| !matches!(c, \'\\\'\' | \'"\' | \'%\' | \'[\' | \']\' | \'`\' | \'$\')).collect();\n            format!("System.FileName LIKE \'%{w}%\'")\n        })\n        .collect();\n    if like.is_empty() {\n        return Vec::new();\n    }\n    let cond = like.join(" AND ");\n    let script = format!(\n        r#"$ErrorActionPreference = \'Stop\'\n[Console]::OutputEncoding = [System.Text.Encoding]::UTF8\n$c = New-Object -ComObject ADODB.Connection\n$c.Open("Provider=Search.CollatorDSO;Extended Properties=\'Application=Windows\';")\n$scope = \'file:\' + $env:USERPROFILE.Replace(\'\\\',\'/\')\n$q = "SELECT TOP 20 System.ItemPathDisplay, System.ItemType FROM SYSTEMINDEX WHERE SCOPE=\'$scope\' AND {cond} AND NOT System.ItemPathDisplay LIKE \'%\\AppData\\%\' ORDER BY System.DateModified DESC"\n$rs = $c.Execute($q)\nwhile (-not $rs.EOF) {{\n  [Console]::Out.WriteLine([string]$rs.Fields.Item(0).Value + "`t" + [string]$rs.Fields.Item(1).Value)\n  $rs.MoveNext()\n}}\n"#\n    );\n    let mut out = Vec::new();\n    if let Ok(text) = ps_run(&script, 15) {\n        for line in text.lines() {\n            if line.starts_with("[errors]") {\n                break;\n            }\n            let (path, kind) = line.split_once(\'\\t\').unwrap_or((line, ""));\n            let path = path.trim();\n            if path.is_empty() || !Path::new(path).exists() {\n                continue;\n            }\n            let name = Path::new(path).file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();\n            let dir = kind.trim().eq_ignore_ascii_case("directory") || Path::new(path).is_dir();\n            out.push(serde_json::json!({ "name": name, "path": path, "is_folder": dir }));\n        }\n    }\n    out\n}\n\n/// p584: the user\'s documents that are about `q` (best first): Windows\' own search index, which has read inside Word\n/// files, PDFs, slides and the like in the user\'s folders, and then a look through the plain text files that are\n/// listed in `index`, for the words of the question. Each result: its name, its full path and a line from it.', 'p585 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', '            let words: Vec<&str> = q.split_whitespace().collect();\n            if words.is_empty() {\n                return serde_json::json!({ "error": "give some words to look for" });\n            }\n            let mut found: Vec<serde_json::Value> = Vec::new();\n            for pass in 0..2 {', '            let words: Vec<&str> = q.split_whitespace().collect();\n            if words.is_empty() {\n                return serde_json::json!({ "error": "give some words to look for" });\n            }\n            // p585: the Siri window has no list of the files: it asks Windows\' own search for the names instead\n            if index.is_empty() {\n                let found = search_names(&words);\n                return serde_json::json!({ "results": found });\n            }\n            let mut found: Vec<serde_json::Value> = Vec::new();\n            for pass in 0..2 {', 'p585 src/launcher/mac27.rs 2')
    hunk('src/launcher/mac27.rs', "    // p561: Siri's card: black over its top, then a long, deep fade (measured on Apple's: still dark at 40%)\n    // p584: and it stays dark under the words all the way down (the thinking dots and the newest answer sit low on\n    // the card, and a clear bottom let the window behind show through them as a smeared blur)\n    let soft = black_soft(0.95, 0.50, 0.97, floor.max(0.72 * card.clamp(0.0, 1.0)));\n    let at = |u: f32, st: &[(f32, f32)]| -> f32 {\n        for w in st.windows(2) {\n            if u <= w[1].0 {", "    // p561: Siri's card: black over its top, then a long, deep fade (measured on Apple's: still dark at 40%)\n    // p584: and it stays dark under the words all the way down (the thinking dots and the newest answer sit low on\n    // the card, and a clear bottom let the window behind show through them as a smeared blur)\n    // p585: the same dark all the way down: anything lighter let the window behind show through as blurred lines\n    let soft = black_soft(0.95, 0.50, 0.97, floor.max(0.95 * card.clamp(0.0, 1.0)));\n    let at = |u: f32, st: &[(f32, f32)]| -> f32 {\n        for w in st.windows(2) {\n            if u <= w[1].0 {", 'p585 src/launcher/mac27.rs 3')
    hunk('src/launcher/mac27.rs', "        p.fill_circle(cx, cy, rad, Color::white(0.05 * lk));\n        lens_rims(p, cx, cy, rad, lk);\n    }\n    // p584: lit like a bead of glass (see `button_body`), less so as it turns into a clear lens\n    if lk < 0.99 {\n        let a0 = p.alpha;\n        p.alpha = a0 * (1.0 - lk);\n        button_body(p, cx, cy, rad, false);\n        p.alpha = a0;\n    }\n    // its rim: the real glass edge (handed over to the lens's as it comes in)\n    p.glass_rim(r, rad, 0.85 * (1.0 - lk), GLASS_LIGHT);\n}", "        p.fill_circle(cx, cy, rad, Color::white(0.05 * lk));\n        lens_rims(p, cx, cy, rad, lk);\n    }\n    // its rim: the real glass edge (handed over to the lens's as it comes in)\n    p.glass_rim(r, rad, 0.85 * (1.0 - lk), GLASS_LIGHT);\n}", 'p585 src/launcher/mac27.rs 4')
    hunk('src/launcher/mac27.rs', "    let hk = lhov(p, Rect::centered(cx, cy, rad * 2.0, rad * 2.0));\n    p.fill_circle(cx, cy, rad, Color::white(0.10 + 0.07 * hk));\n    dome(p, cx, cy, rad, 1.0);\n    // p584: it sits a little above the card (a deeper shadow under it)\n    glass_shadow(p, cx, cy, rad, 0.30);\n}\n\n/// p566: the rim of a round glass button, as Apple's measure (macOS 27, the Siri panel's buttons): the button itself is", "    let hk = lhov(p, Rect::centered(cx, cy, rad * 2.0, rad * 2.0));\n    p.fill_circle(cx, cy, rad, Color::white(0.10 + 0.07 * hk));\n    dome(p, cx, cy, rad, 1.0);\n    glass_shadow(p, cx, cy, rad, 0.16);\n}\n\n/// p566: the rim of a round glass button, as Apple's measure (macOS 27, the Siri panel's buttons): the button itself is", 'p585 src/launcher/mac27.rs 5')
    hunk('src/launcher/mac27.rs', "    }\n    let base = p.alpha;\n    p.alpha = base * k.min(1.0);\n    // p584: the body is lit like a bead of glass (macOS 27's round buttons): light pooled under the top edge, a soft\n    // shade toward the bottom, and a narrow glint of light just inside the top\n    button_body(p, cx, cy, rad, light);\n    if let Some(g) = p.path(|b| {\n        b.circle(cx, cy, rad, true);\n        b.circle(cx, cy, (rad - 1.0).max(0.5), false);", '    }\n    let base = p.alpha;\n    p.alpha = base * k.min(1.0);\n    if let Some(g) = p.path(|b| {\n        b.circle(cx, cy, rad, true);\n        b.circle(cx, cy, (rad - 1.0).max(0.5), false);', 'p585 src/launcher/mac27.rs 6')
    hunk('src/launcher/mac27.rs', "        p.fill_geometry_vgrad(&g, cy - rad, cy + rad, stops);\n    }\n    p.alpha = base;\n}\n\n/// p584: what makes a round button look 3D, as macOS 27's: a soft glow of light inside its upper half, a little shade\n/// in its lower half, and a thin bright crescent just under its top edge. A few plain fills (nothing at rest).\npub(super) fn button_body(p: &mut Painter, cx: f32, cy: f32, rad: f32, light: bool) {\n    if rad < 3.0 {\n        return;\n    }\n    if let Some(g) = p.path(|b| b.circle(cx, cy, rad - 0.5, true)) {\n        let stops: &[(f32, Color)] = if light {\n            &[\n                (0.0, Color::white(0.55)),\n                (0.45, Color::white(0.0)),\n                (0.75, Color::black(0.0)),\n                (1.0, Color::black(0.06)),\n            ]\n        } else {\n            &[\n                (0.0, Color::white(0.13)),\n                (0.38, Color::white(0.035)),\n                (0.6, Color::black(0.0)),\n                (1.0, Color::black(0.16)),\n            ]\n        };\n        p.fill_geometry_vgrad(&g, cy - rad, cy + rad, stops);\n    }\n    // the glint: a thin crescent of light under the top edge (the outer circle less one dropped a little lower)\n    if let Some(g) = p.path(|b| {\n        b.circle(cx, cy, rad - 1.2, true);\n        b.circle(cx, cy + rad * 0.16, rad - 1.0, false);\n    }) {\n        let a = if light { 0.75 } else { 0.22 };\n        p.fill_geometry_vgrad(&g, cy - rad, cy, &[(0.0, Color::white(a)), (0.6, Color::white(0.0))]);\n    }\n}\n\n/// p566: a faint shadow under a round button, outside it only (a thin crescent below it), `a` how dark.", '        p.fill_geometry_vgrad(&g, cy - rad, cy + rad, stops);\n    }\n    p.alpha = base;\n}\n\n/// p566: a faint shadow under a round button, outside it only (a thin crescent below it), `a` how dark.', 'p585 src/launcher/mac27.rs 7')
    hunk('src/launcher/mac27.rs', '                    const LR: f32 = 18.0;\n                    const BAR: f32 = 38.0;\n                    p.shadow(c, LR, 0.55);\n                    p.fill_rounded(c, LR, Color::rgba(1.0, 1.0, 1.0, 1.0));\n                    let clipped = p.push_round_clip(c, LR);\n                    // the bar at the top: a light grey strip with a hairline under it\n                    p.fill_rect(Rect::new(c.x, c.y, c.w, BAR), Color::rgba(0.925, 0.925, 0.93, 1.0));\n                    p.fill_rect(Rect::new(c.x, c.y + BAR - 0.5, c.w, 0.5), Color::rgba(0.0, 0.0, 0.0, 0.12));\n                    let ink = Color::rgba(0.11, 0.11, 0.12, 1.0);\n                    let dim = Color::rgba(0.42, 0.42, 0.45, 1.0);\n                    let close = Rect::centered(c.x + 20.0, c.y + BAR * 0.5, 14.0, 14.0);\n                    p.fill_rounded(close, 7.0, Color::rgba(0.0, 0.0, 0.0, 0.13));\n                    p.icon(Icon::Close, close.inset(3.5), Color::rgba(0.0, 0.0, 0.0, 0.62));\n                    hot.close = close.expand(7.0);\n                    let ow_st = TextStyle::new(11.5, ink).center();\n                    let (ow_w, _) = p.measure(&look.open_with, &ow_st);\n                    let open = Rect::new(c.right() - 14.0 - (ow_w + 22.0), c.y + 8.0, ow_w + 22.0, BAR - 16.0);\n                    p.fill_rounded(open, open.h * 0.5, Color::rgba(1.0, 1.0, 1.0, 1.0));\n                    p.stroke_rounded(open, open.h * 0.5, 0.75, Color::rgba(0.0, 0.0, 0.0, 0.16));\n                    p.text(&look.open_with, open, &ow_st);\n                    hot.chip = open;\n                    let name_x = close.right() + 10.0;', "                    const LR: f32 = 18.0;\n                    const BAR: f32 = 38.0;\n                    p.shadow(c, LR, 0.55);\n                    p.fill_rounded(c, LR, Color::rgba(0.118, 0.118, 0.125, 1.0));\n                    let clipped = p.push_round_clip(c, LR);\n                    // the bar at the top: a light grey strip with a hairline under it\n                    p.fill_rect(Rect::new(c.x, c.y, c.w, BAR), Color::rgba(0.17, 0.17, 0.18, 1.0));\n                    p.fill_rect(Rect::new(c.x, c.y + BAR - 0.5, c.w, 0.5), Color::rgba(0.0, 0.0, 0.0, 0.55));\n                    // p585: dark, as Quick Look in macOS's dark mode (a light page read as a glaring empty space)\n                    let ink = Color::rgba(0.92, 0.92, 0.93, 1.0);\n                    let dim = Color::rgba(0.60, 0.60, 0.63, 1.0);\n                    let close = Rect::centered(c.x + 20.0, c.y + BAR * 0.5, 14.0, 14.0);\n                    p.fill_rounded(close, 7.0, Color::white(0.16));\n                    p.icon(Icon::Close, close.inset(3.5), Color::white(0.75));\n                    hot.close = close.expand(7.0);\n                    let ow_st = TextStyle::new(11.5, ink).center();\n                    let (ow_w, _) = p.measure(&look.open_with, &ow_st);\n                    let open = Rect::new(c.right() - 14.0 - (ow_w + 22.0), c.y + 8.0, ow_w + 22.0, BAR - 16.0);\n                    p.fill_rounded(open, open.h * 0.5, Color::white(0.12));\n                    p.stroke_rounded(open, open.h * 0.5, 0.75, Color::white(0.14));\n                    p.text(&look.open_with, open, &ow_st);\n                    hot.chip = open;\n                    let name_x = close.right() + 10.0;", 'p585 src/launcher/mac27.rs 8')
    hunk('src/launcher/mac27.rs', '                    p.text(&logic::mid(&look.name, 40), tr, &TextStyle::new(12.5, ink).semibold());\n                    let area = Rect::new(c.x + 14.0, c.y + BAR + 12.0, c.w - 28.0, c.h - BAR - 12.0 - 14.0);\n                    hot.area = area;\n                    // (the page is white: only the 3D model and the video sit on a dark plate)\n                    let plate = |_p: &mut Painter| {};\n                    let dark_plate = |p: &mut Painter| {\n                        p.fill_rounded(area, 12.0, Color::rgba(0.10, 0.10, 0.11, 1.0));', '                    p.text(&logic::mid(&look.name, 40), tr, &TextStyle::new(12.5, ink).semibold());\n                    let area = Rect::new(c.x + 14.0, c.y + BAR + 12.0, c.w - 28.0, c.h - BAR - 12.0 - 14.0);\n                    hot.area = area;\n                    // (the page is dark; the 3D model and the video sit on a plate a shade darker)\n                    let plate = |_p: &mut Painter| {};\n                    let dark_plate = |p: &mut Painter| {\n                        p.fill_rounded(area, 12.0, Color::rgba(0.10, 0.10, 0.11, 1.0));', 'p585 src/launcher/mac27.rs 9')
    hunk('src/launcher/mac27.rs', '                                p.icon(\n                                    ic,\n                                    Rect::centered(x + 12.0, y + 14.0, 18.0, 18.0),\n                                    if *dir {\n                                        Color::rgba(0.20, 0.50, 0.95, 1.0)\n                                    } else {\n                                        Color::rgba(0.0, 0.0, 0.0, 0.50)\n                                    },\n                                );\n                                p.text(&logic::mid(name, 24), Rect::new(x + 30.0, y, colw - 36.0, 28.0), &st);\n                            }', '                                p.icon(\n                                    ic,\n                                    Rect::centered(x + 12.0, y + 14.0, 18.0, 18.0),\n                                    if *dir { Color::rgba(0.20, 0.50, 0.95, 1.0) } else { Color::white(0.55) },\n                                );\n                                p.text(&logic::mid(name, 24), Rect::new(x + 30.0, y, colw - 36.0, 28.0), &st);\n                            }', 'p585 src/launcher/mac27.rs 10')
    hunk('src/launcher/mac27.rs', '                                    if r.bottom() >= inner.y - 20.0 && r.y <= inner.bottom() {\n                                        match pg {\n                                            Some(img) => p.image(img, r, 4.0, 1.0),\n                                            None => p.fill_rounded(r, 4.0, Color::rgba(0.0, 0.0, 0.0, 0.06)),\n                                        }\n                                        p.text(\n                                            &format!("{} of {}", i + 1, pdf.total),', '                                    if r.bottom() >= inner.y - 20.0 && r.y <= inner.bottom() {\n                                        match pg {\n                                            Some(img) => p.image(img, r, 4.0, 1.0),\n                                            None => p.fill_rounded(r, 4.0, Color::white(0.06)),\n                                        }\n                                        p.text(\n                                            &format!("{} of {}", i + 1, pdf.total),', 'p585 src/launcher/mac27.rs 11')
    hunk('src/launcher/mac27.rs', '                    if last && done {\n                        // copy and ask again, under the newest answer\n                        let cp = Rect::centered(area.x + 12.0, y + 17.0, 22.0, 22.0);\n                        // (in a faint capsule, as the share and more buttons are in macOS 27)\n                        p.fill_rounded(Rect::new(area.x - 4.0, y + 3.0, 66.0, 28.0), 14.0, Color::white(0.06));\n                        let ag = Rect::centered(area.x + 46.0, y + 17.0, 22.0, 22.0);\n                        // copied: the icon turns into a tick that pops in, and back after a moment\n                        let ca = btn_age("copy");\n                        let tick = (ca / 0.18).clamp(0.0, 1.0) * (1.0 - ((ca - 1.1) / 0.3).clamp(0.0, 1.0));', '                    if last && done {\n                        // copy and ask again, under the newest answer\n                        let cp = Rect::centered(area.x + 12.0, y + 17.0, 22.0, 22.0);\n                        // p585: each on a round button of liquid glass (it bends what is under it)\n                        let ag = Rect::centered(area.x + 46.0, y + 17.0, 22.0, 22.0);\n                        card_btn(&mut p, cp.cx(), cp.cy(), 15.0);\n                        card_btn(&mut p, ag.cx(), ag.cy(), 15.0);\n                        // copied: the icon turns into a tick that pops in, and back after a moment\n                        let ca = btn_age("copy");\n                        let tick = (ca / 0.18).clamp(0.0, 1.0) * (1.0 - ((ca - 1.1) / 0.3).clamp(0.0, 1.0));', 'p585 src/launcher/mac27.rs 12')
    hunk('src/launcher/mac27.rs', '                p.fill_rounded(inp, 20.0, Color::white(0.10));\n                rim(&mut p, inp, 20.0, 0.5);\n                let plus = Rect::centered(c.x + 32.0, iy, 36.0, 36.0);\n                disc(&mut p, g_img, g_whole, c.right() - 32.0, iy, 18.0 * bk);\n                // (p563: and lit like a dome, so it looks 3D)\n                dome(&mut p, c.right() - 32.0, iy, 18.0 * bk, 1.0);\n                if !mini_on {\n                    hot.plus = plus.expand(4.0);\n                    disc(&mut p, g_img, g_whole, plus.cx(), plus.cy(), 18.0 * bk);\n                    dome(&mut p, plus.cx(), plus.cy(), 18.0 * bk, 1.0);\n                    // attach: the plus turns a quarter round as the files are picked\n                    let pa = btn_age("plus");\n                    let turn = if pa < 0.45 {', '                p.fill_rounded(inp, 20.0, Color::white(0.10));\n                rim(&mut p, inp, 20.0, 0.5);\n                let plus = Rect::centered(c.x + 32.0, iy, 36.0, 36.0);\n                // p585: liquid glass: the button bends what is under it (as the close and expand buttons do)\n                card_btn(&mut p, c.right() - 32.0, iy, 18.0 * bk);\n                if !mini_on {\n                    hot.plus = plus.expand(4.0);\n                    card_btn(&mut p, plus.cx(), plus.cy(), 18.0 * bk);\n                    // attach: the plus turns a quarter round as the files are picked\n                    let pa = btn_age("plus");\n                    let turn = if pa < 0.45 {', 'p585 src/launcher/mac27.rs 13')
    hunk('src/launcher/siri.rs', '            provs,\n            q,\n            history,\n            Vec::new(),\n            false,\n            atts,\n        );\n        self.pending = Some(Pending { shared, seq: self.seq, cancel });', "            provs,\n            q,\n            history,\n            // p585: the Siri window can do what the launcher's Siri does: look through the files on the PC (by name\n            // and by what is in them, with Windows' own search), act on the PC, search the web and look at the screen\n            Vec::new(),\n            true,\n            atts,\n        );\n        self.pending = Some(Pending { shared, seq: self.seq, cancel });", 'p585 src/launcher/siri.rs 1')
    hunk('src/launcher/siri.rs', '    // the bottom, and a faint shadow below it; no shading inside. In the header (a flat colour that nothing scrolls\n    // under) the lens would bend nothing: the tint goes straight over the window there, which looks the same and saves\n    // the graphics card a copy and a bend per button each frame\n    let flat = r.bottom() <= HEAD;\n    if !flat && !p.lens_under(cx, cy, rad, 1.0) {\n        let db = crate::gfx::DARK_BASE;\n        let plain = if light { Color::rgba(1.0, 1.0, 1.0, 1.0) } else { Color::rgba(db, db, db, 1.0) };\n        p.fill_circle(cx, cy, rad, plain);', "    // the bottom, and a faint shadow below it; no shading inside. In the header (a flat colour that nothing scrolls\n    // under) the lens would bend nothing: the tint goes straight over the window there, which looks the same and saves\n    // the graphics card a copy and a bend per button each frame\n    // p585: every button is liquid glass now, the header's too (it bends the window under it)\n    if !p.lens_under(cx, cy, rad, 1.0) {\n        let db = crate::gfx::DARK_BASE;\n        let plain = if light { Color::rgba(1.0, 1.0, 1.0, 1.0) } else { Color::rgba(db, db, db, 1.0) };\n        p.fill_circle(cx, cy, rad, plain);", 'p585 src/launcher/siri.rs 2')
    hunk('src/launcher.rs', '    apps_slot: Slot,\n    files_slot: Slot,\n    files_started: bool,\n    usage: HashMap<String, u32>,\n    /// What was chosen for what was typed: (typed text, path) -> times. It makes the same typing find the same thing first.\n    learn: HashMap<(String, String), u32>,', '    apps_slot: Slot,\n    files_slot: Slot,\n    files_started: bool,\n    /// p585: when the list of files was last made (it is made again, in the background, when the launcher opens at\n    /// least two minutes later), and the clock time it was begun (what is newer is looked for at each opening)\n    files_at: Instant,\n    files_sys: SystemTime,\n    usage: HashMap<String, u32>,\n    /// What was chosen for what was typed: (typed text, path) -> times. It makes the same typing find the same thing first.\n    learn: HashMap<(String, String), u32>,', 'p585 src/launcher.rs 1')
    hunk('src/launcher.rs', '            apps_slot,\n            files_slot: Arc::new(Mutex::new(None)),\n            files_started: false,\n            usage: load_usage(),\n            learn: load_learn(),\n            icons: HashMap::new(),', '            apps_slot,\n            files_slot: Arc::new(Mutex::new(None)),\n            files_started: false,\n            files_at: Instant::now(),\n            files_sys: UNIX_EPOCH,\n            usage: load_usage(),\n            learn: load_learn(),\n            icons: HashMap::new(),', 'p585 src/launcher.rs 2')
    hunk('src/launcher.rs', '            self.notes = load_notes();\n            self.notes_text = notes_text(&self.notes);\n        }\n        // nothing typed yet: the apps used most are what the Down arrow lists (a combo shows its own thing)\n        self.sync_procs();\n        if let Some(h) = self.pinned.take() {', '            self.notes = load_notes();\n            self.notes_text = notes_text(&self.notes);\n        }\n        // p585: files downloaded or saved since the list was made show up at once (and the whole list is made again in\n        // the background now and then), so nothing has to be restarted to find them\n        if self.cfg.files && self.files_started && self.mode == Mode::Search {\n            self.fresh_files();\n            if self.files_at.elapsed().as_secs() >= 120 {\n                self.files_at = Instant::now();\n                self.files_sys = SystemTime::now();\n                spawn_files(self.files_slot.clone(), SendHwnd::new(self.hwnd), self.cfg.folders.clone());\n            }\n        }\n        // nothing typed yet: the apps used most are what the Down arrow lists (a combo shows its own thing)\n        self.sync_procs();\n        if let Some(h) = self.pinned.take() {', 'p585 src/launcher.rs 3')
    hunk('src/launcher.rs', '        self.list_open = matches!(self.mode, Mode::Clip | Mode::Emoji) && !self.hits.is_empty();\n        if self.cfg.files && !self.files_started && self.mode == Mode::Search {\n            self.files_started = true;\n            spawn_files(self.files_slot.clone(), SendHwnd::new(self.hwnd), self.cfg.folders.clone());\n        }\n        if !again {', '        self.list_open = matches!(self.mode, Mode::Clip | Mode::Emoji) && !self.hits.is_empty();\n        if self.cfg.files && !self.files_started && self.mode == Mode::Search {\n            self.files_started = true;\n            self.files_at = Instant::now();\n            self.files_sys = SystemTime::now();\n            spawn_files(self.files_slot.clone(), SendHwnd::new(self.hwnd), self.cfg.folders.clone());\n        }\n        if !again {', 'p585 src/launcher.rs 4')
    hunk('src/launcher.rs', '    }\n\n    /// Look for the installed apps again (in the background; the list is replaced when that is done).\n    fn rescan_apps(&mut self) {\n        self.apps_at = Instant::now();\n        spawn_apps(self.apps_slot.clone(), SendHwnd::new(self.hwnd));', '    }\n\n    /// Look for the installed apps again (in the background; the list is replaced when that is done).\n    /// p585: what was downloaded or saved into the usual folders (their top level) since the list of files was begun:\n    /// added to the list straight away. Only the entries of a few folders are read (no file is opened).\n    fn fresh_files(&mut self) {\n        let since = self.files_sys.checked_sub(std::time::Duration::from_secs(5)).unwrap_or(UNIX_EPOCH);\n        if since == UNIX_EPOCH {\n            return;\n        }\n        let mut roots: Vec<PathBuf> = Vec::new();\n        if let Some(home) = std::env::var_os("USERPROFILE") {\n            for d in ["Downloads", "Desktop", "Documents", "Pictures", "Videos", "Music"] {\n                roots.push(Path::new(&home).join(d));\n            }\n        }\n        if let Some(od) = std::env::var_os("OneDrive") {\n            for d in ["Desktop", "Documents", "Pictures"] {\n                roots.push(Path::new(&od).join(d));\n            }\n        }\n        roots.extend(self.cfg.folders.iter().map(PathBuf::from));\n        let mut added = 0;\n        for r in &roots {\n            let Ok(rd) = std::fs::read_dir(r) else { continue };\n            for e in rd.flatten() {\n                let fname = e.file_name();\n                let Some(name) = fname.to_str() else { continue };\n                if name.starts_with(\'.\') || name.starts_with(\'$\') || name.starts_with("~$") {\n                    continue;\n                }\n                // (a download still coming in is not listed)\n                let low = name.to_ascii_lowercase();\n                if low.ends_with(".crdownload") || low.ends_with(".part") || low.ends_with(".tmp") {\n                    continue;\n                }\n                let Ok(md) = e.metadata() else { continue };\n                if md.file_attributes() & 0x6 != 0 {\n                    continue;\n                }\n                let newest = md.created().ok().into_iter().chain(md.modified().ok()).max();\n                if newest.is_none_or(|t| t < since) {\n                    continue;\n                }\n                let path = e.path();\n                let Some(ps) = path.to_str() else { continue };\n                if !ps.ends_with(name) || self.files.iter().any(|f| &*f.path == ps) {\n                    continue;\n                }\n                self.files.push(Entry {\n                    path: ps.into(),\n                    label: None,\n                    at: (ps.len() - name.len()) as u32,\n                    kind: if md.is_dir() { Kind::Folder } else { Kind::File },\n                });\n                added += 1;\n                if added >= 200 {\n                    return;\n                }\n            }\n        }\n    }\n\n    fn rescan_apps(&mut self) {\n        self.apps_at = Instant::now();\n        spawn_apps(self.apps_slot.clone(), SendHwnd::new(self.hwnd));', 'p585 src/launcher.rs 5')
group("p585 dark Quick Look, Siri card dark to the bottom, Siri window tools, old buttons on liquid glass, new files found at once", p585_all)

bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p585 could not apply:", n)
    print("!! Nothing was changed (585 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p585 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.585"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p585_notes.md <<'NOTES'
# Dynamic Notch 3.0.585

- Quick Look is dark now (as in macOS's dark mode): a dark page and title bar with light text.
- Siri's card is dark all the way down, so nothing from the window behind shows through as blurred lines while it thinks.
- The Siri window can do what the launcher's Siri does: find files by name and by what is in them (with Windows' own
  search), act on the PC, search the web and look at the screen.
- The round buttons are back to how they looked before 584, and the Siri buttons are liquid glass: they bend what
  is under them (the copy and ask-again buttons, the + and mic buttons, and the Siri window's header buttons).
- Files you download or save while the app runs show up in the launcher straight away, without a restart (and the whole
  list is refreshed in the background every couple of minutes when you open the launcher).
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
{ echo "Update $V"; echo; cat /tmp/p585_notes.md; } > /tmp/p585_msg.txt
git commit -q -F /tmp/p585_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p585_rel && mkdir -p /tmp/p585_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p585_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p585_rel/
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
  gh release upload "v$V" /tmp/p585_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p585_notes.md && REL=1
else
  gh release create "v$V" /tmp/p585_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p585_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 585 built"
EOF
