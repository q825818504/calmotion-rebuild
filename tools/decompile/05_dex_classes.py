# -*- coding: utf-8 -*-
import struct, sys, os, glob, json, collections
sys.stdout.reconfigure(encoding='utf-8')

def uleb(b, o):
    r=0; s=0
    while True:
        x=b[o]; o+=1; r |= (x&0x7f)<<s
        if not (x&0x80): break
        s+=7
    return r,o

def parse_dex(path):
    b=open(path,'rb').read()
    assert b[:4]==b'dex\n'
    string_ids_size, string_ids_off = struct.unpack_from('<II', b, 0x38)
    type_ids_size, type_ids_off = struct.unpack_from('<II', b, 0x40)
    class_defs_size, class_defs_off = struct.unpack_from('<II', b, 0x60)
    # strings (lazy)
    def get_str(i):
        off = struct.unpack_from('<I', b, string_ids_off + i*4)[0]
        _, o = uleb(b, off)
        e = b.index(b'\x00', o)
        return b[o:e].decode('utf-8','replace')
    def get_type(i):
        si = struct.unpack_from('<I', b, type_ids_off + i*4)[0]
        return get_str(si)
    classes=[]
    for i in range(class_defs_size):
        o = class_defs_off + i*32
        class_idx, access, super_idx, ifaces, srcfile, ann, cdata, sv = struct.unpack_from('<IIIIIIII', b, o)
        name = get_type(class_idx)
        sup = get_type(super_idx) if super_idx != 0xffffffff else None
        classes.append((name, sup, access, cdata))
    return b, classes, get_str, get_type

dexes = sorted(glob.glob(r'D:\AI开发\食卡卡\01-extract\apk\classes*.dex'))
allc = {}
methods_total = 0
for p in dexes:
    b, classes, gs, gt = parse_dex(p)
    own = [c for c in classes if c[0].startswith('Lcom/jk/fitness')]
    methods = 0
    for name, sup, access, cdata in own:
        if cdata:
            o = cdata
            sf, o = uleb(b,o); inf, o = uleb(b,o)
            dm, o = uleb(b,o); vm, o = uleb(b,o)
            for _ in range(sf+inf):
                _, o = uleb(b,o); _, o = uleb(b,o)
            for _ in range(dm+vm):
                _, o = uleb(b,o); _, o = uleb(b,o); _, o = uleb(b,o)
            methods += dm+vm
    methods_total += methods
    print(f'{os.path.basename(p)}: classes={len(classes)} own={len(own)} methods={methods}')
    for name, sup, access, cdata in own:
        allc[name] = sup
print('total own classes:', len(allc), 'total own methods:', methods_total)
with open(r'D:\AI开发\食卡卡\03-analysis\dex_own_classes.txt','w',encoding='utf-8') as f:
    for k in sorted(allc): f.write(f'{k}\t{allc[k]}\n')
print('--- sample own classes ---')
for k in sorted(allc)[:60]: print('   ', k, '<-', allc[k])
