import math
import os
from PIL import Image, ImageDraw

RESAMPLE = getattr(Image, "Resampling", Image).LANCZOS

def draw_star_poly(cx, cy, radius, angle_deg):
    pts = []
    for i in range(4):
        rad = math.radians(angle_deg + i * 90)
        pts.append((cx + radius * math.cos(rad), cy + radius * math.sin(rad)))
    return pts

def create_background(size=1024):
    img = Image.new("RGBA", (size, size), (9, 66, 54, 255))
    draw = ImageDraw.Draw(img)
    cx, cy = size // 2, size // 2
    max_r = int(size * 0.72)
    for r in range(max_r, 0, -4):
        t = r / max_r
        red = int(17 * (1 - t) + 6 * t)
        green = int(110 * (1 - t) + 42 * t)
        blue = int(89 * (1 - t) + 34 * t)
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(red, green, blue, 255))
    return img

def create_foreground(size=2048):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    cx, cy = size / 2, size / 2

    gold_bright = (244, 212, 124, 255)
    gold_mid = (205, 155, 58, 255)
    emerald_dark = (8, 56, 45, 255)
    emerald_mid = (12, 78, 63, 255)
    ivory = (255, 249, 232, 255)
    ivory_shade = (238, 224, 188, 255)

    # Outer 8-pointed Islamic Star (safe inside adaptive icon zone)
    r_outer = size * 0.275
    for ang in (0, 45):
        draw.polygon(draw_star_poly(cx, cy, r_outer, ang), fill=gold_bright)
    for ang in (0, 45):
        draw.polygon(draw_star_poly(cx, cy, r_outer * 0.94, ang), fill=emerald_dark)
    for ang in (0, 45):
        draw.polygon(draw_star_poly(cx, cy, r_outer * 0.87, ang), fill=gold_mid)
    for ang in (0, 45):
        draw.polygon(draw_star_poly(cx, cy, r_outer * 0.84, ang), fill=emerald_mid)

    # Subtle golden corner dots on star tips
    dot_r = size * 0.011
    for i in range(8):
        rad = math.radians(i * 45)
        dx = cx + (r_outer * 0.97) * math.cos(rad)
        dy = cy + (r_outer * 0.97) * math.sin(rad)
        draw.ellipse((dx - dot_r, dy - dot_r, dx + dot_r, dy + dot_r), fill=gold_bright)

    # Crescent moon above Mushaf
    crescent = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    c_draw = ImageDraw.Draw(crescent)
    m_y = cy - size * 0.115
    m_r = size * 0.044
    c_draw.ellipse((cx - m_r, m_y - m_r, cx + m_r, m_y + m_r), fill=gold_bright)
    c_draw.ellipse(
        (cx - m_r * 0.55, m_y - m_r * 1.15, cx + m_r * 1.25, m_y + m_r * 0.65),
        fill=(0, 0, 0, 0),
    )
    img = Image.alpha_composite(img, crescent)
    draw = ImageDraw.Draw(img)

    # Illuminated Open Mushaf Book
    by = cy + size * 0.045
    bw = size * 0.155
    bh_top = size * 0.072
    bh_bot = size * 0.085

    # Gold outer cover
    cover_pts = [
        (cx - bw - size * 0.016, by - bh_top + size * 0.015),
        (cx, by - bh_top * 0.55 + size * 0.025),
        (cx + bw + size * 0.016, by - bh_top + size * 0.015),
        (cx + bw + size * 0.020, by + bh_bot + size * 0.018),
        (cx, by + bh_bot * 1.18 + size * 0.018),
        (cx - bw - size * 0.020, by + bh_bot + size * 0.018),
    ]
    draw.polygon(cover_pts, fill=gold_mid)

    # Left Ivory Page
    left_page = [
        (cx - 4, by - bh_top * 0.65),
        (cx - bw * 0.52, by - bh_top * 1.05),
        (cx - bw, by - bh_top * 0.85),
        (cx - bw * 1.04, by + bh_bot * 0.90),
        (cx - bw * 0.52, by + bh_bot * 0.72),
        (cx - 4, by + bh_bot * 1.02),
    ]
    draw.polygon(left_page, fill=ivory)

    # Right Ivory Page
    right_page = [
        (cx + 4, by - bh_top * 0.65),
        (cx + bw * 0.52, by - bh_top * 1.05),
        (cx + bw, by - bh_top * 0.85),
        (cx + bw * 1.04, by + bh_bot * 0.90),
        (cx + bw * 0.52, by + bh_bot * 0.72),
        (cx + 4, by + bh_bot * 1.02),
    ]
    draw.polygon(right_page, fill=ivory_shade)

    # Center Spine & Script Lines
    draw.line([(cx, by - bh_top * 0.65), (cx, by + bh_bot * 1.02)], fill=gold_mid, width=int(size * 0.005))
    for i in range(4):
        ly = by - bh_top * 0.28 + i * (size * 0.026)
        draw.line([(cx - bw * 0.78, ly), (cx - bw * 0.16, ly + 4)], fill=gold_mid, width=int(size * 0.004))
        draw.line([(cx + bw * 0.16, ly + 4), (cx + bw * 0.78, ly)], fill=gold_mid, width=int(size * 0.004))

    # Golden Bookmark Ribbon
    draw.polygon([
        (cx + bw * 0.25, by + bh_bot * 0.80),
        (cx + bw * 0.37, by + bh_bot * 0.80),
        (cx + bw * 0.37, by + bh_bot * 1.42),
        (cx + bw * 0.31, by + bh_bot * 1.25),
        (cx + bw * 0.25, by + bh_bot * 1.42),
    ], fill=gold_bright)

    return img

bg = create_background(1024)
fg = create_foreground(2048)

# Composite legacy icon (scaled nicely so emblem fills icon beautifully)
fg_legacy = fg.resize((1320, 1320), RESAMPLE)
legacy = bg.copy()
offset = (1024 - 1320) // 2
legacy.paste(fg_legacy, (offset, offset), fg_legacy)

res_dir = "android/app/src/main/res"
legacy_sizes = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
fg_sizes = {
    "mipmap-mdpi": 108,
    "mipmap-hdpi": 162,
    "mipmap-xhdpi": 216,
    "mipmap-xxhdpi": 324,
    "mipmap-xxxhdpi": 432,
}

for folder, px in legacy_sizes.items():
    out = os.path.join(res_dir, folder)
    os.makedirs(out, exist_ok=True)
    legacy.resize((px, px), RESAMPLE).save(os.path.join(out, "ic_launcher.png"))

for folder, px in fg_sizes.items():
    out = os.path.join(res_dir, folder)
    os.makedirs(out, exist_ok=True)
    fg.resize((px, px), RESAMPLE).save(os.path.join(out, "ic_launcher_foreground.png"))

anydpi = os.path.join(res_dir, "mipmap-anydpi-v26")
os.makedirs(anydpi, exist_ok=True)
with open(os.path.join(anydpi, "ic_launcher.xml"), "w", encoding="utf-8") as f:
    f.write("""<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
""")

values_dir = os.path.join(res_dir, "values")
os.makedirs(values_dir, exist_ok=True)
with open(os.path.join(values_dir, "colors.xml"), "w", encoding="utf-8") as f:
    f.write("""<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#094236</color>
</resources>
""")

print("App icon generated for all Android densities successfully!")
