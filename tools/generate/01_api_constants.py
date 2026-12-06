# -*- coding: utf-8 -*-
import sys, collections
sys.stdout.reconfigure(encoding='utf-8')
apis = [l.strip() for l in open(r'D:\AI开发\食卡卡\03-analysis\api_endpoints.txt', encoding='utf-8') if l.strip()]
names = [a.split('/')[1] for a in apis]
PREFIX = ['get','add','create','edit','update','delete','remove','un','ai','login','bind',
          'search','sign','re','wx','alipay','ios','point','score','view','sync','submit',
          'quick','change','save','cancel','apply','execute','stop','collect','contribute',
          'exchange','destroy','record','set','modify','unbind','pay']
groups = collections.OrderedDict()
for m in names:
    g = 'misc'
    for pre in PREFIX:
        if m.lower().startswith(pre):
            g = pre; break
    groups.setdefault(g, []).append(m)

L = []
L.append('/// 接口路径常量 — 抽取自 `libapp.so` 字符串表（`fitnessApi/<method>` 共 %d 条）。' % len(names))
L.append('///')
L.append('/// 原工程使用 `Constant.apiNs + method` 拼接；这里为每条接口生成一个常量，')
L.append('/// 避免业务层出现裸字符串。')
L.append('class FitnessApi {')
L.append('  FitnessApi._();')
L.append('')
L.append("  static const String ns = 'fitnessApi/';")
L.append('')
for g, ms in groups.items():
    L.append('  // ── %s ──' % g)
    for m in sorted(set(ms)):
        const = m[:1].upper() + m[1:]
        L.append("  static const String %s = '%s';" % (const, m))
    L.append('')
L.append('  /// 全部接口（按原顺序）')
L.append('  static const List<String> all = <String>[')
for m in names:
    L.append("    '%s'," % m)
L.append('  ];')
L.append('')
L.append('  /// 需要按 SSE 流式消费的接口')
L.append('  static const List<String> streaming = <String>[')
for m in names:
    if m.endswith('Stream'):
        L.append("    '%s'," % m)
L.append('  ];')
L.append('}')
open(r'D:\AI开发\食卡卡\04-replica\calmotion\lib\constant\api_path.dart','w',encoding='utf-8').write('\n'.join(L))
print('groups:', len(groups), 'consts:', sum(len(set(v)) for v in groups.values()))
