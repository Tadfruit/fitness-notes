#!/usr/bin/env python3
"""
Generate App Store screenshots with feature callouts.
Creates 6 screenshots: 3 for 6.9" (2868x1320) + 3 for 6.7" (2796x1290)
"""
from PIL import Image, ImageDraw, ImageFont
import os, textwrap

OUT_DIR = "/Users/trison/fitness-tracker/screenshots"
ORANGE = (255, 149, 0)
DARK = (28, 28, 30)
WHITE = (255, 255, 255)
GRAY = (142, 142, 147)
LIGHT_BG = (242, 242, 247)

# Screenshot specs
SPECS = [
    ("6.9", 2868, 1320),
    ("6.7", 2796, 1290),
]

# Feature pages to showcase
PAGES = [
    {
        "title": "记录每一次训练",
        "subtitle": "轻点记组，自动计时，专注训练不中断",
        "features": [
            "力量训练 · 记重量 × 次数 × 组数",
            "有氧运动 · 记时长 × 距离",
            "自重/器械 · 全部训练类型",
        ],
        "icon": "🏋️",
    },
    {
        "title": "数据可视化",
        "subtitle": "力量增长一目了然，训练量趋势清晰",
        "features": [
            "训练频率热力图",
            "1RM 力量趋势折线图",
            "每周训练量柱状图",
        ],
        "icon": "📊",
    },
    {
        "title": "科学训练工具",
        "subtitle": "内置 1RM 估算器和热身组计算器",
        "features": [
            "Epley / Brzycki / Lombardi 公式",
            "自动生成热身组方案",
            "杠铃片配置辅助",
        ],
        "icon": "🔬",
    },
]

def create_screenshot(width, height, page_data, output_path):
    img = Image.new("RGB", (width, height), DARK)
    draw = ImageDraw.Draw(img)

    # Use larger fonts since we can't rely on system fonts
    try:
        title_font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 80)
        subtitle_font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 40)
        feature_font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 36)
        small_font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 28)
    except Exception:
        title_font = ImageFont.load_default()
        subtitle_font = title_font
        feature_font = title_font
        small_font = title_font

    # --- Left panel: feature text ---
    left_w = width * 3 // 5
    pad = 120
    y = 200

    # Icon
    draw.text((pad, y), page_data["icon"], fill=WHITE, font=title_font)
    y += 140

    # Title
    draw.text((pad, y), page_data["title"], fill=WHITE, font=title_font)
    y += 110

    # Subtitle
    draw.text((pad, y), page_data["subtitle"], fill=GRAY, font=subtitle_font)
    y += 90

    # Divider
    draw.rectangle([pad, y, pad + 80, y + 4], fill=ORANGE)
    y += 50

    # Features
    for feat in page_data["features"]:
        draw.text((pad, y), "•  " + feat, fill=WHITE, font=feature_font)
        y += 60

    # --- Right panel: phone mockup ---
    phone_w = 300
    phone_h = 580
    phone_x = left_w + (width - left_w - phone_w) // 2
    phone_y = (height - phone_h) // 2

    # Phone frame
    draw.rounded_rectangle(
        [phone_x - 12, phone_y - 12, phone_x + phone_w + 12, phone_y + phone_h + 12],
        radius=36, outline=(255,255,255,60), width=4
    )
    # Phone screen
    draw.rounded_rectangle(
        [phone_x, phone_y, phone_x + phone_w, phone_y + phone_h],
        radius=24, fill=LIGHT_BG
    )

    # Simulate app content inside phone
    # Status bar
    draw.rectangle([phone_x, phone_y, phone_x + phone_w, phone_y + 44], fill=(242, 242, 247))
    # Nav bar
    draw.rectangle([phone_x, phone_y + 44, phone_x + phone_w, phone_y + 88], fill=WHITE)
    draw.text((phone_x + 20, phone_y + 60), page_data["title"][:6], fill=DARK, font=small_font)

    # Content area
    content_y = phone_y + 100
    draw.rectangle(
        [phone_x + 16, content_y, phone_x + phone_w - 16, content_y + 52],
        fill=ORANGE, outline=None
    )
    draw.rounded_rectangle(
        [phone_x + 16, content_y, phone_x + phone_w - 16, content_y + 52],
        radius=12, fill=ORANGE
    )
    draw.text((phone_x + 36, content_y + 14), "开始训练", fill=WHITE, font=feature_font)

    # Some list items
    for i in range(4):
        iy = content_y + 70 + i * 80
        draw.rounded_rectangle(
            [phone_x + 16, iy, phone_x + phone_w - 16, iy + 58],
            radius=10, fill=WHITE
        )
        draw.rectangle([phone_x + 30, iy + 18, phone_x + phone_w - 30, iy + 22], fill=(229, 229, 234))
        draw.rectangle([phone_x + 30, iy + 34, phone_x + phone_w - 130, iy + 38], fill=(229, 229, 234))

    # Bottom tab bar
    tab_y = phone_y + phone_h - 50
    draw.rectangle([phone_x, tab_y, phone_x + phone_w, phone_y + phone_h], fill=(249, 249, 249))
    draw.text((phone_x + 50, tab_y + 15), "训练", fill=ORANGE, font=small_font)
    draw.text((phone_x + 130, tab_y + 15), "动作库", fill=GRAY, font=small_font)
    draw.text((phone_x + 210, tab_y + 15), "统计", fill=GRAY, font=small_font)

    # App name at bottom
    draw.text((pad, height - 100), "健身笔记 · 一次购买，终身使用", fill=GRAY, font=small_font)
    draw.text((pad, height - 60), "¥38 终身买断", fill=ORANGE, font=feature_font)

    img.save(output_path, "PNG", quality=95)
    print(f"  Created: {output_path} ({width}x{height})")

# Generate all screenshots
os.makedirs(OUT_DIR, exist_ok=True)

for size_name, w, h in SPECS:
    print(f"Generating {size_name}\" screenshots ({w}x{h})...")
    for i, page in enumerate(PAGES):
        filename = f"appstore_{size_name}_{i+1}.png"
        filepath = os.path.join(OUT_DIR, filename)
        create_screenshot(w, h, page, filepath)

print(f"\nDone! {len(SPECS) * len(PAGES)} screenshots generated.")
