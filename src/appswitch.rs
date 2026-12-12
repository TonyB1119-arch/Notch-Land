//! The app switcher in the macOS 26 look (Alt+Tab): a row of big app icons on liquid glass, one for each open app, the
//! chosen one inside a dark rounded outline with its name under it. It shows at once, Tab (with Shift: back) or the arrow
//! keys move the outline while Alt is held, letting go of Alt opens the app, and it fades away in a fifth of a second.
//!
//! The icons are the dock's own pictures (its dock-icons folder) and, where it has none, the ones the launcher shows. They
//! are looked up on a helper thread the first time and kept, so the switcher never waits for them.
//!
//! Cost: nothing exists until Alt+Tab is pressed for the first time. While it is hidden there is no timer and no drawing.

use std::collections::HashMap;
use std::mem::size_of;
use std::sync::Mutex;
use std::time::Instant;

use windows::core::{w, BOOL, PCWSTR};
use windows::Win32::Foundation::{HWND, LPARAM, LRESULT, POINT, WPARAM};
use windows::Win32::Graphics::Dwm::{
    DwmSetWindowAttribute, DWMWA_BORDER_COLOR, DWMWA_EXCLUDED_FROM_PEEK, DWMWA_WINDOW_CORNER_PREFERENCE,
    DWMWCP_DONOTROUND,
};
use windows::Win32::Graphics::Gdi::{GetMonitorInfoW, MonitorFromPoint, MONITORINFO, MONITOR_DEFAULTTONEAREST};
use windows::Win32::System::LibraryLoader::GetModuleHandleW;
use windows::Win32::UI::HiDpi::{GetDpiForMonitor, MDT_EFFECTIVE_DPI};
use windows::Win32::UI::Input::KeyboardAndMouse::*;
use windows::Win32::UI::WindowsAndMessaging::*;
use windows::UI::Composition::Compositor;

use crate::gfx::{Gfx, Icon, ImageData, Painter, Res, TextStyle};
use crate::host::Host;
use crate::switcher::Win;
use crate::util::{Color, Rect, SendHwnd};

const CLASS: PCWSTR = w!("DynamicNotch.AppSwitch");
const T_ANIM: usize = 1;
const T_ALT: usize = 2;
/// The helper thread found icons.
const WM_ICONS: u32 = WM_APP + 0x51;
/// Room round the glass for its shadow (dips).
const M: f32 = 26.0;
/// The icons, the space between them, the glass's padding and its corner (dips).
const ICON: f32 = 84.0;
const GAP: f32 = 22.0;
const PADX: f32 = 26.0;
const PADY: f32 = 22.0;
const NAME_H: f32 = 22.0;
const RAD: f32 = 34.0;
/// How long it takes to show, and to fade away (seconds).
const IN_S: f32 = 0.09;
const OUT_S: f32 = 0.18;

/// Icons the helper thread found, waiting to be taken: the program's file, its picture.
static FOUND: Mutex<Vec<(String, Option<ImageData>)>> = Mutex::new(Vec::new());

pub struct AppSwitch {
    hwnd: HWND,
    host: Host,
    res: Res,
    ui_scale: f32,
    scale: f32,
    /// The apps (each once, its window in front), the chosen one, and how often Tab was pressed since it opened.
    wins: Vec<Win>,
    sel: usize,
    tabs: u32,
    /// Each program's picture (kept between openings).
    icons: HashMap<String, Option<ImageData>>,
    asked: std::collections::HashSet<String>,
    /// The icon size this time (smaller when there are many apps) and how many fit.
    icon: f32,
    shown: bool,
    opened: Instant,
    closing: Option<Instant>,
    /// Where each icon is (dips), for the pointer.
    slots: Vec<Rect>,
    /// The arrow keys and Escape as they were last time (they are watched while Alt is held).
    keys: [bool; 3],
    tracking: bool,
}

impl AppSwitch {
    pub fn new(gfx: &Gfx, compositor: Compositor) -> windows::core::Result<Self> {
        let hwnd = create_window()?;
        let host = Host::new_shared(hwnd, gfx, 64, 64, compositor)?;
        let res = Res::new(gfx)?;
        Ok(Self {
            hwnd,
            host,
            res,
            ui_scale: 1.0,
            scale: 1.0,
            wins: Vec::new(),
            sel: 0,
            tabs: 0,
            icons: HashMap::new(),
            asked: std::collections::HashSet::new(),
            icon: ICON,
            shown: false,
            opened: Instant::now(),
            closing: None,
            slots: Vec::new(),
            keys: [false; 3],
            tracking: false,
        })
    }

    pub fn is_open(&self) -> bool {
        self.shown && self.closing.is_none()
    }

    /// Alt+Tab: opens on the app before the one in front (Alt+Shift+Tab: the last one); pressed again, the outline moves on.
    pub fn step(&mut self, gfx: &Gfx, ui_scale: f32, back: bool) {
        if self.is_open() {
            self.tabs += 1;
            self.move_by(if back { -1 } else { 1 });
            self.draw(gfx);
            return;
        }
        self.ui_scale = ui_scale;
        self.wins = apps();
        if self.wins.is_empty() {
            return;
        }
        let n = self.wins.len();
        self.sel = if n < 2 {
            0
        } else if back {
            n - 1
        } else {
            1
        };
        self.tabs = 0;
        self.ask_icons();
        if !self.place() {
            return;
        }
        self.opened = Instant::now();
        self.closing = None;
        self.shown = true;
        self.keys = [key_down(VK_LEFT), key_down(VK_RIGHT), key_down(VK_ESCAPE)];
        self.draw(gfx);
        unsafe {
            let _ = ShowWindow(self.hwnd, SW_SHOWNOACTIVATE);
            let _ = SetWindowPos(self.hwnd, Some(HWND_TOPMOST), 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
            SetTimer(Some(self.hwnd), T_ANIM, 15, None);
            // (Alt let go: the chosen app opens; while it is held, the arrows and Escape are watched)
            if alt_down() {
                SetTimer(Some(self.hwnd), T_ALT, 25, None);
            }
        }
    }

    /// The fingers left the touchpad (a three-finger swipe): the chosen app opens.
    pub fn finish(&mut self) {
        if self.is_open() {
            self.commit();
        }
    }

    fn move_by(&mut self, d: i32) {
        let n = self.wins.len() as i32;
        if n > 0 {
            self.sel = (self.sel as i32 + d).rem_euclid(n) as usize;
        }
    }

    /// The chosen app comes to the front, and the switcher fades away.
    fn commit(&mut self) {
        let h = self.wins.get(self.sel).map(|w| w.hwnd);
        self.close();
        if let Some(h) = h {
            crate::sys::activate_window(h);
        }
    }

    fn close(&mut self) {
        if !self.shown || self.closing.is_some() {
            return;
        }
        self.closing = Some(Instant::now());
        unsafe {
            let _ = KillTimer(Some(self.hwnd), T_ALT);
            SetTimer(Some(self.hwnd), T_ANIM, 15, None);
        }
    }

    /// The pictures not looked up yet are looked up on a helper thread (the switcher shows at once without them).
    fn ask_icons(&mut self) {
        let todo: Vec<(String, String)> = self
            .wins
            .iter()
            .filter(|w| !w.exe.is_empty() && !self.asked.contains(&w.exe))
            .map(|w| (w.exe.clone(), app_name(w)))
            .collect();
        if todo.is_empty() {
            return;
        }
        for (e, _) in &todo {
            self.asked.insert(e.clone());
        }
        let hwnd = SendHwnd::new(self.hwnd);
        let _ = std::thread::Builder::new().name("switcher-icons".into()).spawn(move || {
            unsafe {
                let _ = windows::Win32::System::Com::CoInitializeEx(
                    None,
                    windows::Win32::System::Com::COINIT_APARTMENTTHREADED,
                );
            }
            for (exe, name) in todo {
                let img = std::panic::catch_unwind(|| crate::dock::icon_for_path(&exe, &name)).ok().flatten();
                if let Ok(mut g) = FOUND.lock() {
                    g.push((exe, img));
                }
                unsafe {
                    let _ = PostMessageW(Some(hwnd.hwnd()), WM_ICONS, WPARAM(0), LPARAM(0));
                }
            }
        });
    }

    /// The size of the row for this many apps, on the screen under the pointer, the window in its middle. False when it
    /// cannot be placed.
    fn place(&mut self) -> bool {
        unsafe {
            let mut pt = POINT::default();
            let _ = GetCursorPos(&mut pt);
            let mon = MonitorFromPoint(pt, MONITOR_DEFAULTTONEAREST);
            let mut mi = MONITORINFO { cbSize: size_of::<MONITORINFO>() as u32, ..Default::default() };
            if !GetMonitorInfoW(mon, &mut mi).as_bool() {
                return false;
            }
            let (mut dx, mut dy) = (96u32, 96u32);
            let _ = GetDpiForMonitor(mon, MDT_EFFECTIVE_DPI, &mut dx, &mut dy);
            self.scale = dx as f32 / 96.0 * self.ui_scale;
            let work = mi.rcWork;
            let room = (work.right - work.left) as f32 / self.scale - 2.0 * M - 60.0;
            let n = self.wins.len().max(1) as f32;
            // (many apps: the icons get smaller so the row fits the screen)
            let full = 2.0 * PADX + n * ICON + (n - 1.0) * GAP;
            self.icon = if full > room { ((room - 2.0 * PADX) / n - GAP * (n - 1.0) / n).max(40.0) } else { ICON };
            let (w, h) = self.dims();
            let (wpx, hpx) = ((w * self.scale).ceil() as i32, (h * self.scale).ceil() as i32);
            let x = (work.left + work.right) / 2 - wpx / 2;
            let y = (work.top + work.bottom) / 2 - hpx / 2;
            let _ = SetWindowPos(self.hwnd, Some(HWND_TOPMOST), x, y, wpx, hpx, SWP_NOACTIVATE);
            let _ = self.host.resize(wpx, hpx);
        }
        true
    }

    /// The glass (dips, inside the window) and the window's size.
    fn panel(&self) -> Rect {
        let n = self.wins.len().max(1) as f32;
        let gap = GAP * self.icon / ICON;
        let w = 2.0 * PADX + n * self.icon + (n - 1.0) * gap;
        let h = PADY + self.icon + NAME_H + PADY * 0.55;
        Rect::new(M, M, w, h)
    }

    fn dims(&self) -> (f32, f32) {
        let p = self.panel();
        (p.w + 2.0 * M, p.h + 2.0 * M)
    }

    fn draw(&mut self, gfx: &Gfx) {
        if !self.shown {
            return;
        }
        let sc = self.scale;
        // showing: in at once with a breath of growth; going: a quick fade
        let t_in = (self.opened.elapsed().as_secs_f32() / IN_S).min(1.0);
        let a = match self.closing {
            Some(at) => 1.0 - (at.elapsed().as_secs_f32() / OUT_S).min(1.0),
            None => 0.35 + 0.65 * t_in,
        };
        let a = a * a * (3.0 - 2.0 * a);
        let grow = 0.97 + 0.03 * t_in;
        let pr = self.panel();
        let gr = Rect::new(pr.cx() - pr.w * grow * 0.5, pr.cy() - pr.h * grow * 0.5, pr.w * grow, pr.h * grow);
        // the liquid glass behind the row
        self.host.set_glass_styles(&[8]);
        self.host.set_glass_bend(crate::host::bend_level());
        self.host.set_glass(&[(Rect::new(gr.x * sc, gr.y * sc, gr.w * sc, gr.h * sc), RAD * grow * sc, a)]);
        let (dc, _) = match self.host.begin_draw() {
            Ok(v) => v,
            Err(e) => {
                crate::log!("switcher: begin_draw failed: {e}");
                return;
            }
        };
        let n = self.wins.len();
        let gap = GAP * self.icon / ICON;
        let mut slots = Vec::with_capacity(n);
        {
            let Self { res, wins, icons, sel, icon, .. } = &mut *self;
            let mut p = Painter::new(dc, gfx, res, sc, 0.0, 0.0);
            p.smooth = true;
            p.clear();
            p.alpha = a;
            let prev = p.push_scale(grow, pr.cx(), pr.cy());
            p.shadow(pr, RAD, 0.22);
            crate::menubar::glass_skin(&p, pr, RAD);
            // a breath of dark, so the icons stand out on a bright screen
            p.fill_rounded(pr, RAD, Color::black(0.07));
            let ic = *icon;
            let rr = ic * 0.225;
            for (i, w) in wins.iter().enumerate() {
                let ir = Rect::new(pr.x + PADX + i as f32 * (ic + gap), pr.y + PADY, ic, ic);
                slots.push(ir.expand(gap * 0.5));
                if i == *sel {
                    // the chosen app: a dark rounded outline round its icon, and its name under it
                    let o = ir.expand(7.0 * ic / ICON);
                    let ow = 5.5 * ic / ICON;
                    p.stroke_rounded(o.inset(ow * 0.5), rr + 7.0 * ic / ICON - ow * 0.5, ow, Color::black(0.30));
                    p.stroke_rounded(o.inset(ow + 0.5), rr + 7.0 * ic / ICON - ow - 0.5, 1.0, Color::white(0.10));
                    let name = app_name(w);
                    let st = TextStyle::new(12.5, Color::white(0.96)).semibold().center();
                    let nr = Rect::new(ir.cx() - 90.0, ir.bottom() + 5.0, 180.0, NAME_H - 4.0);
                    p.text(&name, nr.translate(0.0, 1.0), &TextStyle { color: Color::black(0.35), ..st });
                    p.text(&name, nr, &st);
                }
                match icons.get(&w.exe).and_then(|o| o.as_ref()) {
                    Some(img) => p.image(img, ir, 0.0, 1.0),
                    None => {
                        p.fill_rounded(ir, rr, Color::white(0.16));
                        p.icon(Icon::Grid, ir.inset(ic * 0.28), Color::white(0.80));
                    }
                }
                if w.minimized {
                    p.fill_circle(ir.cx(), ir.bottom() + NAME_H - 2.0, 2.0, Color::white(0.55));
                }
            }
            p.pop_local(prev);
        }
        self.slots = slots;
        if let Err(e) = self.host.end_draw() {
            crate::log!("switcher: present failed: {e}");
        }
    }

    /// One animation step; false once nothing moves any more.
    fn tick(&mut self, gfx: &Gfx) -> bool {
        if let Some(at) = self.closing {
            if at.elapsed().as_secs_f32() >= OUT_S {
                self.shown = false;
                self.closing = None;
                self.host.set_glass(&[]);
                unsafe {
                    let _ = ShowWindow(self.hwnd, SW_HIDE);
                }
                self.wins.clear();
                return false;
            }
            self.draw(gfx);
            return true;
        }
        self.draw(gfx);
        self.opened.elapsed().as_secs_f32() < IN_S
    }

    fn point(&self, lp: LPARAM) -> (f32, f32) {
        let x = (lp.0 & 0xFFFF) as i16 as f32;
        let y = ((lp.0 >> 16) & 0xFFFF) as i16 as f32;
        (x / self.scale, y / self.scale)
    }

    pub fn handle(&mut self, gfx: &Gfx, msg: u32, wp: WPARAM, lp: LPARAM) -> Option<LRESULT> {
        match msg {
            WM_TIMER if wp.0 == T_ANIM => {
                if !self.tick(gfx) {
                    unsafe {
                        let _ = KillTimer(Some(self.hwnd), T_ANIM);
                    }
                }
                Some(LRESULT(0))
            }
            WM_TIMER if wp.0 == T_ALT => {
                if !self.is_open() {
                    unsafe {
                        let _ = KillTimer(Some(self.hwnd), T_ALT);
                    }
                    return Some(LRESULT(0));
                }
                if !alt_down() {
                    unsafe {
                        let _ = KillTimer(Some(self.hwnd), T_ALT);
                    }
                    self.commit();
                    return Some(LRESULT(0));
                }
                // while Alt is held: the arrows move the outline, Escape puts it away
                let now = [key_down(VK_LEFT), key_down(VK_RIGHT), key_down(VK_ESCAPE)];
                if now[2] && !self.keys[2] {
                    self.close();
                } else if now[0] && !self.keys[0] {
                    self.move_by(-1);
                    self.draw(gfx);
                } else if now[1] && !self.keys[1] {
                    self.move_by(1);
                    self.draw(gfx);
                }
                self.keys = now;
                Some(LRESULT(0))
            }
            WM_ICONS => {
                let got: Vec<(String, Option<ImageData>)> =
                    FOUND.lock().map(|mut g| std::mem::take(&mut *g)).unwrap_or_default();
                if !got.is_empty() {
                    for (k, v) in got {
                        self.icons.insert(k, v);
                    }
                    if self.icons.len() > 80 {
                        let keep: std::collections::HashSet<String> = self.wins.iter().map(|w| w.exe.clone()).collect();
                        self.icons.retain(|k, _| keep.contains(k));
                        self.asked.retain(|k| keep.contains(k));
                    }
                    if self.is_open() {
                        self.draw(gfx);
                    }
                }
                Some(LRESULT(0))
            }
            WM_MOUSEMOVE => {
                if !self.tracking {
                    let mut tme = TRACKMOUSEEVENT {
                        cbSize: size_of::<TRACKMOUSEEVENT>() as u32,
                        dwFlags: TME_LEAVE,
                        hwndTrack: self.hwnd,
                        dwHoverTime: 0,
                    };
                    unsafe {
                        let _ = TrackMouseEvent(&mut tme);
                    }
                    self.tracking = true;
                }
                let (x, y) = self.point(lp);
                if let Some(i) = self.slots.iter().position(|r| r.contains(x, y)) {
                    if i != self.sel && self.is_open() {
                        self.sel = i;
                        self.draw(gfx);
                    }
                }
                Some(LRESULT(0))
            }
            0x02A3 => {
                self.tracking = false;
                Some(LRESULT(0))
            }
            WM_LBUTTONUP => {
                let (x, y) = self.point(lp);
                if let Some(i) = self.slots.iter().position(|r| r.contains(x, y)) {
                    self.sel = i;
                    self.commit();
                } else if !self.panel().contains(x, y) {
                    self.close();
                }
                Some(LRESULT(0))
            }
            WM_LBUTTONDOWN | WM_RBUTTONDOWN | WM_RBUTTONUP => Some(LRESULT(0)),
            WM_MOUSEACTIVATE => Some(LRESULT(MA_NOACTIVATE as isize)),
            _ => None,
        }
    }
}

impl Drop for AppSwitch {
    fn drop(&mut self) {
        unsafe {
            let _ = KillTimer(Some(self.hwnd), T_ANIM);
            let _ = KillTimer(Some(self.hwnd), T_ALT);
            let _ = DestroyWindow(self.hwnd);
        }
    }
}

/// The open apps, each once (its window in front), the one in front first.
fn apps() -> Vec<Win> {
    let mut seen = std::collections::HashSet::new();
    let mut v = crate::switcher::list();
    v.retain(|w| {
        let exe = w.exe.to_ascii_lowercase();
        // (apps from the Store all run in one host program: told apart by their titles)
        let key = if exe.is_empty() || exe.ends_with("applicationframehost.exe") {
            format!("{exe}|{}", w.title)
        } else {
            exe
        };
        seen.insert(key)
    });
    v
}

/// The name under the chosen icon: the program's own name ("Chrome"), or the window's title for Store apps.
fn app_name(w: &Win) -> String {
    let exe = w.exe.to_ascii_lowercase();
    if exe.is_empty() || exe.ends_with("applicationframehost.exe") {
        return w.title.chars().take(28).collect();
    }
    let a = w.app();
    let mut c = a.chars();
    match c.next() {
        Some(f) => f.to_uppercase().collect::<String>() + c.as_str(),
        None => w.title.chars().take(28).collect(),
    }
}

fn alt_down() -> bool {
    key_down(VK_MENU)
}

fn key_down(vk: VIRTUAL_KEY) -> bool {
    unsafe { GetAsyncKeyState(vk.0 as i32) as u16 & 0x8000 != 0 }
}

fn create_window() -> windows::core::Result<HWND> {
    unsafe {
        let hinst = GetModuleHandleW(None)?;
        let wc = WNDCLASSEXW {
            cbSize: size_of::<WNDCLASSEXW>() as u32,
            lpfnWndProc: Some(switch_proc),
            hInstance: hinst.into(),
            hCursor: LoadCursorW(None, IDC_ARROW)?,
            lpszClassName: CLASS,
            ..Default::default()
        };
        RegisterClassExW(&wc);
        let hwnd = CreateWindowExW(
            WS_EX_NOREDIRECTIONBITMAP | WS_EX_TOOLWINDOW | WS_EX_TOPMOST | WS_EX_NOACTIVATE,
            CLASS,
            w!("Dynamic Notch Switcher"),
            WS_POPUP,
            0,
            0,
            1,
            1,
            None,
            None,
            Some(hinst.into()),
            None,
        )?;
        let no_round = DWMWCP_DONOTROUND;
        let _ = DwmSetWindowAttribute(
            hwnd,
            DWMWA_WINDOW_CORNER_PREFERENCE,
            &no_round as *const _ as _,
            std::mem::size_of_val(&no_round) as u32,
        );
        let on = BOOL(1);
        let _ = DwmSetWindowAttribute(hwnd, DWMWA_EXCLUDED_FROM_PEEK, &on as *const _ as _, 4);
        let none: u32 = 0xFFFF_FFFE; // DWMWA_COLOR_NONE
        let _ = DwmSetWindowAttribute(hwnd, DWMWA_BORDER_COLOR, &none as *const _ as _, 4);
        Ok(hwnd)
    }
}

extern "system" fn switch_proc(hwnd: HWND, msg: u32, wp: WPARAM, lp: LPARAM) -> LRESULT {
    let r = std::panic::catch_unwind(|| crate::window::with_app(|a| a.appswitch_message(msg, wp, lp)).flatten());
    match r {
        Ok(Some(v)) => v,
        _ => unsafe { DefWindowProcW(hwnd, msg, wp, lp) },
    }
}
