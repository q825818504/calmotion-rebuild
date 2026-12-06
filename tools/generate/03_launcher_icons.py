# -*- coding: utf-8 -*-
"""用品牌 logo 生成 Android 启动图标（含 Android 8+ 自适应图标）。

原应用的图标就是 `images/3.0x/fitness_logo_round.png`（绿色叉子 + 叶片，白底圆角），
这里直接用它生成各密度 mipmap，替换 Flutter 模板留下的默认蓝色图标。
"""
import io
import os
import sys

sys.stdout.reconfigure(encoding='utf-8')

from PIL import Image

ROOT = r'D:\AI开发\食卡卡\04-replica\calmotion\android\app\src\main\res'
SRC = r'D:\AI开发\食卡卡\04-replica\calmotion\assets\images\3.0x\fitness_logo_round.png'

# 各密度：legacy 图标边长 / 自适应前景边长（108dp）
DENSITIES = {
    'mdpi': (48, 108),
    'hdpi': (72, 162),
    'xhdpi': (96, 216),
    'xxhdpi': (144, 324),
    'xxxhdpi': (192, 432),
}

logo = Image.open(SRC).convert('RGBA')
w, h = logo.size
print('源 logo:', logo.size)


def remove_white_bg(img: Image.Image, threshold: int = 244) -> Image.Image:
    """把接近白色的像素变透明，得到只有图形的前景。"""
    out = img.copy()
    px = out.load()
    for y in range(out.size[1]):
        for x in range(out.size[0]):
            r, g, b, a = px[x, y]
            if a > 0 and r >= threshold and g >= threshold and b >= threshold:
                px[x, y] = (255, 255, 255, 0)
    return out


def fit_center(img: Image.Image, canvas: int, content_ratio: float) -> Image.Image:
    """把 img 按比例缩放后居中放到透明画布上。"""
    target = int(canvas * content_ratio)
    scaled = img.resize((target, target), Image.LANCZOS)
    layer = Image.new('RGBA', (canvas, canvas), (0, 0, 0, 0))
    off = (canvas - target) // 2
    layer.paste(scaled, (off, off), scaled)
    return layer


foreground_src = remove_white_bg(logo)

created = []

# ── legacy 图标（带白底圆角，即原 logo 原样缩放）──
for dens, (legacy, _) in DENSITIES.items():
    d = os.path.join(ROOT, f'mipmap-{dens}')
    os.makedirs(d, exist_ok=True)
    p = os.path.join(d, 'ic_launcher.png')
    logo.resize((legacy, legacy), Image.LANCZOS).save(p, 'PNG', optimize=True)
    created.append(p)

# ── 自适应图标前景（图形占 66%，符合 Android 安全区）──
for dens, (_, adaptive) in DENSITIES.items():
    d = os.path.join(ROOT, f'mipmap-{dens}')
    os.makedirs(d, exist_ok=True)
    p = os.path.join(d, 'ic_launcher_foreground.png')
    fit_center(foreground_src, adaptive, 0.66).save(p, 'PNG', optimize=True)
    created.append(p)

# ── anydpi-v26 描述文件 ──
anydpi = os.path.join(ROOT, 'mipmap-anydpi-v26')
os.makedirs(anydpi, exist_ok=True)
xml = """<?xml version="1.0" encoding="utf-8"?>
<!-- Android 8+ 自适应图标：白色背景 + 品牌 logo 前景 -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
"""
for name in ('ic_launcher.xml', 'ic_launcher_round.xml'):
    p = os.path.join(anydpi, name)
    io.open(p, 'w', encoding='utf-8').write(xml)
    created.append(p)

# ── 背景色 ──
colors = os.path.join(ROOT, 'values', 'colors.xml')
s = io.open(colors, encoding='utf-8').read()
if 'ic_launcher_background' not in s:
    s = s.replace('</resources>',
                  '\n    <!-- 自适应图标背景（品牌白底） -->\n'
                  '    <color name="ic_launcher_background">#FFFFFF</color>\n'
                  '</resources>')
    io.open(colors, 'w', encoding='utf-8').write(s)
    created.append(colors + ' (updated)')

print('生成/更新:', len(created), '个文件')
for p in created:
    print('  ', os.path.relpath(p, ROOT))
