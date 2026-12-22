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
  for k in "p572: light adds up" "p573: how loud this speaker usually talks" "p583: quiet, as Apple's listening orb" "p575: every check also asks these" "p576: macOS-style alerts" "p577: Explorer's own boxes" "p578: Windows' newer boxes" "p579: no flash" "p580: a newer-style box's button" "p581: round buttons keep their rims" "p582: Apple's icon rims" "p583: the Siri window's chat cards keep" "p584: what a file is about" "p585: the Siri window has no list of the files" "p586: the thinking capsule has no live glass" "p586: while it thinks, the window is cut"; do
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
rm -rf /tmp/p587_bak && mkdir -p /tmp/p587_bak
cp -r src /tmp/p587_bak/src
cp Cargo.toml /tmp/p587_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p587_bak/Cargo.lock
restore() {
  [ -d /tmp/p587_bak/src ] && rm -rf src && cp -r /tmp/p587_bak/src src
  cp /tmp/p587_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p587_bak/Cargo.lock ] && cp /tmp/p587_bak/Cargo.lock Cargo.lock
  echo "!! update 587 was undone, your files are as they were"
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
    # (already in: this part of 587 is there)
    if n(new) >= 1:
        return
    sub1(p, old, new, name)

try:
    HAS586 = "p586: the thinking capsule has no live glass" in rd("src/launcher/mac27.rs")
except KeyError:
    HAS586 = False
if not HAS586:
    print("!! Update 586 isn't in your files yet. Run the 586 block first, then this one.")
    sys.exit(1)

# ====================== update 587 ======================
def p587_all():
    hunk('src/launcher/mac27.rs', '            // p584: Quick Look over the launcher\n            r = r.union(&self.sp_look_rect());\n        }\n        // p553: room round the glass for its soft shadow (wider at the sides, the most below)\n        SP_HIT.with(|h| h.set((r.x, r.y, r.w, r.h)));\n        let (ps, pt, pb) = (((34.0 * sc) as i32).max(14), ((16.0 * sc) as i32).max(14), ((50.0 * sc) as i32).max(14));', "            // p584: Quick Look over the launcher\n            r = r.union(&self.sp_look_rect());\n        }\n        // p586: while it thinks, the window is cut to the capsule itself: a box of blur showed round it, wider than the\n        // capsule (as wide as the room the window keeps for its shadow), and nothing outside the capsule can show now\n        if self.sp.phase == Phase::Working && self.sp.voice.is_none() && self.sp.look.is_none() {\n            let shape = Rect::new(cx - s.w * 0.5, s.top, s.w, s.h);\n            SP_HIT.with(|h| h.set((shape.x, shape.y, shape.w, shape.h)));\n            let l = (((ex() + shape.x) * sc).floor() as i32).max(0);\n            let t = ((shape.y * sc).floor() as i32).max(0);\n            let rt = (((ex() + shape.right()) * sc).ceil() as i32).min(wpx);\n            let b = ((shape.bottom() * sc).ceil() as i32).min(hpx);\n            // (a mark that it is the capsule's cut, so the usual box is set again as soon as the thinking ends)\n            let key = (l, t, rt, -b);\n            if self.sp.reg == key {\n                return;\n            }\n            self.sp.reg = key;\n            let d = (b - t).max(2);\n            unsafe {\n                let rgn = windows::Win32::Graphics::Gdi::CreateRoundRectRgn(l, t, rt + 1, b + 1, d, d);\n                SetWindowRgn(self.hwnd, Some(rgn), false);\n            }\n            return;\n        }\n        // p553: room round the glass for its soft shadow (wider at the sides, the most below)\n        SP_HIT.with(|h| h.set((r.x, r.y, r.w, r.h)));\n        let (ps, pt, pb) = (((34.0 * sc) as i32).max(14), ((16.0 * sc) as i32).max(14), ((50.0 * sc) as i32).max(14));", 'p587 src/launcher/mac27.rs 1')
    hunk('src/launcher/mac27.rs', '        let b = ((r.bottom() * sc).ceil() as i32 + pb).min(hpx);\n        // the shape changes smoothly: only renew the region when it moved a few pixels\n        let (ol, ot, or, ob) = self.sp.reg;\n        if (l - ol).abs() < 6 && (t - ot).abs() < 6 && (rt - or).abs() < 6 && (b - ob).abs() < 6 && ol >= 0 {\n            return;\n        }\n        self.sp.reg = (l, t, rt, b);', "        let b = ((r.bottom() * sc).ceil() as i32 + pb).min(hpx);\n        // the shape changes smoothly: only renew the region when it moved a few pixels\n        let (ol, ot, or, ob) = self.sp.reg;\n        // (after the capsule's cut, always set again)\n        if ob >= 0 && (l - ol).abs() < 6 && (t - ot).abs() < 6 && (rt - or).abs() < 6 && (b - ob).abs() < 6 && ol >= 0 {\n            return;\n        }\n        self.sp.reg = (l, t, rt, b);", 'p587 src/launcher/mac27.rs 2')
    hunk('src/launcher/mac27.rs', "                // p567: as macOS 27's: the two best hits' icons at its left (the second peeking out behind the first), then\n                // the words; when the best hits change, the old icons shrink away and the new ones pop in (one that only\n                // changed places slides there)\n                if panel == Panel::None && !self.query.trim().is_empty() && !self.hits.is_empty() && self.sp.ck > 0.01 {\n                    let k = glide(self.sp.ck);\n                    let c = Rect::new(cx - 68.0, shape.bottom() + 8.0 - 8.0 * (1.0 - k), 136.0, 30.0);\n                    p.alpha = base * a_find * k;", "                // p567: as macOS 27's: the two best hits' icons at its left (the second peeking out behind the first), then\n                // the words; when the best hits change, the old icons shrink away and the new ones pop in (one that only\n                // changed places slides there)\n                // (p587: never while Siri thinks: its outline could linger round the capsule)\n                if self.sp.phase == Phase::Find\n                    && panel == Panel::None\n                    && !self.query.trim().is_empty()\n                    && !self.hits.is_empty()\n                    && self.sp.ck > 0.01\n                {\n                    let k = glide(self.sp.ck);\n                    let c = Rect::new(cx - 68.0, shape.bottom() + 8.0 - 8.0 * (1.0 - k), 136.0, 30.0);\n                    p.alpha = base * a_find * k;", 'p587 src/launcher/mac27.rs 3')
group("p587 the window is cut to the thinking capsule, no Show Results while Siri thinks", p587_all)

bad = [n for n in notes]
if bad:
    for n in bad:
        print("!! p587 could not apply:", n)
    print("!! Nothing was changed (587 only goes in whole).")
    sys.exit(1)
for p, t in NEWFILE.items():
    fp = os.path.join(root, p)
    old = open(fp, encoding="utf-8").read() if os.path.exists(fp) else None
    if old != t:
        open(fp, "w", encoding="utf-8").write(t)
for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
print("p587 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.587"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p587_notes.md <<'NOTES'
# Dynamic Notch 3.0.587

- The thinking capsule (after you ask from the launcher) no longer has a blurred box round it: while it thinks, the
  launcher's window is cut to the capsule's own shape, so nothing outside the capsule can show.
- The "Show Results" button (and its outline) no longer shows while Siri thinks.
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
{ echo "Update $V"; echo; cat /tmp/p587_notes.md; } > /tmp/p587_msg.txt
git commit -q -F /tmp/p587_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p587_rel && mkdir -p /tmp/p587_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p587_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p587_rel/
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
  gh release upload "v$V" /tmp/p587_rel/*.exe --repo "$R" --clobber && gh release edit "v$V" --repo "$R" --notes-file /tmp/p587_notes.md && REL=1
else
  gh release create "v$V" /tmp/p587_rel/*.exe --repo "$R" --title "Dynamic Notch v$V" --notes-file /tmp/p587_notes.md && REL=1
fi
if [ "$REL" = 1 ]; then
  echo "== Published v$V on GitHub ($R, Releases), with the installer and the notes"
else
  echo "!! Your code is on GitHub, but GitHub would not let this Codespace make the release (the installer download)."
  echo "!! Sign in yourself in this terminal: run  unset GITHUB_TOKEN  then  gh auth login --web  then run this block again."
fi
echo "== DONE: update 587 built"
EOF
