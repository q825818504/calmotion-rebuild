# -*- coding: utf-8 -*-
import sys
from PIL import Image
from collections import Counter
sys.stdout.reconfigure(encoding='utf-8')
base = r'D:\AI开发\食卡卡\01-extract\apk\assets\flutter_assets\images\3.0x\\'
def top(p, n=8):
    im = Image.open(base+p).convert('RGBA')
    im.thumbnail((256,256))
    c = Counter()
    for px in im.getdata():
        if px[3] < 40: continue
        c[px[:3]] += 1
    return p, im.size, [(f'#{r:02X}{g:02X}{b:02X}', cnt) for (r,g,b),cnt in c.most_common(n)]
for f in ['fitness_logo_round.png','login_logo@3x.png','vip_bg.png','jk_login_bg.png','sign_btn.png','green_circle_add.png']:
    try:
        p, sz, tops = top(f)
        print(f'{p} {sz}')
        for h,c in tops: print('    ', h, c)
    except Exception as e:
        print(f, 'ERR', e)
