#!/usr/bin/env python3
"""Generate monochrome wallpapers sized per monitor. SVG -> rsvg-convert -> PNG."""
import subprocess, sys, os

OUT = os.path.expanduser("~/Pictures/Wallpapers")
os.makedirs(OUT, exist_ok=True)

BG      = "#0a0a0a"
GRID    = "#151515"
MARK    = "#1c1c1c"
GLOW    = "#181818"
CELL    = 64


def svg(w, h):
    # mark sits off-center on the rule-of-thirds intersection
    cx, cy = w * 0.68, h * 0.42
    r = min(w, h) * 0.30
    # No gradients anywhere. Between #0a0a0a and #1a1a1a there are too few 8-bit
    # steps for a smooth ramp, so any large soft gradient posterizes into visible
    # concentric bands. Flat fills and hairlines only.
    major = CELL * 8
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">
  <defs>
    <pattern id="grid" width="{CELL}" height="{CELL}" patternUnits="userSpaceOnUse">
      <path d="M {CELL} 0 L 0 0 0 {CELL}" fill="none" stroke="{GRID}" stroke-width="1"/>
    </pattern>
    <pattern id="major" width="{major}" height="{major}" patternUnits="userSpaceOnUse">
      <path d="M {major} 0 L 0 0 0 {major}" fill="none" stroke="{MARK}" stroke-width="1"/>
    </pattern>
  </defs>

  <rect width="{w}" height="{h}" fill="{BG}"/>
  <rect width="{w}" height="{h}" fill="url(#grid)"/>
  <rect width="{w}" height="{h}" fill="url(#major)"/>

  <circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}"       fill="none" stroke="{MARK}" stroke-width="1.5"/>
  <circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r*0.62:.1f}"  fill="none" stroke="{MARK}" stroke-width="1"/>
  <circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r*1.34:.1f}"  fill="none" stroke="{GRID}" stroke-width="1"/>
</svg>'''


def build(name, w, h):
    s = os.path.join(OUT, name + ".svg")
    p = os.path.join(OUT, name + ".png")
    with open(s, "w") as f:
        f.write(svg(w, h))
    subprocess.run(["rsvg-convert", "-w", str(w), "-h", str(h), "-o", p, s], check=True)
    os.remove(s)
    print(f"  {p}  {w}x{h}  {os.path.getsize(p)//1024}KB")


print("generated:")
build("wall-ultrawide", 3440, 1440)
build("wall-portrait", 1440, 2560)
