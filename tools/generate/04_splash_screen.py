# -*- coding: utf-8 -*-
"""原生启动屏：白底 + 居中品牌 logo，与 Flutter 的 SplashPage 视觉连续。"""
import io
import os
import sys

sys.stdout.reconfigure(encoding='utf-8')
from PIL import Image

ROOT = r'D:\AI开发\食卡卡\04-replica\calmotion\android\app\src\main\res'
SRC = r'D:\AI开发\食卡卡\04-replica\calmotion\assets\images\3.0x\fitness_logo_round.png'

# ── 1) 生成启动图（nodpi，按 dp 展示）──
os.makedirs(os.path.join(ROOT, 'drawable-nodpi'), exist_ok=True)
logo = Image.open(SRC).convert('RGBA')
# Flutter 启动页 logo 是 96×96 dp，这里按密度无关的位图给 2x 分辨率
logo.resize((192, 192), Image.LANCZOS).save(
    os.path.join(ROOT, 'drawable-nodpi', 'launch_logo.png'),
    'PNG', optimize=True)
print('ok drawable-nodpi/launch_logo.png')

# ── 2) 重写 launch_background（含 v21）──
xml = '''<?xml version="1.0" encoding="utf-8"?>
<!--
  原生启动屏：纯白背景 + 居中品牌 logo。
  与 Flutter 层 `lib/pages/page_splash.dart` 的视觉保持连续
  （同样是白底 + 96dp logo + 品牌文字），避免首帧闪烁。
-->
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/splash_background" />
    <item>
        <bitmap
            android:gravity="center"
            android:src="@drawable/launch_logo" />
    </item>
</layer-list>
'''
for rel in ('drawable/launch_background.xml', 'drawable-v21/launch_background.xml'):
    p = os.path.join(ROOT, rel.replace('/', os.sep))
    io.open(p, 'w', encoding='utf-8').write(xml)
    print('ok', rel)

# ── 3) 启动背景色 ──
colors = os.path.join(ROOT, 'values', 'colors.xml')
s = io.open(colors, encoding='utf-8').read()
if 'splash_background' not in s:
    s = s.replace('</resources>',
                  '\n    <!-- 原生启动屏背景（与 Flutter SplashPage 一致） -->\n'
                  '    <color name="splash_background">#FFFFFF</color>\n'
                  '</resources>')
    io.open(colors, 'w', encoding='utf-8').write(s)
    print('ok values/colors.xml +splash_background')

# ── 4) 深色模式下的启动屏 ──
night_dir = os.path.join(ROOT, 'values-night')
os.makedirs(night_dir, exist_ok=True)
night_colors = os.path.join(night_dir, 'colors.xml')
s = io.open(night_colors, encoding='utf-8').read()
if 'splash_background' not in s:
    s = s.replace('</resources>',
                  '\n    <!-- 深色模式下启动屏仍用品牌白底，避免白闪到黑闪 -->\n'
                  '    <color name="splash_background">#FFFFFF</color>\n'
                  '</resources>')
    io.open(night_colors, 'w', encoding='utf-8').write(s)
    print('ok values-night/colors.xml +splash_background')
