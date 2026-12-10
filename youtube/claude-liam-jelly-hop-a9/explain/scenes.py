# A9 film, Explain beats E1-E4: show-tell drawings (Claude Code, session 06, 2026-12-09).
# The show-tell iso kit is pasted below unchanged (skill rule: paste, do not import), then the four scenes.
"""
iso_kit.py — the show-tell drawing kit. PASTE this block at the top of a reel's scenes.py;
do not import it (Gate A copies only scenes.py into its sandbox).

Drawn isometric objects in the Claude palette: cardboard boxes (closed, open, taped), dark
MCP blocks with ports, flat skill pages, server stacks with lights, checks, a cursor, pills,
and a WRITING KIT (quill, inkwell, paper, scribble lines, branching outline + the write_lines /
grow_tree animations that make the quill write). A PERSON IS NEVER AN ICON: `professor_bear(ratio, …)`
places a random Professor Bear portrait of the right aspect ratio (PROFESSOR BEAR LAW).
Pacing helpers read the reel's beat_sheet.json so scenes wait for their spoken phrase.

Every rule in ../SKILL.md "DRAWING LAWS" is already obeyed by these primitives; keep it that
way when you add one (label beside, never inside; terracotta never under text; dim greys
with gaps for chart blocks; type floor 32).
"""
from manim import *
import numpy as np
import json as _json, os as _os

# ═════════════════════════════ ISO KIT (show-tell) ═════════════════════════════
STAGE = "#F2F0E9"; INK = "#3D3929"; TERRA = "#D97757"; DIM = "#8B8F96"; GHOST = "#D9D4C7"; CARD = "#FAF9F5"
BOX_TOP, BOX_L, BOX_R = "#F3E9D8", "#DCC9AA", "#C7AE86"          # kraft cardboard: top, left face, right face (deep enough for Gate V contrast)
BOX_IN1, BOX_IN2, BOX_FLOOR = "#CDB894", "#BFA67E", "#B39A72"     # inside walls + floor
DARK_TOP, DARK_L, DARK_R = "#3A3530", "#26221F", "#1E1B18"        # MCP / server blocks
PAGE_TOP, PAGE_L, PAGE_R = "#FFFFFF", "#ECE7DF", "#E2DCD2"         # skill pages
BAR1, BAR2, BAR3 = "#8B8F96", "#B4AFA6", "#D9D4C7"                # chart segments, dim to ghost
SERIF = "EB Garamond"
C30 = 0.8660254
config.background_color = STAGE


def T(s, size=36, color=INK, bold=False):
    return Text(s, font=SERIF, color=color, font_size=size, weight="BOLD" if bold else "NORMAL")


class Iso:
    """Isometric projection: x runs right-up, y runs left-up, z runs up. (ox, oy) is where (0,0,0) lands."""
    def __init__(self, ox=0.0, oy=0.0, s=1.0):
        self.ox, self.oy, self.s = ox, oy, s

    def p(self, x, y, z=0.0):
        return np.array([self.ox + (x - y) * C30 * self.s, self.oy + (x + y) * 0.5 * self.s + z * self.s, 0.0])

    def v(self, dx, dy, dz=0.0):
        return self.p(dx, dy, dz) - self.p(0, 0, 0)

    def quad(self, pts, fill, stroke=INK, sw=4):
        return Polygon(*[self.p(*q) for q in pts], fill_color=fill, fill_opacity=1, stroke_color=stroke, stroke_width=sw)

    def box(self, x0, y0, z0, w, d, h, top=BOX_TOP, left=BOX_L, right=BOX_R, sw=4):
        """Closed box: the two front faces (x = x0 and y = y0) plus the top."""
        x1, y1, z1 = x0 + w, y0 + d, z0 + h
        return VGroup(
            self.quad([(x0, y0, z0), (x0, y1, z0), (x0, y1, z1), (x0, y0, z1)], left, sw=sw),
            self.quad([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], right, sw=sw),
            self.quad([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], top, sw=sw))

    def open_box(self, x0, y0, z0, w, d, h):
        """(back, front): floor + inner back walls, then the front walls. Put contents between them."""
        x1, y1, z1 = x0 + w, y0 + d, z0 + h
        back = VGroup(
            self.quad([(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0)], BOX_FLOOR),
            self.quad([(x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)], BOX_IN1),
            self.quad([(x0, y1, z0), (x1, y1, z0), (x1, y1, z1), (x0, y1, z1)], BOX_IN2))
        front = VGroup(
            self.quad([(x0, y0, z0), (x0, y1, z0), (x0, y1, z1), (x0, y0, z1)], BOX_L),
            self.quad([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], BOX_R))
        back.set_z_index(0); front.set_z_index(2)
        return back, front

    def tape(self, x0, y0, z1, w, d, drop=0.35, t=0.22):
        """Terracotta tape across the top (along x) and down the left front face."""
        ym = y0 + d / 2
        return VGroup(
            self.quad([(x0, ym - t, z1), (x0 + w, ym - t, z1), (x0 + w, ym + t, z1), (x0, ym + t, z1)], TERRA, sw=0),
            self.quad([(x0, ym - t, z1), (x0, ym + t, z1), (x0, ym + t, z1 - drop), (x0, ym - t, z1 - drop)], TERRA, sw=0))

    def mcp(self, x0, y0, z0, w=1.3, d=1.3, h=0.7):
        """Dark MCP block with two light ports on its right front face."""
        body = self.box(x0, y0, z0, w, d, h, DARK_TOP, DARK_L, DARK_R)
        ports = VGroup(*[self.box(x0 + w * f, y0 - 0.18, z0 + h * 0.3, w * 0.16, 0.18, h * 0.3, GHOST, BOX_IN1, BOX_IN2, sw=1)
                         for f in (0.22, 0.58)])
        return VGroup(body, ports)

    def page(self, x0, y0, z0, w=1.1, d=1.4):
        """A skill page lying flat: white slab, three ghost text lines, one terracotta dot."""
        slab = self.box(x0, y0, z0, w, d, 0.06, PAGE_TOP, PAGE_L, PAGE_R, sw=1.5)
        zt = z0 + 0.06
        lines = VGroup(*[Line(self.p(x0 + 0.2, y0 + d * f, zt), self.p(x0 + w - 0.2, y0 + d * f, zt), color=GHOST, stroke_width=4)
                         for f in (0.3, 0.5, 0.7)])
        dot = Dot(self.p(x0 + 0.2, y0 + d * 0.86, zt), radius=0.06, color=TERRA)
        return VGroup(slab, lines, dot)

    def server(self, x0, y0, z0, w=1.4, d=1.4, slab=0.42, n=3):
        """A stack of dark server slabs; returns (stack, lights) — lights start ghost, turn terracotta."""
        stack = VGroup(*[self.box(x0, y0, z0 + i * (slab + 0.04), w, d, slab, DARK_TOP, DARK_L, DARK_R) for i in range(n)])
        lights = VGroup(*[Dot(self.p(x0 + 0.25, y0, z0 + i * (slab + 0.04) + slab / 2), radius=0.06, color=GHOST) for i in range(n)])
        return stack, lights


def ease_in(t):
    """Quadratic ease-in (things dropping into a box). Local: Gate A's stub has no ease_in_quad."""
    return t * t


def check(x, y, s=0.2, color=INK, w=7):
    return VGroup(Line([x - s, y, 0], [x - s * 0.3, y - s * 0.75, 0], color=color, stroke_width=w),
                  Line([x - s * 0.3, y - s * 0.75, 0], [x + s * 1.1, y + s * 0.85, 0], color=color, stroke_width=w))


def cursor(x, y, s=0.45):
    return Polygon([x, y, 0], [x, y - s, 0], [x + s * 0.28, y - s * 0.72, 0], [x + s * 0.62, y - s * 0.66, 0],
                   fill_color=INK, fill_opacity=1, stroke_color=CARD, stroke_width=2)


def pill(x, y, w, h=0.62, fill="#FFFFFF"):
    return RoundedRectangle(width=w, height=h, corner_radius=h / 2, fill_color=fill, fill_opacity=1, stroke_width=0).move_to([x, y, 0])


# ═════════════════════════════ WRITING KIT (quill, ink, paper, scribble) ═════════════════════════════
# Added 2026-10-07 from Bear's two reference drawings: a quill drawing a branching outline on a
# scroll, and three scattered pages of scribbled handwriting with a quill. Use when a beat is
# about writing, drafting, authorship, notes, a manuscript, a log, a letter, a signature.
# Terracotta here is only the ink drop and the outline's nodes (dots) — never the lines.


def quill(x, y, s=1.0, angle=0.0, color=INK, fill=BOX_TOP):
    """A drawn quill with its NIB at (x, y); the feather points up-right. `g.nib` is the nib point.
    Kraft-filled feather, ink outline, a shaft line and one barb. Rotate with `angle` (radians)."""
    o = np.array([x, y, 0.0])
    def P(u, v):  # icon units (0..1) → scene, nib at origin, tip at (1, 1.1)·s
        return o + np.array([u * s, v * s, 0.0])
    body = VMobject(fill_color=fill, fill_opacity=1, stroke_color=color, stroke_width=4)
    body.set_points_smoothly([P(0.00, 0.00), P(0.12, 0.62), P(0.55, 1.02), P(1.00, 1.10),
                              P(0.95, 0.68), P(0.62, 0.22), P(0.00, 0.00)])
    shaft = Line(P(0.02, 0.02), P(0.98, 1.06), color=color, stroke_width=3)
    barb = Line(P(0.46, 0.50), P(0.40, 0.72), color=color, stroke_width=2.5)
    g = VGroup(body, shaft, barb)
    if angle:
        g.rotate(angle, about_point=o)
    g.nib = o.copy()
    return g


def inkwell(iso, x0=0.0, y0=0.0, z0=0.0, s=0.7):
    """A dark ink bottle (iso box + narrow neck) with one terracotta ink dot on the lid."""
    body = iso.box(x0, y0, z0, s, s, s * 0.9, DARK_TOP, DARK_L, DARK_R)
    neck = iso.box(x0 + s * 0.3, y0 + s * 0.3, z0 + s * 0.9, s * 0.4, s * 0.4, s * 0.25, DARK_TOP, DARK_L, DARK_R)
    drop = Dot(iso.p(x0 + s * 0.5, y0 + s * 0.5, z0 + s * 1.15), radius=0.07, color=TERRA)
    return VGroup(body, neck, drop)


def paper(x, y, w=2.4, h=3.0, tilt=0.0, fill=PAGE_TOP):
    """A flat 2-D sheet (the scattered-pages drawing): white page, ink outline, kraft drop shadow.
    `tilt` in radians. Returns a VGroup; `.sheet` is the page rectangle for placing lines on it."""
    shadow = Rectangle(width=w, height=h, fill_color=BOX_L, fill_opacity=1, stroke_width=0).move_to([x + 0.12, y - 0.12, 0])
    sheet = Rectangle(width=w, height=h, fill_color=fill, fill_opacity=1, stroke_color=INK, stroke_width=4).move_to([x, y, 0])
    g = VGroup(shadow, sheet)
    if tilt:
        g.rotate(tilt, about_point=[x, y, 0])
    g.sheet = sheet
    g.cx, g.cy, g.w, g.h, g.tilt = float(x), float(y), float(w), float(h), float(tilt)   # read these; never ask the stub for vertices
    return g


def scribble(x, y, w, amp=0.07, waves=None, color=INK, sw=4):
    """One wavy handwriting line from (x, y) rightwards for `w` units. Reads as script, never as type."""
    n = waves or max(3, int(round(w * 3)))
    pts = []
    for i in range(n * 4 + 1):
        t = i / (n * 4)
        pts.append([x + w * t, y + amp * np.sin(t * n * 2 * np.pi) * (0.6 + 0.4 * np.cos(t * 5.3)), 0])
    m = VMobject(stroke_color=color, stroke_width=sw)
    m.set_points_smoothly(pts)
    return m


def scribble_block(x, y, w, n=3, gap=0.34, last=0.62, color=INK, sw=4):
    """`n` scribble lines stacked downward from (x, y); the last one is `last`× as long (a paragraph end)."""
    return VGroup(*[scribble(x, y - i * gap, w * (last if i == n - 1 else 1.0), color=color, sw=sw) for i in range(n)])


def scribbles_on(page, n=3, inset=0.3, gap=0.34, color=INK, sw=4):
    """Scribble lines laid on a `paper()` group, following its tilt (uses the page's stored geometry)."""
    w = page.w - 2 * inset
    g = scribble_block(page.cx - w / 2, page.cy + page.h / 2 - inset - 0.1, w, n=n, gap=gap, color=color, sw=sw)
    if abs(page.tilt) > 1e-3:
        g.rotate(page.tilt, about_point=[page.cx, page.cy, 0])
    return g


def outline_tree(x, y, h=1.6, levels=2, spread=0.55, color=INK, node=TERRA):
    """A branching outline (the scroll drawing): a trunk rising from (x, y), forking `levels` times,
    a terracotta dot at every tip. Returns VGroup(lines, dots) — draw lines first, dots last."""
    lines, dots = VGroup(), VGroup()
    def grow(px, py, length, lvl, dx):
        qx, qy = px + dx, py + length
        lines.add(Line([px, py, 0], [qx, qy, 0], color=color, stroke_width=4))
        if lvl == 0:
            dots.add(Dot([qx, qy, 0], radius=0.075, color=node))
            return
        for d in (-spread, spread):
            grow(qx, qy, length * 0.62, lvl - 1, d * (0.75 ** (levels - lvl)))
    grow(x, y, h * 0.42, levels, 0.0)
    g = VGroup(lines, dots)
    g.lines, g.dots = lines, dots
    return g


def write_lines(self, q, lines, speed=1.6, hop=0.22, dip=0.06):
    """Animate the quill `q` WRITING each line in `lines`: the nib hops to the line's start, then the
    line draws while the nib rides its tip (the writing motion). `speed` is scene units per second.
    Call between `until()` phrases so each line lands on its words. Works with the midpoint guard."""
    for ln in lines:
        start = np.array(ln.get_start(), dtype=float)
        self.play(q.animate.shift(start - q.nib), run_time=hop, rate_func=smooth)
        q.nib = start.copy()
        off = np.array(q.get_center(), dtype=float) - q.nib
        def ride(m, a, ln=ln, off=off):
            m.move_to(np.array(ln.point_from_proportion(min(1.0, a)), dtype=float) + off)
        try:
            length = float(ln.get_arc_length())
        except Exception:          # Gate A's stub has no arc length; any positive number keeps the check moving
            length = 2.0
        rt = max(0.35, length / speed)
        self.play(Create(ln), UpdateFromAlphaFunc(q, ride), run_time=rt, rate_func=linear)
        q.nib = np.array(ln.get_end(), dtype=float)
        # the small lift between lines keeps the quill from fusing with the ink at GATE T's midpoint
        q.shift([0, dip, 0]); q.nib = q.nib + np.array([0, dip, 0])


def grow_tree(self, q, tree, per=0.45):
    """Animate the quill drawing an `outline_tree`: each segment draws as the nib rides it; dots land last."""
    for ln in tree.lines:
        start = np.array(ln.get_start(), dtype=float)
        self.play(q.animate.shift(start - q.nib), run_time=0.18, rate_func=smooth)
        q.nib = start.copy()
        off = np.array(q.get_center(), dtype=float) - q.nib
        def ride(m, a, ln=ln, off=off):
            m.move_to(np.array(ln.point_from_proportion(min(1.0, a)), dtype=float) + off)
        self.play(Create(ln), UpdateFromAlphaFunc(q, ride), run_time=per, rate_func=linear)
        q.nib = np.array(ln.get_end(), dtype=float)
    self.play(LaggedStart(*[GrowFromCenter(d) for d in tree.dots], lag_ratio=0.15), run_time=0.6)


# ═════════════════════════════ PROFESSOR BEAR (a person is never an icon) ═════════════════════════════
# PROFESSOR BEAR LAW (Bear, 2026-10-07): when a beat needs an icon of a person, or Professor Bear himself,
# do not draw a person token and do not pull a person icon. Show one of the Professor Bear portraits in
# brutalist.art/professor-bear/, chosen at random among those of the right aspect ratio (1x1 · 2x3 · 16x9).
# `./art bear <ratio> --seed <beat>` picks the same way from the shell.
def _pb_dir():
    env = _os.environ.get("ART_HOME")
    cands = [env and _os.path.join(env, "professor-bear")]
    here = _os.path.dirname(_os.path.abspath(__file__))
    for _ in range(8):
        cands.append(_os.path.join(here, "brutalist.art", "professor-bear"))
        cands.append(_os.path.join(here, "professor-bear"))
        here = _os.path.dirname(here)
    cands.append("/Users/bear/Documents/CoWork/bear-textbooks/books/brutalist.art/professor-bear")
    for c in cands:
        if c and _os.path.isdir(c):
            return c
    return cands[-1]


_PB_RATIOS = {"1x1": (1.0, 287), "2x3": (2 / 3, 46), "16x9": (16 / 9, 13)}


def _pb_circle(path):
    """A circular cut (alpha outside the circle), cached beside the set in _crops/. Cropping is fine (Bear, 2026-10-07)."""
    from PIL import Image as _Im, ImageDraw as _Dr
    out_dir = _os.path.join(_os.path.dirname(path), "_crops"); _os.makedirs(out_dir, exist_ok=True)
    out = _os.path.join(out_dir, _os.path.splitext(_os.path.basename(path))[0] + "-circle.png")
    if not _os.path.exists(out):
        im = _Im.open(path).convert("RGBA"); w, h = im.size; s = min(w, h); top = max(0, (h - s) // 3)
        im = im.crop(((w - s) // 2, top, (w - s) // 2 + s, top + s))
        mask = _Im.new("L", (s, s), 0); _Dr.Draw(mask).ellipse((0, 0, s - 1, s - 1), fill=255)
        im.putalpha(mask); im.save(out)
    return out


def professor_bear(ratio="2x3", height=3.0, seed=None, x=0.0, y=0.0, frame=True, shape="rect"):
    """A Professor Bear portrait (random within `ratio`; `seed` = the beat id for a stable pick across re-renders).
    Returns a Group: kraft drop shadow, the photo, an ink frame. Place with `x, y`; size with `height`.
    `shape="circle"` gives a round cut (use a 1x1 portrait). Cropping is fine: circle, rounded square, tight head shot."""
    import random as _random
    ar, n = _PB_RATIOS[ratio]
    k = _random.Random(str(seed) if seed is not None else None).randint(1, n)
    path = _os.path.join(_pb_dir(), f"professor-bear-{ratio}-{k:02d}.png")
    circle = shape == "circle"
    if circle:
        ar = 1.0
    w = height * ar
    if circle:
        shadow = Circle(radius=height / 2, fill_color=BOX_L, fill_opacity=1, stroke_width=0).move_to([x + 0.12, y - 0.12, 0])
        border = Circle(radius=height / 2, stroke_color=INK, stroke_width=4, fill_opacity=0).move_to([x, y, 0])
    else:
        shadow = Rectangle(width=w, height=height, fill_color=BOX_L, fill_opacity=1, stroke_width=0).move_to([x + 0.12, y - 0.12, 0])
        border = Rectangle(width=w, height=height, stroke_color=INK, stroke_width=4, fill_opacity=0).move_to([x, y, 0])
    try:
        img = ImageMobject(_pb_circle(path) if circle else path)
        img.height = height
        img.move_to([x, y, 0])
    except Exception:
        img = Rectangle(width=w, height=height, fill_color=BAR2, fill_opacity=1, stroke_width=0).move_to([x, y, 0])
    g = Group(shadow, img, border) if frame else Group(img)
    g.path = path
    return g


# ═════════════════════════════ pacing (narration is the clock) ═════════════════════════════
try:
    _SHEET = _json.load(open(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "beat_sheet.json")))
    _TARGET = {b["beat_id"]: float(b.get("actual_duration_s") or b.get("estimated_duration_s") or 0) for b in _SHEET["beats"]}
    _NARR = {b["beat_id"]: b["narration_text"] for b in _SHEET["beats"]}
except Exception:
    _TARGET, _NARR = {}, {}


def _elapsed(self):
    rt = getattr(getattr(self, "renderer", None), "time", None)
    return float(rt) if isinstance(rt, (int, float)) else 0.0


def until(self, phrase, lead=0.25):
    """Wait until `phrase` is spoken (its character share of the narration × the measured audio)."""
    bid = type(self).__name__.split("_")[0]
    n, target = _NARR.get(bid, ""), _TARGET.get(bid, 0)
    if not n or not target or phrase not in n:
        return
    gap = target * n.index(phrase) / len(n) - lead - _elapsed(self)
    if gap > 0.05:
        self.wait(gap)


def finish(self):
    target = _TARGET.get(type(self).__name__.split("_")[0], 0)
    self.wait(max(0.3, target - _elapsed(self)) if target else 2.0)


# ═════════════════════════════ A9 Explain scenes ═════════════════════════════
# Cast, kept the same in every beat (show-tell law 4): kraft blocks are states, a terracotta dot is
# "where the fork is now", an ink fork head is the fork, a ghost bar is the warning's clock.

def fork_head(x, y, s=1.0):
    """A plain ink fork head: four tines and a bar, tips down at (x, y)."""
    tines = VGroup(*[Rectangle(width=0.16 * s, height=0.9 * s, fill_color=BOX_R, fill_opacity=1, stroke_color=INK,
                               stroke_width=4).move_to([x + (i - 1.5) * 0.34 * s, y + 0.45 * s, 0]) for i in range(4)])
    bar = Rectangle(width=1.35 * s, height=0.2 * s, fill_color=BOX_R, fill_opacity=1, stroke_color=INK,
                    stroke_width=4).move_to([x, y + 1.0 * s, 0])
    handle = Rectangle(width=0.2 * s, height=1.2 * s, fill_color=BOX_R, fill_opacity=1, stroke_color=INK,
                       stroke_width=4).move_to([x, y + 1.7 * s, 0])
    return VGroup(handle, bar, tines)


def station_positions(cx=0.0, cy=-0.2, rx=4.2, ry=1.9):
    return [np.array([cx + rx * np.cos(a), cy + ry * np.sin(a), 0.0]) for a in np.linspace(np.pi / 2, np.pi / 2 - 2 * np.pi, 6)[:5]]


class E1_StateLoop(Scene):
    """A finite state machine: five states on a loop, one current state, rules move it on."""
    def construct(self):
        iso = Iso(0, 0, 0.55)
        pos = station_positions()
        blocks = VGroup()
        for p in pos:
            b = Iso(p[0] - 0.6, p[1] - 0.35, 0.55).box(0, 0, 0, 1.2, 1.2, 0.6)
            blocks.add(b)
        self.play(LaggedStart(*[FadeIn(b, shift=DOWN * 0.3) for b in blocks], lag_ratio=0.15), run_time=1.4)
        arrows = VGroup(*[CurvedArrow(pos[i] + (pos[(i + 1) % 5] - pos[i]) * 0.28, pos[(i + 1) % 5] - (pos[(i + 1) % 5] - pos[i]) * 0.28,
                                      angle=-0.35, color=INK, stroke_width=5, tip_length=0.22) for i in range(5)])
        self.play(LaggedStart(*[Create(a) for a in arrows], lag_ratio=0.2), run_time=1.6)
        lab_state = T("state", 40).next_to(blocks[0], UP, buff=0.35)
        lab_rule = T("rule", 40).move_to((pos[0] + pos[1]) / 2 + np.array([0.9, 0.55, 0]))
        self.play(FadeIn(lab_state), FadeIn(lab_rule), run_time=0.6)
        until(self, "one state at a time")
        dot = Dot(pos[0] + np.array([0, 0.62, 0]), radius=0.16, color=TERRA)
        self.play(GrowFromCenter(dot), run_time=0.5)
        for i in range(1, 6):
            self.play(dot.animate.move_to(pos[i % 5] + np.array([0, 0.62, 0])), run_time=0.7)
            self.wait(0.25)
        finish(self)


class E2_FearFSM(Scene):
    """F.E.A.R. (Orkin, GDC 2006): a three-state FSM with a planner on top."""
    def construct(self):
        iso = Iso(-1.6, -2.0, 0.8)
        blocks = VGroup(*[iso.box(i * 1.9, 0, 0, 1.3, 1.3, 0.7, DARK_TOP, DARK_L, DARK_R) for i in range(3)])
        self.play(LaggedStart(*[FadeIn(b, shift=DOWN * 0.3) for b in blocks], lag_ratio=0.25), run_time=1.4)
        lab3 = T("three states", 40).next_to(blocks, DOWN, buff=0.45)
        self.play(FadeIn(lab3), run_time=0.5)
        cap = T("per Orkin, GDC 2006", 32, color=INK).move_to([-4.1, -2.8, 0])   # fixed: inside the ±6.2 × ±3.3 safe area (Gate B, session 07)
        self.play(FadeIn(cap), run_time=0.4)
        until(self, "planner")
        sheet = paper(0.4, 2.0, w=3.0, h=1.5, tilt=0.0)
        tree = outline_tree(0.4, 1.45, h=1.0, levels=2, spread=0.6)
        self.play(FadeIn(sheet, shift=DOWN * 0.4), run_time=0.7)
        self.play(Create(tree), run_time=1.0)
        labp = T("planner", 40).next_to(sheet, RIGHT, buff=0.4)
        self.play(FadeIn(labp), run_time=0.4)
        links = VGroup(*[Line(np.array([0.4, 1.2, 0]), blocks[i].get_top() + np.array([0, 0.08, 0]), color="#9C8462", stroke_width=4)
                         for i in range(3)])
        self.play(LaggedStart(*[Create(l) for l in links], lag_ratio=0.2), run_time=0.9)
        finish(self)


class E3_Committed(Scene):
    """Our design choice: once the warning starts, the strike is committed (72 ticks, whatever the jelly does)."""
    def construct(self):
        fh = fork_head(-4.3, 0.55, 1.0)
        plate = Iso(-4.3, -0.9, 0.9).box(0, 0, 0, 1.6, 1.6, 0.12, PAGE_TOP, PAGE_L, PAGE_R, sw=3)
        self.play(FadeIn(plate), FadeIn(fh, shift=DOWN * 0.2), run_time=0.8)
        n = 12
        segs = VGroup(*[Rectangle(width=0.42, height=0.42, fill_color=GHOST, fill_opacity=1, stroke_color="#9C8462",
                                  stroke_width=3).move_to([-0.6 + i * 0.5, 1.6, 0]) for i in range(n)])
        self.play(FadeIn(segs), run_time=0.5)
        lab_w = T("72 ticks", 40).next_to(segs, UP, buff=0.35)
        lab_c = T("our choice", 40).next_to(segs, DOWN, buff=0.45)
        self.play(FadeIn(lab_w), FadeIn(lab_c), run_time=0.5)
        jelly = RoundedRectangle(width=0.7, height=0.6, corner_radius=0.18, fill_color=BOX_L, fill_opacity=1,
                                 stroke_color=INK, stroke_width=4).move_to([-4.3, 0.15, 0])
        self.play(FadeIn(jelly), run_time=0.3)
        until(self, "leaves")
        for i in range(n):
            self.play(segs[i].animate.set_fill(BAR1), run_time=0.22)
            if i == 3:
                self.play(jelly.animate.move_to([3.4, -1.6, 0]), run_time=0.6)
        shadow = Ellipse(width=1.5, height=0.3, fill_color=INK, fill_opacity=0.35, stroke_width=0).move_to([-4.3, -0.1, 0])
        self.play(FadeIn(shadow), fh.animate.shift(DOWN * 0.8), run_time=0.35)
        self.play(GrowFromCenter(check(3.4, -0.75, 0.3)), run_time=0.4)
        finish(self)


class E4_Exercises(Scene):
    """The learner's three exercises, one objective each, each with its own check."""
    def construct(self):
        crates = VGroup()
        for i in range(3):
            back, front = Iso(-4.4 + i * 3.4, -1.2, 0.8).open_box(0, 0, 0, 1.5, 1.5, 0.9)
            crates.add(VGroup(back, front))
        self.play(LaggedStart(*[FadeIn(c, shift=UP * 0.3) for c in crates], lag_ratio=0.3), run_time=1.5)
        labs = VGroup(*[T(s, 40).next_to(crates[i], DOWN, buff=0.4) for i, s in enumerate(["detect", "commit", "recover"])])
        self.play(LaggedStart(*[FadeIn(l) for l in labs], lag_ratio=0.25), run_time=0.9)
        until(self, "check")
        for i in range(3):
            c = check(crates[i].get_center()[0] + 0.1, crates[i].get_top()[1] + 0.7, 0.32)
            self.play(Create(c), run_time=0.55)
            self.wait(0.3)
        finish(self)


# ═════════════════════════════ A9 Close scenes (session 07, 2026-12-10) ═════════════════════════════
# Same cast as E4: open kraft crates are "work", ink checks are passing checks, paper sheets are written work.

class K1_ProveJudge(Scene):
    """What the checks prove (left crate, checks land) and what they can't (right crate stays open: people judge)."""
    def construct(self):
        crates = VGroup()
        for i in range(2):
            back, front = Iso(-3.9 + i * 5.2, -1.2, 0.8).open_box(0, 0, 0, 1.5, 1.5, 0.9)
            crates.add(VGroup(back, front))
        self.play(LaggedStart(*[FadeIn(c, shift=UP * 0.3) for c in crates], lag_ratio=0.3), run_time=1.2)
        labs = VGroup(*[T(s, 40).next_to(crates[i], DOWN, buff=0.4) for i, s in enumerate(["checks prove", "eyes judge"])])
        self.play(LaggedStart(*[FadeIn(l) for l in labs], lag_ratio=0.25), run_time=0.8)
        until(self, "tick by tick")
        for j in range(3):
            c = check(crates[0].get_center()[0] - 0.7 + j * 0.75, crates[0].get_top()[1] + 0.7, 0.28)
            self.play(Create(c), run_time=0.5)
            self.wait(0.2)
        until(self, "What they can")
        ring = Circle(radius=0.42, color=INK, stroke_width=6).move_to([crates[1].get_center()[0], crates[1].get_top()[1] + 0.85, 0])
        self.play(GrowFromCenter(ring), run_time=0.6)
        finish(self)


class K4_HumanAI(Scene):
    """Who did what: Kiran's crate (decisions, the learner, objectives) and Claude Code's crate (code, tests, drafts)."""
    def construct(self):
        crates = VGroup()
        for i in range(2):
            back, front = Iso(-3.9 + i * 5.2, -1.2, 0.8).open_box(0, 0, 0, 1.5, 1.5, 0.9)
            crates.add(VGroup(back, front))
        self.play(LaggedStart(*[FadeIn(c, shift=UP * 0.3) for c in crates], lag_ratio=0.3), run_time=1.2)
        labs = VGroup(*[T(s, 40).next_to(crates[i], DOWN, buff=0.4) for i, s in enumerate(["Kiran", "Claude Code"])])
        self.play(LaggedStart(*[FadeIn(l) for l in labs], lag_ratio=0.25), run_time=0.8)
        until(self, "Kiran decided")
        for j in range(2):
            sheet = paper(crates[0].get_center()[0] - 0.45 + j * 0.9, crates[0].get_top()[1] + 0.95, w=0.8, h=1.0, tilt=0.0)
            self.play(FadeIn(sheet, shift=DOWN * 0.3), run_time=0.5)
        until(self, "Claude Code wrote")
        for j in range(2):
            sheet = paper(crates[1].get_center()[0] - 0.45 + j * 0.9, crates[1].get_top()[1] + 0.95, w=0.8, h=1.0, tilt=0.0)
            self.play(FadeIn(sheet, shift=DOWN * 0.3), run_time=0.5)
        finish(self)
