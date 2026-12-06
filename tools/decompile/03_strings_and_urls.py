# -*- coding: utf-8 -*-
import re, sys, json, collections
sys.stdout.reconfigure(encoding='utf-8')
p = r'D:\AI开发\食卡卡\01-extract\apk\lib\arm64-v8a\libapp.so'
data = open(p,'rb').read()

# ASCII strings (len>=4)
pat = re.compile(rb'[\x20-\x7e]{4,}')
out = []
for m in pat.finditer(data):
    s = m.group().decode('ascii')
    out.append((m.start(), s))
print('ascii strings:', len(out))

# UTF-8 CJK strings
pat2 = re.compile(rb'(?:[\xe4-\xe9][\x80-\xbf]{2}){2,}')
cjk = [(m.start(), m.group().decode('utf-8','replace')) for m in pat2.finditer(data)]
print('cjk runs:', len(cjk))

with open(r'D:\AI开发\食卡卡\03-analysis\libapp_strings_ascii.txt','w',encoding='utf-8') as f:
    for off,s in out: f.write(f'{off:08x}\t{s}\n')
with open(r'D:\AI开发\食卡卡\03-analysis\libapp_strings_cjk.txt','w',encoding='utf-8') as f:
    for off,s in cjk: f.write(f'{off:08x}\t{s}\n')

# URLs / hosts / api
urlpat = re.compile(r'(?:https?://[\w\.\-/:@#\?=&%~\+]+|(?:[a-z0-9\-]+\.)+(?:com|cn|net|io|org|cc|top|xyz|app|vip)(?::\d+)?(?:/[\w\.\-/]*)?)')
urls = collections.Counter()
for off,s in out:
    for u in urlpat.findall(s):
        if len(u) > 6: urls[u]+=1
print('unique url-like:', len(urls))
for u,c in urls.most_common(80): print(f'  {c:>3} {u}')
print('--- sample ascii (first 60) ---')
for off,s in out[:60]: print(f'  {s[:120]}')
