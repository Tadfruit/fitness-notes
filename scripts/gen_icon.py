#!/usr/bin/env python3
"""Generate a 1024x1024 app icon using Pillow."""
from PIL import Image, ImageDraw, ImageFilter
import os

SIZE = 1024
OUT = "/Users/trison/fitness-tracker/AppIcon.png"

def rounded_rect_mask(size, radius):
    """Create a rounded rectangle mask."""
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle([(0, 0), (size-1, size-1)], radius=radius, fill=255)
    return mask

# Create base with rounded corners
bg = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
mask = rounded_rect_mask(SIZE, SIZE // 5)

dark = Image.new("RGBA", (SIZE, SIZE), (28, 28, 30, 255))
bg.paste(dark, mask=mask)
draw = ImageDraw.Draw(bg)

cx, cy = SIZE // 2, SIZE // 2
ORANGE = (255, 149, 0, 255)
ORANGE_LIGHT = (255, 179, 64, 200)
DARK_GRAY = (60, 60, 67, 255)
BAR_GRAY = (100, 100, 110, 255)

# === Dumbbell ===
bar_len = 440
bar_h = 28
plate_radius = 120
plate_width = 65

# Bar
draw.rounded_rectangle(
    [cx - bar_len//2, cy - bar_h//2, cx + bar_len//2, cy + bar_h//2],
    radius=14, fill=BAR_GRAY
)

# Left plate
draw.rounded_rectangle(
    [cx - bar_len//2 - plate_width, cy - plate_radius,
     cx - bar_len//2 + 4, cy + plate_radius],
    radius=22, fill=ORANGE
)
draw.rounded_rectangle(
    [cx - bar_len//2 - plate_width + 12, cy - plate_radius + 12,
     cx - bar_len//2 - 12, cy + plate_radius - 12],
    radius=16, fill=ORANGE_LIGHT
)

# Right plate
draw.rounded_rectangle(
    [cx + bar_len//2 - 4, cy - plate_radius,
     cx + bar_len//2 + plate_width, cy + plate_radius],
    radius=22, fill=ORANGE
)
draw.rounded_rectangle(
    [cx + bar_len//2 + 12, cy - plate_radius + 12,
     cx + bar_len//2 + plate_width - 12, cy + plate_radius - 12],
    radius=16, fill=ORANGE_LIGHT
)

# === Abstract fitness rings (like Apple Fitness rings) ===
ring_center = (cx, cy - 180)
ring_radii = [70, 85, 100]
ring_colors = [
    (255, 69, 58, 180),   # Red
    (50, 215, 75, 180),   # Green
    (0, 122, 255, 180),   # Blue
]
ring_angles = [270, 200, 160]  # degrees arc

for radius, color, angle in zip(ring_radii, ring_colors, ring_angles):
    rcx, rcy = ring_center
    bbox = [rcx - radius, rcy - radius, rcx + radius, rcy + radius]
    draw.arc(bbox, start=-90, end=-90 + angle, fill=color, width=8)

# === Progress bars (bottom right) ===
bx, by = SIZE - 260, SIZE - 260
bar_w, bar_h = 160, 10
gap = 20
bars = [(0.75, ORANGE), (0.55, (120, 120, 128, 200)), (0.9, (255, 255, 255, 150))]
for i, (ratio, clr) in enumerate(bars):
    y = by + i * gap
    # Track
    draw.rounded_rectangle([bx, y, bx + bar_w, y + bar_h], radius=5,
                           fill=(255,255,255,40))
    # Fill
    draw.rounded_rectangle([bx, y, bx + int(bar_w * ratio), y + bar_h], radius=5,
                           fill=clr)

# Apply slight blur for polish
bg = bg.filter(ImageFilter.GaussianBlur(radius=0.5))

bg.save(OUT, "PNG")
print(f"Icon saved: {OUT}")
print(f"Size: {os.path.getsize(OUT)} bytes")
