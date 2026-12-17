#!/usr/bin/env python3
"""Draws the game's UI icons as SVG (cartoon style: thick dark outline, glossy gradient, white shine)."""
import math, os, sys

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
O = "#2a2340"   # outline (same ink as the game UI)
SW = 18         # outline width

def grad(gid, top, bottom, x2="0", y2="1"):
    return f'<linearGradient id="{gid}" x1="0" y1="0" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/></linearGradient>'

def svg(defs, body, w=512, h=512):
    shadow = f'<ellipse cx="{w/2}" cy="{h-34}" rx="{w*0.34}" ry="20" fill="#000" opacity="0.18"/>' if w == 512 else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<defs>{defs}</defs>{shadow}{body}</svg>')

def shine(cx, cy, rx, ry, rot=-25, op=0.55):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="#fff" opacity="{op}" transform="rotate({rot} {cx} {cy})"/>'

def st(fill):  # fill + outline style
    return f'fill="{fill}" stroke="{O}" stroke-width="{SW}" stroke-linejoin="round" stroke-linecap="round"'

icons = {}

# ---------- Pets: paw ----------
d = grad("paw", "#f2fbff", "#7cc4ff")
b = ""
for cx, cy, r in [(122, 210, 54), (200, 128, 58), (312, 128, 58), (390, 210, 54)]:
    b += f'<circle cx="{cx}" cy="{cy}" r="{r}" {st("url(#paw)")}/>'
b += f'<path d="M256 238 C 330 238 400 300 400 370 C 400 430 350 450 300 440 C 275 435 237 435 212 440 C 162 450 112 430 112 370 C 112 300 182 238 256 238 Z" {st("url(#paw)")}/>'
b += shine(220, 290, 46, 22) + shine(190, 105, 18, 10) + shine(300, 105, 18, 10)
icons["Pets"] = svg(d, b)

# ---------- Eggs: spotted egg ----------
d = grad("egg", "#fffaf0", "#ffd27a") + '<clipPath id="eggc"><path d="M256 46 C 370 46 432 222 432 318 C 432 420 356 474 256 474 C 156 474 80 420 80 318 C 80 222 142 46 256 46 Z"/></clipPath>'
b = '<path d="M256 46 C 370 46 432 222 432 318 C 432 420 356 474 256 474 C 156 474 80 420 80 318 C 80 222 142 46 256 46 Z" fill="url(#egg)"/>'
b += '<g clip-path="url(#eggc)">'
b += '<path d="M60 300 L120 260 L180 310 L240 255 L300 310 L360 255 L420 305 L470 270 L470 360 L60 360 Z" fill="#b06cff" stroke="#2a2340" stroke-width="10" stroke-linejoin="round"/>'
for cx, cy, r, c in [(190, 160, 30, "#ff6fa8"), (320, 190, 24, "#5cc8ff"), (250, 420, 34, "#7ddc5a"), (360, 410, 20, "#ff6fa8"), (150, 410, 18, "#5cc8ff")]:
    b += f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{c}" stroke="{O}" stroke-width="8"/>'
b += '</g>'
b += f'<path d="M256 46 C 370 46 432 222 432 318 C 432 420 356 474 256 474 C 156 474 80 420 80 318 C 80 222 142 46 256 46 Z" fill="none" stroke="{O}" stroke-width="{SW}"/>'
b += shine(185, 120, 40, 22, -40)
icons["Eggs"] = svg(d, b)

# ---------- Upgrades: bars + arrow ----------
d = grad("y", "#fff27a", "#ffb800") + grad("o", "#ffc27a", "#ff7a1a") + grad("gr", "#9dff8a", "#2fbf3a") + grad("ar", "#b8ff9a", "#26c23b")
b = ""
for x, top, g in [(70, 310, "y"), (196, 230, "o"), (322, 150, "gr")]:
    b += f'<rect x="{x}" y="{top}" width="110" height="{460-top}" rx="18" {st(f"url(#{g})")}/>'
    b += f'<rect x="{x+16}" y="{top+16}" width="22" height="{(460-top)*0.6}" rx="10" fill="#fff" opacity="0.5"/>'
arrow = "M70 250 L200 150 L270 205 L400 95"
b += f'<path d="{arrow}" fill="none" stroke="{O}" stroke-width="64" stroke-linecap="round" stroke-linejoin="round"/>'
b += f'<path d="M455 50 L345 70 L440 165 Z" {st("url(#ar)")}/>'
b += f'<path d="{arrow}" fill="none" stroke="url(#ar)" stroke-width="30" stroke-linecap="round" stroke-linejoin="round"/>'
icons["Upgrades"] = svg(d, b)

# ---------- Paper: toilet paper roll ----------
def roll(tx=0, ty=0, s=1.0):
    g = f'<g transform="translate({tx} {ty}) scale({s})">'
    g += f'<path d="M330 400 C 300 430 250 470 180 450 C 140 440 100 470 80 480 L 70 430 C 110 410 150 400 200 405 C 250 410 290 395 330 370 Z" {st("url(#paperS)")}/>'
    g += f'<path d="M150 110 L330 110 A 85 145 0 0 1 330 400 L150 400 A 85 145 0 0 1 150 110 Z" {st("url(#paper)")}/>'
    for yy in (175, 255, 335):
        g += f'<path d="M95 {yy} L300 {yy}" stroke="#c9d2e2" stroke-width="7" stroke-dasharray="4 14" stroke-linecap="round"/>'
    g += f'<ellipse cx="330" cy="255" rx="85" ry="145" {st("url(#face)")}/>'
    g += f'<ellipse cx="330" cy="255" rx="36" ry="62" fill="#c98c4e" stroke="{O}" stroke-width="12"/>'
    g += f'<ellipse cx="333" cy="257" rx="18" ry="36" fill="#5a3a22"/>'
    g += shine(190, 150, 70, 16, -4, 0.8)
    g += '</g>'
    return g
paper_defs = grad("paper", "#ffffff", "#d8dfec") + grad("face", "#ffffff", "#e6ebf5", "1", "0") + grad("paperS", "#ffffff", "#dfe5ef")
icons["Paper"] = svg(paper_defs, roll())

# ---------- Index: book with ? ----------
d = grad("book", "#c58bff", "#7a3fe0")
b = f'<rect x="140" y="78" width="290" height="372" rx="26" {st("#fffdf6")}/>'
for yy in (120, 160, 200):
    b += f'<path d="M415 {yy} L415 {yy+270}" stroke="#d9d3c3" stroke-width="5"/>'
b += f'<rect x="88" y="52" width="300" height="380" rx="30" {st("url(#book)")}/>'
b += f'<rect x="88" y="52" width="58" height="380" rx="24" fill="#5c2bb8" stroke="{O}" stroke-width="{SW}"/>'
b += f'<text x="268" y="330" text-anchor="middle" font-family="Fredoka" font-weight="700" font-size="230" fill="#ffe14a" stroke="{O}" stroke-width="16" paint-order="stroke">?</text>'
b += shine(250, 100, 70, 16, -5)
icons["Index"] = svg(d, b)

# ---------- Shop: cart ----------
d = grad("cart", "#8fd4ff", "#2f8cf0") + grad("box", "#fff27a", "#ffb800")
b = f'<rect x="170" y="78" width="110" height="100" rx="12" {st("url(#box)")}/>'
b += f'<circle cx="330" cy="130" r="56" {st("#ff5a6e")}/>' + shine(312, 108, 18, 10)
b += f'<path d="M30 70 L95 70 L150 330 L410 330" fill="none" stroke="{O}" stroke-width="44" stroke-linecap="round" stroke-linejoin="round"/>'
b += f'<path d="M30 70 L95 70 L150 330 L410 330" fill="none" stroke="#9aa3b5" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>'
b += f'<path d="M100 150 L470 150 L430 300 L135 300 Z" {st("url(#cart)")}/>'
for x in (190, 270, 350):
    b += f'<path d="M{x} 165 L{x-8} 290" stroke="#d8f0ff" stroke-width="10" stroke-linecap="round" opacity="0.8"/>'
b += f'<path d="M115 225 L450 225" stroke="#d8f0ff" stroke-width="10" stroke-linecap="round" opacity="0.8"/>'
for cx in (180, 380):
    b += f'<circle cx="{cx}" cy="410" r="44" {st("#4a4560")}/><circle cx="{cx}" cy="410" r="14" fill="#c9c6d6"/>'
icons["Shop"] = svg(d, b)

# ---------- Rewards: gift ----------
d = grad("gift", "#ff9ad0", "#ff3f9a") + grad("rib", "#fff27a", "#ffb800")
b = f'<path d="M256 150 C 180 40 90 90 130 150 C 150 175 210 170 256 150 Z" {st("url(#rib)")}/>'
b += f'<path d="M256 150 C 332 40 422 90 382 150 C 362 175 302 170 256 150 Z" {st("url(#rib)")}/>'
b += f'<rect x="92" y="236" width="328" height="226" rx="20" {st("url(#gift)")}/>'
b += f'<rect x="66" y="160" width="380" height="96" rx="20" {st("url(#gift)")}/>'
b += f'<rect x="222" y="160" width="68" height="302" {st("url(#rib)")}/>'
b += f'<circle cx="256" cy="152" r="32" {st("url(#rib)")}/>'
b += shine(150, 190, 50, 14, -5) + shine(140, 300, 20, 40, 0, 0.35)
icons["Rewards"] = svg(d, b)

# ---------- Achievements: star ----------
def star_pts(cx, cy, R, r, n=5, rot=-90):
    pts = []
    for i in range(n * 2):
        a = math.radians(rot + i * 180 / n)
        rr = R if i % 2 == 0 else r
        pts.append(f"{cx + rr*math.cos(a):.1f},{cy + rr*math.sin(a):.1f}")
    return " ".join(pts)
d = grad("star", "#fff59a", "#ffb000")
b = f'<polygon points="{star_pts(256, 272, 226, 108)}" {st("url(#star)")} stroke-width="22"/>'
b += f'<polygon points="{star_pts(256, 272, 140, 66)}" fill="#fff" opacity="0.25"/>'
b += shine(190, 210, 40, 18, -30)
b += f'<circle cx="222" cy="280" r="14" fill="{O}"/><circle cx="290" cy="280" r="14" fill="{O}"/>'
b += f'<path d="M226 320 Q256 345 286 320" fill="none" stroke="{O}" stroke-width="10" stroke-linecap="round"/>'
icons["Achievements"] = svg(d, b)

# ---------- circular arrows (Rebirth / Auto) ----------
def arc_arrow(cx, cy, R, a0, a1, color, width=46):
    x0, y0 = cx + R*math.cos(math.radians(a0)), cy + R*math.sin(math.radians(a0))
    x1, y1 = cx + R*math.cos(math.radians(a1)), cy + R*math.sin(math.radians(a1))
    large = 1 if (a1 - a0) % 360 > 180 else 0
    path = f"M{x0:.1f} {y0:.1f} A {R} {R} 0 {large} 1 {x1:.1f} {y1:.1f}"
    # arrowhead at the end, pointing along the circle (clockwise)
    t = math.radians(a1)
    tx, ty = -math.sin(t), math.cos(t)           # tangent
    nx, ny = math.cos(t), math.sin(t)            # normal
    tip = (x1 + tx*70, y1 + ty*70)
    p1 = (x1 + nx*62, y1 + ny*62)
    p2 = (x1 - nx*62, y1 - ny*62)
    head = f"{tip[0]:.1f},{tip[1]:.1f} {p1[0]:.1f},{p1[1]:.1f} {p2[0]:.1f},{p2[1]:.1f}"
    g = f'<path d="{path}" fill="none" stroke="{O}" stroke-width="{width+SW*2}" stroke-linecap="round"/>'
    g += f'<polygon points="{head}" {st(color)}/>'
    g += f'<path d="{path}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round"/>'
    return g
d = grad("reb", "#ffb27a", "#ff3b3b")
b = arc_arrow(256, 256, 165, 200, 330, "url(#reb)") + arc_arrow(256, 256, 165, 20, 150, "url(#reb)")
b += f'<polygon points="{star_pts(256, 262, 82, 38)}" {st("#ffd23a")}/>'
icons["Rebirth"] = svg(d, b)

d = grad("auto", "#9dff8a", "#22b83a")
b = arc_arrow(256, 256, 170, 130, 400, "url(#auto)")
b += f'<path d="M215 180 L335 256 L215 332 Z" {st("#ffffff")}/>'
icons["Auto"] = svg(d, b)

# ---------- Worlds: globe ----------
d = '<radialGradient id="sea" cx="0.35" cy="0.3" r="0.8"><stop offset="0" stop-color="#9fe2ff"/><stop offset="1" stop-color="#2878e0"/></radialGradient>' + grad("land", "#a8ff7a", "#36b83a") + '<clipPath id="gc"><circle cx="256" cy="256" r="200"/></clipPath>'
b = '<circle cx="256" cy="256" r="200" fill="url(#sea)"/><g clip-path="url(#gc)">'
b += f'<path d="M80 150 C 130 90 220 100 240 150 C 260 200 200 230 210 280 C 220 330 150 350 110 310 C 70 270 50 190 80 150 Z" fill="url(#land)" stroke="{O}" stroke-width="10"/>'
b += f'<path d="M300 90 C 360 80 440 130 450 200 C 455 250 400 260 360 240 C 320 220 330 180 300 160 C 270 140 270 100 300 90 Z" fill="url(#land)" stroke="{O}" stroke-width="10"/>'
b += f'<path d="M300 330 C 340 300 420 310 430 360 C 440 420 360 460 320 430 C 280 400 270 350 300 330 Z" fill="url(#land)" stroke="{O}" stroke-width="10"/>'
b += '</g>'
b += f'<circle cx="256" cy="256" r="200" fill="none" stroke="{O}" stroke-width="{SW}"/>'
b += f'<ellipse cx="256" cy="256" rx="240" ry="70" fill="none" stroke="{O}" stroke-width="34" transform="rotate(-20 256 256)"/>'
b += f'<ellipse cx="256" cy="256" rx="240" ry="70" fill="none" stroke="#ffd23a" stroke-width="16" transform="rotate(-20 256 256)"/>'
b += f'<path d="M60 300 A 200 200 0 0 0 452 212" fill="none" stroke="none"/>'
b += shine(190, 150, 50, 24, -35)
icons["Worlds"] = svg(d, b)

# ---------- Settings: gear ----------
pts = []
for i in range(16):
    a0 = math.radians(i * 22.5 - 5)
    a1 = math.radians(i * 22.5 + 5)
    R = 220 if i % 2 == 0 else 170
    pts.append(f"{256 + R*math.cos(a0):.1f},{256 + R*math.sin(a0):.1f}")
    pts.append(f"{256 + R*math.cos(a1):.1f},{256 + R*math.sin(a1):.1f}")
# smoother: use 8 teeth
pts = []
for i in range(8):
    base = i * 45
    for a, R in [(base - 13, 172), (base - 9, 222), (base + 9, 222), (base + 13, 172), (base + 32, 172)]:
        pts.append(f"{256 + R*math.cos(math.radians(a)):.1f},{256 + R*math.sin(math.radians(a)):.1f}")
d = grad("gear", "#e8ecf5", "#8d95aa")
b = f'<polygon points="{" ".join(pts)}" {st("url(#gear)")}/>'
b += f'<circle cx="256" cy="256" r="70" fill="#5b6078" stroke="{O}" stroke-width="{SW}"/>'
b += shine(190, 150, 46, 18, -35)
icons["Settings"] = svg(d, b)

# ---------- Launch: flying roll with speed lines ----------
d = paper_defs + grad("fire", "#fff27a", "#ff5a1a", "1", "0")
b = ""
for y, w in [(170, 170), (255, 210), (340, 160)]:
    b += f'<path d="M{40} {y} L{40+w} {y}" stroke="{O}" stroke-width="40" stroke-linecap="round"/>'
    b += f'<path d="M{40} {y} L{40+w} {y}" stroke="url(#fire)" stroke-width="20" stroke-linecap="round"/>'
b += roll(120, 40, 0.8)
icons["Launch"] = svg(d, b)

# ---------- Luck: four-leaf clover ----------
d = grad("clov", "#9dff7a", "#1fa83a")
b = f'<path d="M256 300 C 270 370 300 420 350 460" fill="none" stroke="{O}" stroke-width="44" stroke-linecap="round"/>'
b += f'<path d="M256 300 C 270 370 300 420 350 460" fill="none" stroke="#2fbf3a" stroke-width="20" stroke-linecap="round"/>'
heart = "M0 40 C -60 -10 -60 -70 -20 -80 C 0 -84 0 -60 0 -55 C 0 -60 0 -84 20 -80 C 60 -70 60 -10 0 40 Z"
for rot in (0, 90, 180, 270):
    b += f'<g transform="translate(256 250) rotate({rot}) translate(0 -75) scale(1.45)"><path d="{heart}" fill="url(#clov)" stroke="{O}" stroke-width="12" stroke-linejoin="round"/></g>'
b += f'<circle cx="256" cy="250" r="22" fill="#26b03a" stroke="{O}" stroke-width="10"/>'
b += shine(205, 165, 26, 12, -40)
icons["Luck"] = svg(d, b)

# ---------- Sheets: stack of toilet paper sheets (the money) ----------
d = grad("sheet", "#ffffff", "#dfe6f2")
b = ""
for i, (rot, dx, dy) in enumerate([(-14, -30, 20), (-4, 0, 0), (8, 28, -14)]):
    b += f'<g transform="translate({256+dx} {270+dy}) rotate({rot})">'
    b += f'<rect x="-130" y="-160" width="260" height="320" rx="22" {st("url(#sheet)")}/>'
    b += f'<path d="M-110 -55 L110 -55 M-110 55 L110 55" stroke="#b9c3d6" stroke-width="8" stroke-dasharray="6 14" stroke-linecap="round"/>'
    b += '</g>'
b += f'<polygon points="{star_pts(400, 110, 60, 22, 4, -90)}" {st("#ffd23a")} stroke-width="12"/>'
b += shine(220, 150, 60, 14, -10, 0.7)
icons["Sheets"] = svg(d, b)

# ---------- Crown ----------
d = grad("crown", "#fff27a", "#ffae00")
b = f'<path d="M70 380 L50 140 L170 250 L256 90 L342 250 L462 140 L442 380 Z" {st("url(#crown)")}/>'
b += f'<rect x="60" y="370" width="392" height="70" rx="20" {st("url(#crown)")}/>'
for cx, c in [(150, "#ff4f7a"), (256, "#4fb8ff"), (362, "#7ddc5a")]:
    b += f'<circle cx="{cx}" cy="405" r="22" fill="{c}" stroke="{O}" stroke-width="8"/>'
for cx, cy in [(50, 140), (256, 90), (462, 140)]:
    b += f'<circle cx="{cx}" cy="{cy}" r="30" fill="#ff4f7a" stroke="{O}" stroke-width="12"/>'
b += shine(180, 260, 40, 16, -30)
icons["Crown"] = svg(d, b)

for name, data in icons.items():
    with open(os.path.join(OUT, name + ".svg"), "w") as f:
        f.write(data)
print(len(icons), "icons")
