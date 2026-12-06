# -*- coding: utf-8 -*-
import re, sys, collections, json
sys.stdout.reconfigure(encoding='utf-8')
d = open(r'D:\AI开发\食卡卡\01-extract\apk\lib\arm64-v8a\libapp.so','rb').read()
lines = [m.group().decode('ascii') for m in re.finditer(rb'[\x20-\x7e]{4,}', d)]
pkgs = set()
for s in lines:
    m = re.fullmatch(r'package:([a-z0-9_]+)/(.+)\.dart', s)
    if m: pkgs.add(m.group(1))
dartcore = {'sky_engine'}
third = sorted(p for p in pkgs if p not in dartcore and p != 'fitness')
print('dart packages referenced:', len(third))
for p in third: print('  ', p)
json.dump(third, open(r'D:\AI开发\食卡卡\03-analysis\dart_packages.json','w'), indent=1)
