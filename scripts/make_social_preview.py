from PIL import Image, ImageDraw, ImageFont
import os, math

W, H = 1280, 640
img = Image.new("RGB", (W, H), "#080808")
draw = ImageDraw.Draw(img)

# Subtle dot grid
for x in range(0, W + 1, 64):
    for y in range(0, H + 1, 64):
        dist = math.sqrt((x - W / 2) ** 2 + (y - H / 2) ** 2)
        brightness = max(0, int(40 * (1 - dist / 700)))
        draw.ellipse([x - 1, y - 1, x + 1, y + 1], fill=(brightness, brightness, brightness))

# Amber radial glow
for r in range(380, 0, -4):
    t = 1 - r / 380
    a = int(6 * t * t)
    col = (min(255, a * 12), min(255, a * 7), 0)
    draw.ellipse(
        [W // 2 - r, H // 2 - r // 2 - 20, W // 2 + r, H // 2 + r // 2 - 20],
        outline=col,
    )

try:
    font_xl = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 108)
    font_lg = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 34)
    font_sm = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 19)
    font_xs = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 15)
except Exception:
    font_xl = font_lg = font_sm = font_xs = ImageFont.load_default()

# Wordmark
title = "terminal eats"
bb = draw.textbbox((0, 0), title, font=font_xl)
tw = bb[2] - bb[0]
tx = (W - tw) // 2
ty = H // 2 - 115
draw.text((tx, ty), title, font=font_xl, fill="#FFFFFF")

# Amber underline
ul_y = ty + (bb[3] - bb[1]) + 8
draw.rectangle([(W - tw) // 2, ul_y, (W + tw) // 2, ul_y + 3], fill="#FFB432")

# Tagline
sub = "the best places to eat in US domestic airports"
bb2 = draw.textbbox((0, 0), sub, font=font_lg)
sw = bb2[2] - bb2[0]
draw.text(((W - sw) // 2, ul_y + 22), sub, font=font_lg, fill="#888888")

# Airport code pills
airports = ["ATL", "ORD", "DEN", "SEA", "SFO", "JFK", "LAX", "MIA", "BOS", "DFW"]
pill_w, pill_h, pill_gap = 92, 32, 10
total = len(airports) * pill_w + (len(airports) - 1) * pill_gap
px = (W - total) // 2
py = ul_y + 90

for code in airports:
    draw.rounded_rectangle([px, py, px + pill_w, py + pill_h], radius=6, outline="#333333")
    bb3 = draw.textbbox((0, 0), code, font=font_sm)
    cw = bb3[2] - bb3[0]
    draw.text((px + (pill_w - cw) // 2, py + 6), code, font=font_sm, fill="#FFB432")
    px += pill_w + pill_gap

# Repo label
draw.text((44, H - 44), "jeremedotxyz / terminal-eats", font=font_xs, fill="#3A3A3A")

os.makedirs(
    os.path.join(os.path.dirname(__file__), "..", "docs", "assets"), exist_ok=True
)
out = os.path.join(os.path.dirname(__file__), "..", "docs", "assets", "social-preview.png")
img.save(os.path.abspath(out), "PNG")
print("saved:", os.path.abspath(out))
