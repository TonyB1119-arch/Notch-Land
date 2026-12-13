bash <<'EOF'
set -e
cd /workspaces/Notch-Land
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
rm -rf /tmp/p540_bak && mkdir -p /tmp/p540_bak
cp src/launcher/mac27.rs /tmp/p540_bak/mac27.rs
cp src/launcher/siri.rs /tmp/p540_bak/siri.rs
cp src/gfx/mod.rs /tmp/p540_bak/gfx_mod.rs
cp src/snip.rs /tmp/p540_bak/snip.rs
cp Cargo.toml /tmp/p540_bak/
[ -f Cargo.lock ] && cp Cargo.lock /tmp/p540_bak/Cargo.lock
restore() {
  cp /tmp/p540_bak/mac27.rs src/launcher/mac27.rs
  cp /tmp/p540_bak/siri.rs src/launcher/siri.rs
  cp /tmp/p540_bak/gfx_mod.rs src/gfx/mod.rs
  cp /tmp/p540_bak/snip.rs src/snip.rs
  cp /tmp/p540_bak/Cargo.toml Cargo.toml
  [ -f /tmp/p540_bak/Cargo.lock ] && cp /tmp/p540_bak/Cargo.lock Cargo.lock
  echo "!! update 540 was undone, your files are as they were"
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


M = "src/launcher/mac27.rs"
S = "src/launcher/siri.rs"
G = "src/gfx/mod.rs"
N = "src/snip.rs"
for p in (M, S, G, N):
    ORIG[p] = rd(p)

# ---------------------------------------------------------------------------------------------------------------
# 1) the Siri orb, redone from the macOS 27 video (measured frame by frame), and it moves with your voice
# ---------------------------------------------------------------------------------------------------------------
ORB = r'''/// The listening orb (the macOS 27 video): a ball of glass, dark over the top and clear below, with a soft ribbon of
/// prism light across its middle. With the microphone's loudness (`heard`, 0 silence to 2.2 loud) it moves with the
/// voice: louder rises and rolls more, softer settles to a thin line; it jumps up at once and settles a little slower.
/// Without it (`live`: starting, writing the words down) it moves gently on its own. The live glass under it (in
/// `glasscap`) shows what is behind it through the clear part.
fn orb(p: &mut Painter, c: Rect, k: f32, t: f32, live: f32, heard: Option<f32>) {
    let base = p.alpha;
    let (cx, cy) = (c.cx(), c.cy());
    let rad = c.w.min(c.h) * 0.5 - 0.5;
    if rad < 2.0 {
        return;
    }
    // (the picture reaches past the ball, for its shadow)
    let body = Rect::centered(cx, cy, rad * 2.0 * ORB_EXT, rad * 2.0 * ORB_EXT);
    let [lvl, ph, exc] = ORB_MOTION.with(|m| {
        let [mut lvl, mut ph, mut prev, mut exc, _, last] = m.get();
        let dt = if last < 0.0 { 0.0 } else { (t - last).clamp(0.0, 0.1) };
        let (target, lively, rate) = match heard {
            Some(v) => {
                // how much the voice just changed: a lively voice makes the light restless
                let jump = ((v - prev).abs() * 3.0).min(1.0);
                prev = v;
                (v.max(0.08), jump, if v > lvl { 16.0 } else { 5.5 })
            }
            None if live >= 0.5 => (
                // listening, but the loudness is not known: it moves the way talking does, on its own
                1.25 + 0.25 * (0.9 * t).sin() + 0.15 * (2.3 * t + 1.0).sin(),
                0.45 + 0.20 * (1.3 * t + 0.5).sin(),
                5.0,
            ),
            None => (live, 0.0, 5.0),
        };
        lvl += (target - lvl) * (1.0 - (-dt * rate).exp());
        exc += (lively - exc) * (1.0 - (-dt * 4.0).exp());
        // the louder, the faster the light rolls
        ph += dt * (1.1 + 1.6 * lvl.min(2.2) + 2.0 * exc);
        if ph > 2000.0 {
            // a whole number of turns for every wave, so nothing jumps
            ph -= 200.0 * std::f32::consts::PI;
        }
        m.set([lvl, ph, prev, exc, live, t]);
        [lvl, ph, exc]
    });
    // the light comes in once the disc has formed
    let s = ((k - 0.55) / 0.45).clamp(0.0, 1.0);
    let s = s * s * (3.0 - 2.0 * s);
    let n = ((rad * 2.0 * ORB_EXT * p.scale.max(0.5)).ceil() as usize).clamp(8, ORB_MAX);
    p.alpha = base * k;
    ORB_PX.with(|cell| {
        let mut px = cell.borrow_mut();
        px.clear();
        px.resize(n * n, 0);
        orb_pixels(&mut px, n, lvl, ph, exc, s);
        p.draw_pixels(body, n, n, &px, 1.0);
    });
    p.alpha = base;
}

/// The orb's picture is at most this many pixels across (it is soft, so the graphics card can stretch it).
const ORB_MAX: usize = 176;
/// The picture reaches this far past the ball (1 = its edge), for the soft shadow under it.
const ORB_EXT: f32 = 1.24;

/// Paints the orb into `px` (premultiplied BGRA, `n` x `n`, the ball in the middle `1 / ORB_EXT` of it), measured
/// from the macOS 27 video. The ball is glass: dark and glossy over the top (a little of what is behind still shows,
/// its round edge catches the light), milky and clear below (lighter than what is behind it, a bright ring of bent
/// light inside its lower edge, then a darker edge and a fine bright rim). Across its middle runs a soft ribbon of
/// white light seen through a prism; the ribbon twists as it moves, so its colours swap sides (orange over blue,
/// then blue over orange) and meet in white where it turns. Its glow rises into the dark glass above it (warm when
/// quiet, cooler when talking) and shines down into the clear part. Louder, the ribbon rises into an arch, grows,
/// rolls, a second ribbon crosses it, and at the loudest the light floods up over the top of the ball.
/// `level`: 0 silence, 1 soft talking, 1.6 normal talking, up to 2.2 loud; `ph` the waves' phase; `exc` how lively
/// the voice is; `s` how far the light has come in.
fn orb_pixels(px: &mut [u32], n: usize, level: f32, ph: f32, exc: f32, s: f32) {
    use std::f32::consts::PI;
    const BANDS: usize = 6;
    // the light's colours (blue, cyan, green, yellow, red, pink): each a share of white, so all together are white
    const SPEC: [[f32; 3]; BANDS] = [
        [0.0, 0.1045, 0.4545],
        [0.0, 0.2687, 0.4545],
        [0.0877, 0.2985, 0.0909],
        [0.3509, 0.2687, 0.0],
        [0.3509, 0.0597, 0.0],
        [0.2105, 0.0, 0.0],
    ];
    let n = n.min(ORB_MAX);
    if px.len() < n * n || n < 4 {
        return;
    }
    let ss = |a: f32, b: f32, x: f32| {
        let t = ((x - a) / (b - a)).clamp(0.0, 1.0);
        t * t * (3.0 - 2.0 * t)
    };
    // 0 silence, 1 normal talking, up to 1.375 loud
    let lv = (level / 1.6).clamp(0.0, 1.375);
    let q = lv.min(1.0);
    let over = ((lv - 1.0) / 0.375).clamp(0.0, 1.0);
    let exc = exc.clamp(0.0, 1.0);
    // where the dark glass ends (a touch under the middle), and the ribbon's size and motion
    let hz = 0.02;
    let ext = 0.52 + 0.14 * q + 0.30 * over;
    let rise = 0.06 + 0.26 * q + 0.30 * over;
    let thick = 0.040 + 0.025 * q + 0.10 * over;
    let dl = 0.075 + 0.035 * q + 0.12 * over;
    let wav = 0.30 + 0.25 * q + 0.30 * exc * q + 0.10 * over;
    let second = ss(0.70, 1.15, lv) * (0.40 - 0.25 * over);
    let un = |i: usize| ((i as f32 + 0.5) / n as f32 * 2.0 - 1.0) * ORB_EXT;
    // per column: each ribbon's middle, half thickness, twist (how far its colours sit apart, with their side) and
    // strength
    let mut cols = [[0f32; 8]; ORB_MAX];
    for (x, cl) in cols.iter_mut().enumerate().take(n) {
        let u = un(x);
        let a = u / ext;
        let env = (1.0 - a * a).max(0.0);
        if env <= 0.0 {
            continue;
        }
        let ang = PI * u;
        // the main ribbon: an arch that rolls and tips
        let w1 = 0.55
            + wav * (0.45 * (1.15 * ang + 0.9 * ph).sin() + 0.25 * (1.0 - 0.6 * over) * (2.0 * ang - 1.3 * ph + 1.0).sin())
            + 0.15 * (0.7 * ph + 0.4 * u).sin();
        let c1 = hz - rise * env.powf(1.2) * w1;
        let th1 = thick * env.powf(0.8) * (0.85 + 0.15 * (1.7 * ang - 0.8 * ph).sin());
        // it twists: its colours swap sides along it and as it moves
        let tw1 = (1.1 * ang + 0.55 * ph + 0.6).cos();
        // the second ribbon (louder), the other way round
        let w2 = 0.35 + wav * (0.55 * (1.4 * ang - 1.1 * ph + 2.0).sin() + 0.3 * (2.4 * ang + 0.7 * ph).sin());
        let c2 = hz - rise * 0.9 * env.powf(1.2) * w2;
        let th2 = thick * 0.8 * env.powf(0.8);
        let tw2 = (1.3 * ang - 0.6 * ph + 2.2).cos();
        let g = env.powf(0.7) * s;
        *cl = [c1, th1, tw1 * dl, g, c2, th2, tw2 * dl, g * second];
    }
    // (the dark glass ends at the horizon, or lower where the ribbon dips under it)
    // the ribbons' light at a point (column `x`, height `v`): soft bands of colour round the middle
    let light = |x: usize, v: f32| -> [f32; 3] {
        let cw = cols[x.min(n - 1)];
        let mut l = [0f32; 3];
        for r in 0..2 {
            let (c, th, off, g) = (cw[r * 4], cw[r * 4 + 1], cw[r * 4 + 2], cw[r * 4 + 3]);
            if g <= 0.001 || (v - c).abs() > th * 2.6 + off.abs() + 0.20 {
                continue;
            }
            // a soft white bloom round it
            let zb = (v - c) / (th + 0.07);
            let bl = (0.22 - 0.10 * over) * g * (-zb * zb).exp();
            l[0] += bl;
            l[1] += bl;
            l[2] += bl;
            for (i, col) in SPEC.iter().enumerate() {
                let f = i as f32 / (BANDS as f32 - 1.0) * 2.0 - 1.0;
                let z = (v - c - off * f) / (th + 0.02);
                let k = (-z * z * 1.25).exp() * (1.85 - 0.85 * over) * g;
                l[0] += col[0] * k;
                l[1] += col[1] * k;
                l[2] += col[2] * k;
            }
        }
        l
    };
    let col_of = |u: f32| (((u / ORB_EXT + 1.0) * 0.5 * n as f32) as usize).min(n - 1);
    let edge_px = n as f32 * 0.5 / ORB_EXT;
    // the glow round the light: up into the dark glass (warm quiet, cool talking) and down into the clear part
    let glow_up = (0.30 + 0.22 * q - 0.12 * over) * s;
    let glow_dn = (0.07 + 0.03 * q) * s;
    let cool = q;
    // loudest: the light floods over the top of the ball
    let flood = over * s;
    let rim_bend = (0.35 + 0.35 * q + 0.3 * over) * s;
    for y in 0..n {
        let v = un(y);
        let line = &mut px[y * n..(y + 1) * n];
        for (x, out) in line.iter_mut().enumerate() {
            let u = un(x);
            let d = (u * u + v * v).sqrt();
            let cover = ((1.0 - d) * edge_px + 0.5).clamp(0.0, 1.0);
            // the soft shadow round the ball (a little lower than it), where the ball does not cover
            let sd = (u * u + (v - 0.08) * (v - 0.08)).sqrt();
            let shadow = 0.26 * (1.0 - ss(0.90, 1.24, sd)) * (1.0 - cover);
            if cover <= 0.0 {
                *out = ((shadow.clamp(0.0, 1.0) * 255.0 + 0.5) as u32) << 24;
                continue;
            }
            let [c1, th1, ..] = cols[x];
            let bound = hz.max(c1 + th1 * 0.8);
            let above = 1.0 - ss(bound - 0.07, bound + 0.07, v);
            // -- the glass ----------------------------------------------------------------------------------
            // over the top: dark, a little bluish when talking, its round edge brighter (most at the left)
            let fres = ss(0.78, 1.0, d) * (0.06 + 0.08 * ss(0.3, -0.8, u));
            let dark = [0.045 + fres, 0.048 + fres * 1.04 + 0.015 * cool, 0.054 + fres * 1.1 + 0.035 * cool];
            let a_dark = 0.88 + 0.06 * (1.0 - ss(0.5, 0.95, d));
            // below: clear glass, darkest just under the dark part and toward its sides, milky and lighter lower
            // down; a soft bright crescent of bent light inside the lower edge (most at the bottom right)
            let vb = (v - bound).max(0.0);
            let under = (1.0 - ss(0.0, 0.45, vb)) * (0.35 + 0.65 * ss(0.10, 0.80, u.abs()));
            let crescent = (-((d - 0.86) / 0.09).powi(2)).exp() * ss(0.25, 0.85, v) * (0.25 + 0.75 * ss(-0.2, 0.8, u));
            let edge_dark = ss(0.80, 0.98, d) * ss(0.1, 0.8, v);
            let a_low = 0.25 + 0.55 * under + 0.40 * edge_dark;
            let milk = (0.085 * (1.0 - under) + 0.012 * under) * (1.0 - 0.7 * edge_dark) + 0.11 * crescent;
            let low = [milk, milk, milk * 1.02];
            let mut a = a_dark * above + a_low * (1.0 - above);
            let mut rgb = [
                dark[0] * above + low[0] * (1.0 - above),
                dark[1] * above + low[1] * (1.0 - above),
                dark[2] * above + low[2] * (1.0 - above),
            ];
            // -- the light ------------------------------------------------------------------------------------
            let mut l = light(x, v);
            // the round edge bends the light from further in out to it, each colour a little differently
            let rim = ss(0.78, 1.0, d);
            if rim > 0.01 && rim_bend > 0.01 {
                for (c, lc) in l.iter_mut().enumerate() {
                    let k = 1.0 - rim * (0.18 + 0.07 * c as f32);
                    *lc += light(col_of(u * k), v * k)[c] * rim * rim_bend;
                }
            }
            // a faint line of light along the edge of the dark glass, only near the rim
            let hl = (1.0 - ss(0.0, 0.03, (v - bound).abs())) * 0.07 * ss(0.70, 0.98, d) * s;
            for lc in l.iter_mut() {
                *lc += hl;
            }
            // its glow: a wide soft cloud over it (in the dark glass) and a softer one under it (in the clear)
            let gx = u / (0.42 + 0.25 * q);
            let up = (c1 - v).max(0.0) / (0.30 + 0.12 * q);
            let dn = (v - c1).max(0.0) / (0.42 + 0.10 * q);
            let gu = glow_up * (-(gx * gx) - up * up).exp() * (0.3 + 0.7 * above) * (1.0 - ss(c1, c1 + 0.22, v));
            let gd = glow_dn * (-(gx * gx * 0.7) - dn * dn).exp() * (1.0 - above);
            let tint_up = [1.0 - 0.45 * cool, 0.86 - 0.02 * cool, 0.84 + 0.16 * cool];
            for c in 0..3 {
                l[c] += gu * tint_up[c] + gd * [1.0, 0.98, 0.96][c];
            }
            // loudest: a bright cloud of light over the top of the ball, and the whole edge lit
            if flood > 0.001 {
                let fz = ((u + 0.15 * (0.6 * ph).sin()) / 0.80).powi(2) + ((v + 0.62) / 0.30).powi(2);
                let f = flood * (0.50 * (-fz).exp() + 0.20 * ss(0.85, 1.0, d));
                for lc in l.iter_mut() {
                    *lc += f;
                }
            }
            // (seen through the glass the colours are a little paler)
            let avg = (l[0] + l[1] + l[2]) / 3.0;
            for lc in l.iter_mut() {
                *lc = *lc * 0.75 + avg * 0.25;
            }
            let m = l[0].max(l[1]).max(l[2]).min(1.0);
            for c in 0..3 {
                rgb[c] = rgb[c] * (1.0 - m) + l[c].min(1.0);
            }
            a = a * (1.0 - m) + m;
            // -- the fine bright rim round the glass (strongest along the bottom and the top left) --------------
            let ang = v.atan2(u);
            let edge = ss(0.945, 0.99, d)
                * (0.05 + 0.40 * ss(0.0, 1.0, ang.sin()) + 0.25 * ss(0.2, -0.9, u + v));
            for c in rgb.iter_mut() {
                *c = *c * (1.0 - edge) + edge;
            }
            a = a * (1.0 - edge) + edge;
            let to8 = |v: f32| (v.clamp(0.0, 1.0) * 255.0 + 0.5) as u32;
            *out = (to8(a * cover + shadow) << 24)
                | (to8(rgb[0] * cover) << 16)
                | (to8(rgb[1] * cover) << 8)
                | to8(rgb[2] * cover);
        }
    }
}
'''

def orb():
    if "ORB_EXT" in rd(M):
        return
    if "fn orb(p: &mut Painter, c: Rect, k: f32, t: f32, live: f32) {" not in rd(M):
        raise KeyError("the old orb is not there (run update 539 first)")
    span(M, "/// The listening orb (the macOS 27 video): a ball of black glass",
         "/// The Siri sounds (from macOS 27)", ORB + "\n", "the orb")
    sub1(M, "how lively it is (eased), the waves' phase, (unused), how restless it is (eased), the",
         "how lively it is (eased), the waves' phase, the last loudness heard, how restless it is (eased), the",
         "the orb's motion note")
    sub1(M, r'''                let live = if busy {
                    0.18
                } else if ready {
                    self.sp.voice.as_ref().and_then(mic_level).map(|_| 1.0).unwrap_or(1.0)
                } else {
                    0.4
                };
                orb(&mut p, shape, orb_raw * orb_raw, now_t, live);''',
         r'''                // how loud the microphone is: the orb moves with the voice (louder more, softer less)
                let heard = if ready && !busy { self.sp.voice.as_ref().and_then(mic_level) } else { None };
                let live = if busy {
                    0.18
                } else if ready {
                    1.0
                } else {
                    0.4
                };
                orb(&mut p, shape, orb_raw * orb_raw, now_t, live, heard);''', "the orb's call")

group("p540 orb", orb)

# ---------------------------------------------------------------------------------------------------------------
# 2) voice typing: the app records the microphone itself (no PowerShell), stops when you stop talking, tries each
#    Groq key, and writes each step to notch.log ("siri voice: ...")
# ---------------------------------------------------------------------------------------------------------------
VOICE_FN = r'''
    /// Voice typing with a Groq or Gemini key: the app records the microphone itself (no PowerShell), shows how loud
    /// it is (the orb moves with it), stops by itself once you have spoken and gone quiet (or at the second tap, or
    /// after a minute), then the service writes the words down. Each step goes in notch.log as "siri voice: ...".
    fn voice_native(
        &mut self,
        gem: (bool, GeminiCfg, crate::config::VoiceCfg, String, PathBuf),
        wav: PathBuf,
        stop: PathBuf,
    ) {
        use std::sync::atomic::{AtomicBool, AtomicU32, Ordering::Relaxed};
        let lines = Arc::new(Mutex::new(Vec::<String>::new()));
        let halt = Arc::new(AtomicBool::new(false));
        let quit = Arc::new(AtomicBool::new(false));
        let lvl = Arc::new(AtomicU32::new(u32::MAX));
        let (shared, h2, q2, l2) = (lines.clone(), halt.clone(), quit.clone(), lvl.clone());
        let hw = SendHwnd::new(self.hwnd);
        crate::log!("siri voice: listening (the words go to {})", if gem.0 { "Groq" } else { "Gemini" });
        let spawned = std::thread::Builder::new().name("launcher-voice".into()).spawn(move || {
            use windows::Win32::System::Com::{CoInitializeEx, CoUninitialize, COINIT_MULTITHREADED};
            let push = |line: String| {
                if let Ok(mut v) = shared.lock() {
                    v.push(line);
                }
                unsafe {
                    let _ = PostMessageW(Some(hw.hwnd()), WM_VOICE, WPARAM(0), LPARAM(0));
                }
            };
            unsafe {
                let _ = CoInitializeEx(None, COINIT_MULTITHREADED);
            }
            push("READY".into());
            let t0 = Instant::now();
            // it stops by itself once you have spoken and then been quiet for a moment, or if nothing is said at all;
            // the room's own noise is the quietest it has been (rising slowly), so a noisy room still works
            let (mut floor, mut peak, mut spoke, mut quiet_at) = (1.0f32, 0.0f32, false, None::<f32>);
            let rec = crate::sys::audio::capture(&h2, 60, |l| {
                l2.store(l.to_bits(), Relaxed);
                let now = t0.elapsed().as_secs_f32();
                floor = if l < floor { l } else { floor + (l - floor) * 0.004 };
                peak = peak.max(l);
                // (the first moment is not counted: the mic can hear the listening sound)
                if now > 0.7 && l > floor + 0.22 && l > 0.2 {
                    spoke = true;
                    quiet_at = None;
                } else if spoke && l < floor + 0.10 {
                    let at = *quiet_at.get_or_insert(now);
                    if now - at > 1.5 {
                        h2.store(true, Relaxed);
                    }
                } else {
                    quiet_at = None;
                }
                if !spoke && now > 8.0 {
                    h2.store(true, Relaxed);
                }
            });
            unsafe { CoUninitialize() };
            l2.store(0f32.to_bits(), Relaxed);
            let samples = match rec {
                Ok(s) => s,
                Err(e) => {
                    crate::log!("siri voice: the microphone could not record ({e})");
                    push(if e == crate::sys::audio::MUTED {
                        "E:muted".to_string()
                    } else if e.contains("No microphone") {
                        "E:mic".to_string()
                    } else if e.contains("0x80070005") {
                        "E:denied".to_string()
                    } else {
                        format!("E:audio {e}")
                    });
                    push("END".into());
                    return;
                }
            };
            let secs = samples.len() as f32 / crate::sys::audio::SAMPLE_RATE as f32;
            let db = 20.0 * crate::sys::audio::rms(&samples).max(1e-6).log10();
            crate::log!("siri voice: recorded {secs:.1} s ({db:.0} dBFS, loudest {peak:.2}, speech heard: {spoke})");
            if q2.load(Relaxed) {
                // (closed meanwhile: nothing is sent)
                push("END".into());
                return;
            }
            push("SAVED".into());
            if secs < 0.5 || (!spoke && peak < 0.15) {
                push("E:none".into());
                push("END".into());
                return;
            }
            let (groq, cfg, vcfg, key, wav) = &gem;
            if std::fs::write(wav, crate::sys::audio::wav(&samples)).is_err() {
                crate::log!("siri voice: could not save the clip");
                push("E:audio save".into());
                push("END".into());
                return;
            }
            let t1 = Instant::now();
            let words = transcribe_clip(*groq, cfg, vcfg, key, wav);
            let _ = std::fs::remove_file(wav);
            if q2.load(Relaxed) {
                push("END".into());
                return;
            }
            push(match words {
                Ok(t) if !t.trim().is_empty() => {
                    crate::log!(
                        "siri voice: the words came back in {:.1} s ({} letters)",
                        t1.elapsed().as_secs_f32(),
                        t.chars().count()
                    );
                    format!("R:{}", t.trim().replace(['\r', '\n'], " "))
                }
                Ok(_) => {
                    crate::log!("siri voice: no words in the clip");
                    "E:none".to_string()
                }
                Err(e) => {
                    crate::log!("siri voice: could not write the words down ({e})");
                    format!("E:net {e}")
                }
            });
            push("END".into());
        });
        if spawned.is_err() {
            self.sp.note = "Can't start voice typing".into();
            return;
        }
        let mut base = self.query.clone();
        if !base.is_empty() && !base.ends_with(' ') {
            base.push(' ');
        }
        self.sp.voice =
            Some(Voice { gemini: true, busy: false, stop, wav, child: None, halt, quit, lvl, lines, ready: false, base });
        siri_sound(SiriSound::Listen);
    }

    /// The mic: start or stop listening.
    fn sp_voice_toggle(&mut self) {'''

def voice():
    if "fn voice_native(" in rd(M):
        return
    # the clip goes to each Groq key in turn (they come joined by commas)
    sub1(M, r'''    let cancel = std::sync::atomic::AtomicBool::new(false);
    crate::sys::stt::transcribe(vcfg, key, &bytes, &cancel).map(|t| t.text)
}''', r'''    let cancel = std::sync::atomic::AtomicBool::new(false);
    // (several Groq keys come joined by commas: each is tried in turn, as a used-up or wrong one fails)
    let mut last = String::from("no Groq key");
    for (i, k) in key.split(',').map(str::trim).filter(|k| !k.is_empty()).enumerate() {
        match crate::sys::stt::transcribe(vcfg, k, &bytes, &cancel) {
            Ok(t) => return Ok(t.text),
            Err(e) => {
                crate::log!("siri voice: Groq key {} could not write the words down ({e})", i + 1);
                last = e;
            }
        }
    }
    Err(last)
}''', "each Groq key is tried")
    # the loudness from the app's own recorder
    sub1(M, r'''fn mic_level(v: &Voice) -> Option<f32> {
    let s = std::fs::read_to_string(v.stop.with_extension("lvl")).ok()?;''', r'''fn mic_level(v: &Voice) -> Option<f32> {
    // the app's own recorder: 0 - 1 for -50 to -12 dBFS (how loud the sound is, not its peaks)
    let raw = v.lvl.load(std::sync::atomic::Ordering::Relaxed);
    if raw != u32::MAX {
        let db = f32::from_bits(raw) * 38.0 - 50.0;
        return Some(((db + 52.0) / 15.0).clamp(0.0, 2.2));
    }
    let s = std::fs::read_to_string(v.stop.with_extension("lvl")).ok()?;''', "the recorder's loudness")
    sub1(M, r'''    child: std::process::Child,
    lines: Arc<Mutex<Vec<String>>>,''', r'''    /// The PowerShell recognizer (only without a key: with one the app records by itself).
    child: Option<std::process::Child>,
    /// The app's own recorder: set to finish the clip, set when it is closed (nothing is sent then), and how loud
    /// it last heard (0 - 1 as f32 bits; u32::MAX when not known).
    halt: Arc<std::sync::atomic::AtomicBool>,
    quit: Arc<std::sync::atomic::AtomicBool>,
    lvl: Arc<std::sync::atomic::AtomicU32>,
    lines: Arc<Mutex<Vec<String>>>,''', "the voice's recorder")
    sub1(M, r'''        let _ = self.child.kill();
        let _ = self.child.wait();''', r'''        self.quit.store(true, std::sync::atomic::Ordering::Relaxed);
        self.halt.store(true, std::sync::atomic::Ordering::Relaxed);
        if let Some(c) = self.child.as_mut() {
            let _ = c.kill();
            let _ = c.wait();
        }''', "the voice stops when closed")
    sub1(M, r'''                let _ = std::fs::write(&v.stop, b"1");
                v.busy = true;''', r'''                let _ = std::fs::write(&v.stop, b"1");
                v.halt.store(true, std::sync::atomic::Ordering::Relaxed);
                v.busy = true;''', "the second tap finishes the clip")
    sub1(M, r'''    /// The mic: start or stop listening.
    fn sp_voice_toggle(&mut self) {''', VOICE_FN, "the app's own recorder")
    sub1(M, r'''        let gem =
            first.map(|(groq, k)| (groq, self.cfg.gemini.clone(), crate::config::VoiceCfg::default(), k, wav.clone()));''',
         r'''        let mut gem =
            first.map(|(groq, k)| (groq, self.cfg.gemini.clone(), crate::config::VoiceCfg::default(), k, wav.clone()));
        // with a key the app records by itself (the PowerShell recorder did nothing on some PCs)
        if let Some(g) = gem.take() {
            let _ = std::fs::remove_file(&wav);
            let _ = std::fs::remove_file(&stop);
            self.voice_native(g, wav, stop);
            return;
        }''', "voice typing uses the app's recorder")
    sub1(M, r'''        self.sp.voice = Some(Voice { gemini: use_gemini, busy: false, stop, wav, child, lines, ready: false, base });''',
         r'''        self.sp.voice = Some(Voice {
            gemini: use_gemini,
            busy: false,
            stop,
            wav,
            child: Some(child),
            halt: Arc::new(std::sync::atomic::AtomicBool::new(false)),
            quit: Arc::new(std::sync::atomic::AtomicBool::new(false)),
            lvl: Arc::new(std::sync::atomic::AtomicU32::new(u32::MAX)),
            lines,
            ready: false,
            base,
        });''', "the PowerShell recognizer's voice")
    sub1(M, r'''                self.sp.note = if tl.starts_with("none") {''', r'''                self.sp.note = if tl.starts_with("muted") {
                    crate::sys::audio::MUTED.into()
                } else if tl.starts_with("denied") {
                    "Windows is blocking the microphone (Settings \u{2192} Privacy \u{2192} Microphone)".into()
                } else if tl.starts_with("none") {''', "what went wrong is said")

group("p540 voice", voice)

# ---------------------------------------------------------------------------------------------------------------
# 3) the Siri window's round corners: everything inside it is clipped to its round shape
# ---------------------------------------------------------------------------------------------------------------
def corners():
    if "push_round_clip" in rd(S):
        return
    if "pub fn push_round_clip(" not in rd(G):
        sub1(G, r'''    pub fn pop_clip(&self) {
        unsafe { self.dc.PopAxisAlignedClip() }
    }''', r'''    pub fn pop_clip(&self) {
        unsafe { self.dc.PopAxisAlignedClip() }
    }

    /// Like `push_clip`, but with round corners (Apple's smooth ones): what is drawn until `pop_round_clip` stays
    /// inside them. False (nothing clipped, do not pop) when it cannot be made.
    pub fn push_round_clip(&self, r: Rect, radius: f32) -> bool {
        let Some(g) = self.path(|b| b.smooth_rounded_rect(r, radius)) else {
            return false;
        };
        let params = D2D1_LAYER_PARAMETERS1 {
            contentBounds: rf(r),
            geometricMask: ManuallyDrop::new(Some(g)),
            maskAntialiasMode: D2D1_ANTIALIAS_MODE_PER_PRIMITIVE,
            maskTransform: Matrix3x2::identity(),
            opacity: 1.0,
            opacityBrush: ManuallyDrop::new(None),
            layerOptions: D2D1_LAYER_OPTIONS1_NONE,
        };
        unsafe { self.dc.PushLayer(&params, None::<&ID2D1Layer>) };
        let _ = ManuallyDrop::into_inner(params.geometricMask);
        true
    }

    pub fn pop_round_clip(&self) {
        unsafe { self.dc.PopLayer() }
    }''', "the round clip")
    sub1(S, r'''                p.alpha = ca;
                p.push_clip(body);''', r'''                p.alpha = ca;
                p.push_clip(body);
                // (and round: nothing inside, like the list's fade at the bottom, squares off the corners)
                let rounded = p.push_round_clip(body, body_r);''', "the window's round clip")
    sub1(S, r'''                hot.close = Some(close.expand(4.0));
                p.pop_clip();''', r'''                hot.close = Some(close.expand(4.0));
                if rounded {
                    p.pop_round_clip();
                }
                p.pop_clip();''', "the window's round clip ends")

group("p540 round corners", corners)

# ---------------------------------------------------------------------------------------------------------------
# 4) thinking, as in the macOS 27 videos: the ring of dots with grey words beside it that change as Siri goes on
#    ("Searching", "Looking into it", "Going over results"), each phrase coming in out of a blur; in the Siri window
#    and in the launcher's Siri card. Questions get the little tail of a message bubble.
# ---------------------------------------------------------------------------------------------------------------
THINK_FNS = r'''/// What Siri is doing while it waits (the macOS 27 videos): the ring of dots, and grey words beside it that change
/// as it goes on: "Searching", then "Looking into it", "Going over results", and round again. A new phrase comes in
/// a word at a time out of a blur while the old one melts upward, and a soft light runs over the words. The dots sit
/// at (`x` + `ring`, `cy`); `ts` is seconds since the question went out; `st` the words' look (grey).
pub(super) fn think_line(p: &mut Painter, x: f32, cy: f32, ring: f32, ts: f32, spin: f32, st: &TextStyle) {
    const WORDS: [&str; 3] = ["Searching", "Looking into it", "Going over results"];
    let ease = |v: f32| {
        let v = v.clamp(0.0, 1.0);
        v * v * (3.0 - 2.0 * v)
    };
    let base = p.alpha;
    dots_in(p, x + ring, cy, ring, spin, 1.0, (ts / 0.55).min(1.0));
    // which phrase (the first stays 1.8 s, then each 2.4 s), the one before it, and how far the change has gone
    let i = if ts < 1.8 { 0 } else { 1 + ((ts - 1.8) / 2.4) as usize };
    let since = if i == 0 { ts } else { ts - 1.8 - (i - 1) as f32 * 2.4 };
    let (now, old) = (WORDS[i % 3], WORDS[(i + 2) % 3]);
    let ch = if i == 0 { 1.0 } else { (since / 0.9).min(1.0) };
    let lx = x + ring * 2.0 + 12.0;
    let h = st.size * 1.7;
    let y = cy - h * 0.5;
    if i > 0 && ch < 1.0 {
        // the old words melt into a blur and drift up
        let fade = (1.0 - ch * 2.2).max(0.0);
        if fade > 0.001 {
            let (ow, _) = p.measure(old, st);
            p.alpha = base * fade;
            p.text_blurred(old, Rect::new(lx, y - 4.0 * ch, ow + 12.0, h), st, 5.0 * ch);
        }
    }
    let mut pre = String::new();
    for (j, wd) in now.split(' ').enumerate() {
        if j > 0 {
            pre.push(' ');
        }
        pre.push_str(wd);
        let r = if i > 0 { (ch - 0.25 - 0.12 * j as f32) / 0.35 } else { (ts - 0.40 - 0.14 * j as f32) / 0.32 };
        let r = ease(r);
        if r <= 0.001 {
            continue;
        }
        let (end, _) = p.measure(&pre, st);
        let (ww, _) = p.measure(wd, st);
        // (the soft light running over the words, left to right)
        let shine = 0.70 + 0.30 * (0.5 + 0.5 * (ts * 2.6 - (end - ww * 0.5) / 30.0).cos());
        p.alpha = base * r * shine;
        let wr = Rect::new(lx + end - ww, y + 3.0 * (1.0 - r), ww + 8.0, h);
        let blur = 4.0 * (1.0 - r);
        if blur > 0.3 {
            p.text_blurred(wd, wr, st, blur);
        } else {
            p.text(wd, wr, st);
        }
    }
    p.alpha = base;
}

/// A question's bubble (the macOS 27 videos): a rounded box with the little tail of a message at its lower right.
/// `col` should be opaque (the tail is drawn over the box's corner).
pub(super) fn bubble(p: &mut Painter, b: Rect, rad: f32, col: Color) {
    p.fill_rounded(b, rad, col);
    let (x, y) = (b.right(), b.bottom());
    if let Some(g) = p.path(|pb| {
        pb.move_to(x - 20.0, y - 12.0);
        pb.line_to(x - 20.0, y);
        pb.quad_to(x - 6.0, y + 0.5, x + 4.0, y + 3.0);
        pb.quad_to(x - 3.0, y - 4.0, x - 2.0, y - 14.0);
        pb.close();
    }) {
        p.fill_geometry(&g, col);
    }
}

thread_local! {
    /// When the launcher's Siri card started waiting for the answer (the clock of its thinking words).
    static CARD_WAIT: std::cell::Cell<Option<Instant>> = const { std::cell::Cell::new(None) };
}

/// The thinking dots of macOS 27: seven dots in a ring that never move.'''

SIRI_WAIT_TL = r'''thread_local! {
    /// When the Siri window started waiting for the answer (the clock of its thinking words).
    static WAIT_AT: std::cell::Cell<Option<Instant>> = const { std::cell::Cell::new(None) };
}

/// The turn of the dots (0 - 1), from when the question was asked.'''

def thinking():
    if "fn think_line(" in rd(M) and "WAIT_AT" in rd(S):
        return
    if "fn think_line(" not in rd(M):
        sub1(M, r'''/// The thinking dots of macOS 27: seven dots in a ring that never move.''', THINK_FNS, "the thinking words")
        # the launcher's Siri card: the words change while it waits; the question has a tail
        sub1(M, r'''                let ans_st = TextStyle::new(13.5, Color::white(0.92)).top().wrap();''',
             r'''                let ans_st = TextStyle::new(14.5, Color::white(0.93)).top().wrap();''', "the card's answer size")
        sub1(M, r'''                            if waiting {
                                dots(&mut p, area.x + 10.0, y + 11.0, 7.5, spin, 1.0);
                            }
                            p.text(
                                "Looking into it\u{2026}",
                                Rect::new(area.x + 26.0, y, area.w - 26.0, 22.0),
                                &dim_st,
                            );''', r'''                            if waiting {
                                let ts = CARD_WAIT.with(|c| {
                                    let at = c.get().unwrap_or_else(Instant::now);
                                    c.set(Some(at));
                                    at.elapsed().as_secs_f32()
                                });
                                think_line(&mut p, area.x + 2.5, y + 11.0, 7.5, ts, spin, &dim_st);
                            } else {
                                p.text(
                                    "Looking into it\u{2026}",
                                    Rect::new(area.x + 26.0, y, area.w - 26.0, 22.0),
                                    &dim_st,
                                );
                            }''', "the card's thinking words")
        sub1(M, r'''        let waiting = self.ai.state == AiState::Waiting;
        let failed = self.ai.state == AiState::Failed;''', r'''        let waiting = self.ai.state == AiState::Waiting;
        if !waiting {
            // (the thinking words start over with the next question)
            CARD_WAIT.with(|c| c.set(None));
        }
        let failed = self.ai.state == AiState::Failed;''', "the card's thinking clock")
        sub1(M, r'''let b = Rect::new(area.right() - bw, y + 8.0 * (1.0 - kin), *bw, *bh);''',
             r'''let b = Rect::new(area.right() - bw - 5.0, y + 8.0 * (1.0 - kin), *bw, *bh);''', "room for the tail")
        sub1(M, r'''                        p.fill_rounded(b, 16.0, Color::white(0.14));
                        rim(&mut p, b, 16.0, 0.6);''', r'''                        bubble(&mut p, b, 16.0, Color::rgba(0.17, 0.17, 0.18, 1.0));''', "the card's question bubble")
    if "WAIT_AT" not in rd(S):
        sub1(S, r'''        let waiting = self.pending.is_some();''', r'''        let waiting = self.pending.is_some();
        // (the thinking words' own clock: from when the question went out)
        let wait_t = WAIT_AT.with(|c| {
            if !waiting {
                c.set(None);
                return 0.0;
            }
            let at = c.get().unwrap_or_else(Instant::now);
            c.set(Some(at));
            at.elapsed().as_secs_f32()
        });''', "the window's thinking clock")
        sub1(S, r'''                    let dim_st = TextStyle::new(14.0, Color::white(0.55));
                    if self.turns.is_empty() {''', r'''                    if self.turns.is_empty() {''', "the old dim words")
        sub1(S, r'''                                if waiting && i + 1 == self.turns.len() {
                                    let ts = self.born.elapsed().as_secs_f32();
                                    // one dot first, the others grow out of it into the ring
                                    super::dots_in(
                                        &mut p,
                                        area.x + 11.0,
                                        y + 13.0,
                                        8.0,
                                        t_spin(self.born),
                                        1.0,
                                        (ts / 0.55).min(1.0),
                                    );
                                    // the word fades in once the ring has formed, then its light slowly rises and falls
                                    let la = ((ts - 0.40) / 0.30).clamp(0.0, 1.0)
                                        * (0.55 + 0.45 * (0.5 - 0.5 * (ts * 3.2).cos()));
                                    let keep = p.alpha;
                                    p.alpha = keep * la;
                                    p.text(
                                        "Searching",
                                        Rect::new(area.x + 30.0, y, area.w - 30.0, 26.0),
                                        &TextStyle { color: Color::white(0.88), ..dim_st },
                                    );
                                    p.alpha = keep;
                                }''', r'''                                if waiting && i + 1 == self.turns.len() {
                                    // the dots and the grey words of what Siri is doing (as in macOS 27)
                                    super::think_line(
                                        &mut p,
                                        area.x + 3.0,
                                        y + 13.0,
                                        8.0,
                                        wait_t,
                                        t_spin(self.born),
                                        &TextStyle::new(15.0, Color::white(0.50)),
                                    );
                                }''', "the window's thinking words")
        sub1(S, r'''let b = Rect::new(area.right() - bw, y, *bw, *bh);''', r'''let b = Rect::new(area.right() - bw - 5.0, y, *bw, *bh);''',
             "room for the window's tail")
        sub1(S, r'''                            p.fill_rounded(b, 18.0, Color::rgba(0.17, 0.17, 0.18, 1.0));''',
             r'''                            super::bubble(&mut p, b, 18.0, Color::rgba(0.17, 0.17, 0.18, 1.0));''', "the window's question bubble")
        sub1(S, r'''                                p.icon(Icon::Copy, cp, Color::white(0.42));''', r'''                                // (in a faint capsule, as the share and more buttons are in macOS 27)
                                p.fill_rounded(Rect::new(cp.x - 9.0, cp.y - 5.0, 40.0, 32.0), 16.0, Color::white(0.06));
                                p.icon(Icon::Copy, cp, Color::white(0.55));''', "the window's copy button")
        sub1(S, r'''/// The turn of the dots (0 - 1), from when the question was asked.''', SIRI_WAIT_TL, "the thinking clock")

group("p540 thinking", thinking)

# ---------------------------------------------------------------------------------------------------------------
# 5) the Siri window's conversations as macOS 27 shows them: tall squircle cards in two columns (when, the title in
#    bold, the first words of the answer); the open one ringed in blue
# ---------------------------------------------------------------------------------------------------------------
CARDS = r'''                    // -- Conversations (macOS 27): a big title, then the chats as tall squircle cards in two columns
                    // (when it was, the title in bold, the first words of the answer); the open one is ringed in
                    // blue; each day starts a new row of them
                    const SEC: f32 = 36.0;
                    const TOP: f32 = 56.0;
                    const GAP: f32 = 12.0;
                    let area = Rect::new(20.0, HEAD, w - 40.0, h - HEAD);
                    let cw = ((area.w - GAP) * 0.5).floor();
                    // (the cards' heights come from how long their words are, not from laying the words out: a long
                    // list stays cheap)
                    let lines = |s: &str, px_per_char: f32, most: f32| {
                        ((s.chars().count() as f32 * px_per_char / (cw - 28.0).max(20.0)).ceil()).clamp(0.0, most)
                    };
                    let mut lay: Vec<(Rect, Result<&'static str, usize>)> = Vec::with_capacity(shown.len() + 6);
                    let mut col_y = [TOP, TOP];
                    let mut last_sec = "";
                    for &i in &shown {
                        let sec = section_of(list[i].at);
                        if sec != last_sec {
                            let y = col_y[0].max(col_y[1]);
                            lay.push((Rect::new(0.0, y, area.w, SEC), Ok(sec)));
                            col_y = [y + SEC, y + SEC];
                            last_sec = sec;
                        }
                        let c = &list[i];
                        let pv_n = c.turns.first().map(|(_, a)| a.chars().count().min(160)).unwrap_or(0);
                        let tl = lines(&c.title, 9.6, 3.0).max(1.0);
                        let pl = ((pv_n as f32 * 6.6 / (cw - 28.0).max(20.0)).ceil()).clamp(0.0, 6.0);
                        let ch = (40.0 + tl * 21.0 + if pl > 0.0 { 8.0 + pl * 16.0 } else { 0.0 } + 18.0).max(cw * 0.72);
                        let k = if col_y[1] < col_y[0] { 1 } else { 0 };
                        lay.push((Rect::new(k as f32 * (cw + GAP), col_y[k], cw, ch), Err(i)));
                        col_y[k] += ch + GAP;
                    }
                    // room under the last one for the floating buttons
                    let total = col_y[0].max(col_y[1]) + 84.0;
                    max_scroll = (total - area.h).max(0.0);
                    scroll = scroll.clamp(0.0, max_scroll);
                    p.push_clip(area);
                    let y0 = area.y - scroll;
                    p.text(
                        if self.search { "Search" } else { "Conversations" },
                        Rect::new(area.x + 4.0, y0 + 4.0, area.w - 8.0, 42.0),
                        &TextStyle::new(30.0, Color::white(0.97)).weight(700),
                    );
                    let title_st = TextStyle::new(17.0, Color::white(0.96)).weight(700).top().wrap();
                    let prev_st = TextStyle::new(12.5, Color::white(0.50)).top().wrap();
                    let when_st = TextStyle::new(11.5, Color::white(0.45)).semibold();
                    let sec_st = TextStyle::new(13.0, Color::white(0.42)).semibold();
                    if shown.is_empty() {
                        let (big, small) = if self.search && !self.input.trim().is_empty() {
                            ("No results", "Try other words.")
                        } else {
                            ("No conversations yet", "Every chat with Siri is kept here.")
                        };
                        let cy = area.y + area.h * 0.42;
                        p.text(
                            big,
                            Rect::new(area.x, cy - 24.0, area.w, 24.0),
                            &TextStyle::new(17.0, Color::white(0.80)).semibold().center(),
                        );
                        p.text(
                            small,
                            Rect::new(area.x, cy + 2.0, area.w, 20.0),
                            &TextStyle::new(12.5, Color::white(0.42)).center(),
                        );
                    }
                    for (lr, it) in &lay {
                        let r = Rect::new(area.x + lr.x, y0 + lr.y, lr.w, lr.h);
                        // only what shows is drawn (a long list stays cheap)
                        if r.y > area.bottom() || r.bottom() < area.y {
                            continue;
                        }
                        match it {
                            Ok(sec) => p.text(sec, Rect::new(r.x + 6.0, r.y + 12.0, r.w, 20.0), &sec_st),
                            Err(i) => {
                                let c = &list[*i];
                                let open = c.id == self.chat_id && !self.turns.is_empty();
                                p.fill_rounded(r, 26.0, Color::rgba(0.12, 0.12, 0.13, 0.97));
                                super::rim(&mut p, r, 26.0, 0.8);
                                if open {
                                    p.stroke_rounded(r.inset(1.0), 25.0, 2.0, Color::rgba(0.26, 0.53, 1.0, 1.0));
                                }
                                p.text(
                                    &super::chat_when(c.at),
                                    Rect::new(r.x + 14.0, r.y + 13.0, r.w - 46.0, 16.0),
                                    &when_st,
                                );
                                let inner = Rect::new(r.x + 14.0, r.y + 34.0, r.w - 28.0, r.h - 34.0 - 14.0);
                                p.push_clip(inner);
                                let th = lines(&c.title, 9.6, 3.0).max(1.0) * 21.0;
                                p.text(&c.title, Rect::new(inner.x, inner.y, inner.w, th + 4.0), &title_st);
                                let pv = c.turns.first().map(|(_, a)| preview(a)).unwrap_or_default();
                                if !pv.is_empty() {
                                    p.text(&pv, Rect::new(inner.x, inner.y + th + 8.0, inner.w, 200.0), &prev_st);
                                }
                                p.pop_clip();
                                let del = Rect::centered(r.right() - 20.0, r.y + 21.0, 24.0, 24.0);
                                p.icon(Icon::Trash, del.inset(6.0), Color::white(0.28));
                                hot.dels.push((del.expand(2.0), *i));
                                hot.rows.push((r, *i));
                            }
                        }
                    }
                    p.pop_clip();'''

def cards():
    if "squircle cards in two columns" in rd(S):
        return
    t = rd(S)
    a = "                    // -- Conversations: a big title, the chats by day, search and a new chat at the bottom --------"
    b = "                    // the list fades out under the buttons"
    if t.count(a) != 1 or t.count(b) != 1:
        raise KeyError("the conversation list is not as expected")
    i = t.find(a)
    j = t.find(b, i)
    F[S] = t[:i] + CARDS + "\n" + t[j:]

group("p540 conversation cards", cards)

# ---------------------------------------------------------------------------------------------------------------
# 6) the launcher's Siri card as in the macOS 27 videos: bigger round close and expand buttons; at the bottom a round
#    + button, the "Ask Siri" capsule and a round mic button side by side; copy and ask again in a faint capsule
# ---------------------------------------------------------------------------------------------------------------
def card_buttons():
    if "the bottom row of macOS 27" in rd(M):
        return
    sub1(M, r'''                    lens.push((Rect::centered(c.x + 28.0, c.y + 28.0, 26.0, 26.0), 13.0, true));
                    lens.push((Rect::centered(c.right() - 28.0, c.y + 28.0, 26.0, 26.0), 13.0, true));
                    let iy = c.bottom() - 48.0;
                    if !mini() {
                        lens.push((Rect::centered(c.x + 40.0, iy, 28.0, 28.0), 14.0, true));
                    }''', r'''                    lens.push((Rect::centered(c.x + 30.0, c.y + 30.0, 34.0, 34.0), 17.0, true));
                    lens.push((Rect::centered(c.right() - 30.0, c.y + 30.0, 34.0, 34.0), 17.0, true));
                    let iy = c.bottom() - 46.0;
                    if !mini() {
                        lens.push((Rect::centered(c.x + 32.0, iy, 36.0, 36.0), 18.0, true));
                    }
                    lens.push((Rect::centered(c.right() - 32.0, iy, 36.0, 36.0), 18.0, true));''', "the card's glass buttons")
    sub1(M, r'''                let close = Rect::centered(c.x + 28.0, c.y + 28.0, 26.0, 26.0);
                disc(&mut p, g_img, g_whole, close.cx(), close.cy(), 13.0 * bk);''', r'''                let close = Rect::centered(c.x + 30.0, c.y + 30.0, 34.0, 34.0);
                disc(&mut p, g_img, g_whole, close.cx(), close.cy(), 17.0 * bk);''', "the close button")
    sub1(M, r'''                p.icon(Icon::Close, grow(close.inset(7.0), bk * btn_press(xa)), Color::white(0.85));''',
         r'''                p.icon(Icon::Close, grow(close.inset(10.0), bk * btn_press(xa)), Color::white(0.90));''', "the close cross")
    sub1(M, r'''                let ex = Rect::centered(c.right() - 28.0, c.y + 28.0, 26.0, 26.0);
                disc(&mut p, g_img, g_whole, ex.cx(), ex.cy(), 13.0 * bk);''', r'''                let ex = Rect::centered(c.right() - 30.0, c.y + 30.0, 34.0, 34.0);
                disc(&mut p, g_img, g_whole, ex.cx(), ex.cy(), 17.0 * bk);''', "the expand button")
    # the bottom row: (+)  [ Ask Siri ]  (mic)
    sub1(M, r'''                let inp = Rect::new(c.x + 14.0, c.bottom() - 24.0 - 48.0, c.w - 28.0, 48.0);
                p.fill_rounded(inp, 24.0, Color::white(0.09));
                rim(&mut p, inp, 24.0, 0.8);
                let plus = Rect::centered(inp.x + 26.0, inp.cy(), 28.0, 28.0);
                if !mini_on {
                    hot.plus = plus.expand(4.0);
                    disc(&mut p, g_img, g_whole, plus.cx(), plus.cy(), 14.0 * bk);''', r'''                // (the bottom row of macOS 27: a round + button, the "Ask Siri" capsule, a round mic button)
                let iy = c.bottom() - 46.0;
                let side = if mini_on { 14.0 } else { 58.0 };
                let inp = Rect::new(c.x + side, iy - 20.0, c.w - side - 58.0, 40.0);
                p.fill_rounded(inp, 20.0, Color::white(0.10));
                rim(&mut p, inp, 20.0, 0.8);
                let plus = Rect::centered(c.x + 32.0, iy, 36.0, 36.0);
                disc(&mut p, g_img, g_whole, c.right() - 32.0, iy, 18.0 * bk);
                if !mini_on {
                    hot.plus = plus.expand(4.0);
                    disc(&mut p, g_img, g_whole, plus.cx(), plus.cy(), 18.0 * bk);''', "the bottom row")
    sub1(M, r'''                    p.icon(Icon::Plus, grow(plus.inset(8.0), bk * btn_press(pa)), Color::white(0.80));''',
         r'''                    p.icon(Icon::Plus, grow(plus.inset(10.0), bk * btn_press(pa)), Color::white(0.88));''', "the plus")
    sub1(M, r'''                let lp = if mini_on { 22.0 } else { 52.0 };
                let sroom = if self.cfg.gemini.see_screen && !mini_on { 38.0 } else { 0.0 };
                let ir = Rect::new(inp.x + lp, inp.y, inp.w - lp - 54.0 - sroom, inp.h);''', r'''                let lp = 16.0;
                let sroom = if self.cfg.gemini.see_screen && !mini_on { 38.0 } else { 0.0 };
                let ir = Rect::new(inp.x + lp, inp.y, inp.w - lp - 10.0 - sroom, inp.h);''', "the words' room")
    sub1(M, r'''                hot.mic = mic(&mut p, inp.right() - 32.0, inp.cy(), mic_k, pulse);''',
         r'''                hot.mic = mic(&mut p, c.right() - 32.0, iy, mic_k, pulse);''', "the mic")
    sub1(M, r'''                    let (bx, by) = (inp.right() - 68.0, inp.cy());''', r'''                    let (bx, by) = (inp.right() - 22.0, inp.cy());''', "the screen button")
    # copy and ask again: in a faint capsule under the answer
    sub1(M, r'''                        let cp = Rect::centered(area.x + 12.0, y + 17.0, 22.0, 22.0);''', r'''                        let cp = Rect::centered(area.x + 12.0, y + 17.0, 22.0, 22.0);
                        // (in a faint capsule, as the share and more buttons are in macOS 27)
                        p.fill_rounded(Rect::new(area.x - 4.0, y + 3.0, 66.0, 28.0), 14.0, Color::white(0.06));''', "the copy capsule")

group("p540 card buttons", card_buttons)

# ---------------------------------------------------------------------------------------------------------------
# 7) the Win+S area picker as macOS 27's visual intelligence: a soft violet glow round the area, a crisp white
#    edge and eight round handles
# ---------------------------------------------------------------------------------------------------------------
def picker():
    if "eight round handles" in rd(N):
        return
    sub1(N, r'''                        p.stroke_rounded(r.expand(0.5), 0.0, 1.6, Color::white(0.96));
                        for (cx, cy) in [(r.x, r.y), (r.right(), r.y), (r.x, r.bottom()), (r.right(), r.bottom())] {
                            p.fill_circle(cx, cy, 4.5, Color::white(0.98));
                        }''', r'''                        // (macOS 27's visual intelligence: a soft violet glow round the area, a crisp white edge and
                        // eight round handles)
                        for (i, a) in [0.05f32, 0.09, 0.14].iter().enumerate() {
                            let g = 2.0 + 2.5 * (2 - i) as f32;
                            p.stroke_rounded(r.expand(g), g, 3.0, Color::rgba(0.78, 0.66, 1.0, *a));
                        }
                        p.stroke_rounded(r.expand(0.5), 0.0, 1.8, Color::white(0.97));
                        let (mx2, my2) = (r.cx(), r.cy());
                        for (cx, cy) in [
                            (r.x, r.y),
                            (mx2, r.y),
                            (r.right(), r.y),
                            (r.right(), my2),
                            (r.right(), r.bottom()),
                            (mx2, r.bottom()),
                            (r.x, r.bottom()),
                            (r.x, my2),
                        ] {
                            p.fill_circle(cx, cy, 6.5, Color::rgba(0.0, 0.0, 0.0, 0.22));
                            p.fill_circle(cx, cy, 5.0, Color::white(0.98));
                        }''', "the area's handles")

group("p540 visual intelligence look", picker)

# ---------------------------------------------------------------------------------------------------------------
# 8) lighter: the Siri window stops redrawing twice a second while it sits in the background with nothing moving
# ---------------------------------------------------------------------------------------------------------------
def idle():
    if "nothing to show while it is in the background" in rd(S):
        return
    sub1(S, r'''                let want_fast = self.pending.is_some() || self.animating();
                if want_fast != self.fast {
                    self.fast = want_fast;
                    unsafe {
                        SetTimer(Some(self.hwnd), T_BEAT, if want_fast { 33 } else { 450 }, None);
                    }
                }
                self.draw(gfx);''', r'''                let want_fast = self.pending.is_some() || self.animating();
                if want_fast != self.fast {
                    self.fast = want_fast;
                    unsafe {
                        SetTimer(Some(self.hwnd), T_BEAT, if want_fast { 33 } else { 450 }, None);
                    }
                }
                // (the caret only pulses in the window being typed in: nothing to show while it is in the background)
                let front = unsafe { windows::Win32::UI::WindowsAndMessaging::GetForegroundWindow() } == self.hwnd;
                if want_fast || front {
                    self.draw(gfx);
                }''', "the window rests in the background")

group("p540 lighter Siri window", idle)

for p in F:
    if F[p] != ORIG.get(p):
        open(os.path.join(root, p), "w", encoding="utf-8").write(F[p])
for n in notes:
    print("p540 note: skipped", n)
print("p540 ok")
PYEOF
cargo fmt || { restore; exit 1; }
sed -i '0,/^version = "[^"]*"/s//version = "3.0.540"/' Cargo.toml
cargo build --profile fast --target x86_64-pc-windows-gnu -j 2 || { restore; exit 1; }
if [ -f DynamicNotch.nsi ]; then
  command -v makensis >/dev/null || (sudo apt-get update && sudo apt-get install -y nsis)
  V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
  makensis -DVERSION=$V -DEXE=target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe DynamicNotch.nsi
fi
V=$(grep -m1 '^version = ' Cargo.toml | cut -d'"' -f2)
cat > /tmp/p540_notes.md <<'NOTES'
New in this update:
- Siri orb redone from the macOS 27 video: dark glass on top, milky clear glass below with a bright crescent, and a soft prism ribbon of light across the middle that twists, rises into an arch and floods with light when you talk loudly.
- The orb now moves with your voice: louder moves more, softer moves less (before, it ignored the microphone's loudness).
- Voice typing (with a Groq or Gemini key) now records with the app's own microphone code instead of a PowerShell script, stops by itself shortly after you stop talking, tries each of your Groq keys, and says clearly when the mic is muted or blocked by Windows. Each step is written to notch.log as "siri voice: ...".
- Siri window: everything inside is now clipped to its round corners (the list fade no longer squares them off).
- Thinking, as in the macOS 27 videos: the ring of dots with grey words beside it that change as Siri works ("Searching", "Looking into it", "Going over results"), each phrase coming in out of a blur. In the Siri window and in the launcher's Siri card.
- Siri window: conversations are now tall squircle cards in two columns (when, the title in bold, the first words of the answer); the open chat is ringed in blue.
- Questions now have the little tail of a message bubble; the copy buttons sit in a faint capsule.
- Siri card in the launcher: bigger round close and expand buttons, and the macOS 27 bottom row: a round + button, the "Ask Siri" capsule and a round mic button side by side. Answers are a little bigger.
- Win+S area picker looks like macOS 27's visual intelligence: a soft violet glow, a crisp white edge and eight round handles.
- Lighter: the Siri window no longer redraws twice a second while it sits in the background.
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
{ echo "Update $V"; echo; cat /tmp/p540_notes.md; } > /tmp/p540_msg.txt
git commit -q -F /tmp/p540_msg.txt || true
git pull -q --rebase || { git rebase --abort || true; echo "!! Built, but NOT published: GitHub has changes that clash with yours."; exit 1; }
git push -q
rm -rf /tmp/p540_rel && mkdir -p /tmp/p540_rel
cp target/x86_64-pc-windows-gnu/fast/dynamic-notch.exe /tmp/p540_rel/dynamic-notch.exe
[ -f DynamicNotch-Setup.exe ] && cp DynamicNotch-Setup.exe /tmp/p540_rel/
if gh release view "v$V" >/dev/null 2>&1; then
  gh release upload "v$V" /tmp/p540_rel/*.exe --clobber
  gh release edit "v$V" --notes-file /tmp/p540_notes.md
else
  gh release create "v$V" /tmp/p540_rel/*.exe --title "Dynamic Notch v$V" --notes-file /tmp/p540_notes.md
fi
echo "== Published v$V on GitHub (Releases), with the installer and the notes"
echo "== DONE: update 540 built"
EOF
