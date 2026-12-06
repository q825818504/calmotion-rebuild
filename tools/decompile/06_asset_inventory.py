# -*- coding: utf-8 -*-
import os, sys, json, collections
sys.stdout.reconfigure(encoding='utf-8')
root = r'D:\AI开发\食卡卡\01-extract\apk\assets\flutter_assets'
files = []
for dp, dn, fn in os.walk(root):
    for f in fn:
        p = os.path.join(dp,f)
        files.append((os.path.relpath(p, root).replace('\\','/'), os.path.getsize(p)))
files.sort()
print('total assets:', len(files), 'bytes:', sum(s for _,s in files))
ext = collections.Counter(os.path.splitext(f)[1].lower() for f,_ in files)
print('by ext:', dict(ext))
print()
print('--- ALL ASSETS ---')
for f,s in files:
    print(f'{s:>10}  {f}')
json.dump(files, open(r'D:\AI开发\食卡卡\03-analysis\flutter_assets_list.json','w',encoding='utf-8'), ensure_ascii=False, indent=1)
