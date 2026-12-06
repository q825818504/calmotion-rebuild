# -*- coding: utf-8 -*-
import sys, re, json, collections
sys.stdout.reconfigure(encoding='utf-8')
charset = set(json.load(open(r'D:\AI开发\食卡卡\03-analysis\font_charset.json', encoding='utf-8'))['cjk'])
ali = None
from fontTools.ttLib import TTFont
f = TTFont(r'D:\AI开发\食卡卡\01-extract\apk\assets\flutter_assets\assets\fonts\AlibabaHealthFont2.0CN-45R.ttf', lazy=True)
ali = set(f.getBestCmap().keys())
f.close()
allow = set(ali) | {0x3000,0x3001,0x3002,0xFF0C,0xFF1A,0xFF1B,0xFF1F,0xFF01,0xFF08,0xFF09,0x201C,0x201D,0x2018,0x2019,0x2026,0x2014,0x00B7,0x2103,0x00B0,0xFF05,0x00D7,0x2192,0x2605,0xFF61,0x300A,0x300B,0xFF5E,0x3010,0x3011,0x2018}

d = open(r'D:\AI开发\食卡卡\01-extract\apk\lib\arm64-v8a\libapp.so','rb').read()

def ok(cp):
    if cp in allow: return True
    if 0x20 <= cp <= 0x7E: return True
    return False

res = []
for phase in (0,1):
    i = phase; n = len(d)-1; cur = []; st = i
    while i < n:
        cp = d[i] | (d[i+1] << 8)
        if ok(cp):
            if not cur: st = i
            cur.append(cp)
        else:
            if len(cur) >= 5:
                # reject runs with a single char repeated > 2 times
                cnt = collections.Counter(cur)
                if cnt.most_common(1)[0][1] <= max(2, len(cur)//4):
                    s = ''.join(chr(c) for c in cur)
                    if sum(1 for c in cur if 0x4E00 <= c <= 0x9FFF) >= 2:
                        res.append((st, s))
            cur = []
        i += 2
print('runs:', len(res))
uniq = {}
for off, s in res:
    uniq.setdefault(s, []).append(off)
print('unique:', len(uniq))
with open(r'D:\AI开发\食卡卡\03-analysis\cjk_clean.txt','w',encoding='utf-8') as fp:
    for s in sorted(uniq, key=lambda x: (-len(x), x)):
        fp.write(s + '\n')
print('--- 80 longest ---')
for s in sorted(uniq, key=lambda x: -len(x))[:80]:
    print(f'{len(s):>4} | {s[:130]}')
