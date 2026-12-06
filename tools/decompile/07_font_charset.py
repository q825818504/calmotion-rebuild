# -*- coding: utf-8 -*-
import sys, json
sys.stdout.reconfigure(encoding='utf-8')
from fontTools.ttLib import TTFont
paths = {
 'AlibabaHealth45R': r'D:\AI开发\食卡卡\01-extract\apk\assets\flutter_assets\assets\fonts\AlibabaHealthFont2.0CN-45R.ttf',
 'LXGW400': r'D:\AI开发\食卡卡\01-extract\apk\assets\flutter_assets\assets\fonts\LXGW975YuanSC-400W.ttf',
}
chars = set()
for k,p in paths.items():
    f = TTFont(p, fontNumber=0, lazy=True)
    cmap = f.getBestCmap()
    s = set(cmap.keys())
    print(k, 'glyphs in cmap:', len(s))
    chars |= s
    f.close()
cjk = sorted(c for c in chars if 0x4E00 <= c <= 0x9FFF)
print('union cjk chars:', len(cjk))
json.dump({'all': sorted(chars), 'cjk': cjk}, open(r'D:\AI开发\食卡卡\03-analysis\font_charset.json','w',encoding='utf-8'))
print('sample:', ''.join(chr(c) for c in cjk[:80]))
