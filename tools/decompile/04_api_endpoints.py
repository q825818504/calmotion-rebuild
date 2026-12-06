# -*- coding: utf-8 -*-
import re, sys
sys.stdout.reconfigure(encoding='utf-8')
d = open(r'D:\AI开发\食卡卡\01-extract\apk\lib\arm64-v8a\libapp.so','rb').read()
lines = [m.group().decode('ascii') for m in re.finditer(rb'[\x20-\x7e]{4,}', d)]
apis = sorted({s for s in lines if re.fullmatch(r'fitnessApi/[A-Za-z0-9_]+', s)})
print('fitnessApi endpoints:', len(apis))
for s in apis: print('   ', s)
open(r'D:\AI开发\食卡卡\03-analysis\api_endpoints.txt','w',encoding='utf-8').write('\n'.join(apis))
others = sorted({s for s in lines if re.fullmatch(r'[a-zA-Z][A-Za-z0-9]{3,40}', s) and s.endswith('Api')})
print()
print('Api classes:', len(others))
for s in others: print('   ', s)
