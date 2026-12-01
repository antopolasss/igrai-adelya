from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math

OUT = Path("public/images/levels/level1")
OUT.mkdir(parents=True, exist_ok=True)
W, H = 720, 880
STATES = [
    ("state_0_start.jpg", "РАЗБИТОЕ ОКНО", (15, 34, 54), (83, 119, 142), "СНЕЖНАЯ НОЧЬ"),
    ("state_1_window_fixed.jpg", "ОКНО ЗАКРЫТО", (20, 43, 58), (119, 91, 65), "СКВОЗНЯК ОСТАНОВЛЕН"),
    ("state_2_stove_lit.jpg", "ПЕЧЬ ГОРИТ", (36, 39, 47), (194, 105, 48), "В ДОМ ВОЗВРАЩАЕТСЯ ТЕПЛО"),
    ("state_3_tea_ready.jpg", "ЧАЙ ГОТОВ", (65, 45, 38), (221, 155, 81), "СЕМЬЯ СОГРЕЛАСЬ"),
    ("state_win.jpg", "НОЧЬ СПАСЕНА", (74, 48, 34), (236, 174, 91), "ТЁПЛЫЙ ДОМ"),
    ("state_fail.jpg", "ТЕПЛО УХОДИТ", (12, 25, 42), (70, 88, 111), "ПОПРОБУЙ ЕЩЁ РАЗ"),
]
try:
    font_big = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 46)
    font_small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 22)
except OSError:
    font_big = ImageFont.load_default()
    font_small = ImageFont.load_default()

for filename, title, top, bottom, subtitle in STATES:
    image = Image.new("RGB", (W, H))
    pixels = image.load()
    for y in range(H):
        t = y / (H - 1)
        shade = 0.5 + 0.5 * math.sin(t * math.pi)
        for x in range(W):
            glow = max(0.0, 1.0 - math.sqrt(((x - W * .76) / (W * .9)) ** 2 + ((y - H * .64) / (H * .8)) ** 2))
            pixels[x, y] = tuple(int(max(0, min(255, top[i] * (1-t) + bottom[i] * t + glow * (18 if i == 0 else 10)))) for i in range(3))
    draw = ImageDraw.Draw(image, "RGBA")
    # Frosted glass panels and subtle snow-like flecks are baked into the placeholder image.
    draw.rounded_rectangle((42, 54, W-42, H-54), radius=34, outline=(255, 238, 210, 90), width=3, fill=(8, 16, 25, 35))
    for i in range(95):
        x = (i * 97 + 31) % W
        y = (i * 173 + 47) % H
        r = 1 + (i % 3)
        draw.ellipse((x-r, y-r, x+r, y+r), fill=(235, 245, 255, 100))
    box = draw.textbbox((0, 0), title, font=font_big)
    draw.text(((W-(box[2]-box[0]))/2, H*.42), title, font=font_big, fill=(255, 244, 224, 255), stroke_width=2, stroke_fill=(20, 25, 32, 180))
    box = draw.textbbox((0, 0), subtitle, font=font_small)
    draw.text(((W-(box[2]-box[0]))/2, H*.51), subtitle, font=font_small, fill=(255, 218, 164, 255))
    image = image.filter(ImageFilter.GaussianBlur(0.25))
    image.save(OUT / filename, "JPEG", quality=88, optimize=True)
print(f"Generated {len(STATES)} raster placeholder states in {OUT}")
