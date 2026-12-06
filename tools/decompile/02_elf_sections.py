# -*- coding: utf-8 -*-
import struct, sys, re, json, os
sys.stdout.reconfigure(encoding='utf-8')
p = r'D:\AI开发\食卡卡\01-extract\apk\lib\arm64-v8a\libapp.so'
data = open(p,'rb').read()
print('size', len(data))
print('magic', data[:8])
# ELF section headers / symbols
from struct import unpack_from
assert data[:4]==b'\x7fELF'
ei_class=data[4]; ei_data=data[5]
print('class',ei_class,'data',ei_data)
e_shoff=unpack_from('<Q',data,0x28)[0]
e_shentsize=unpack_from('<H',data,0x3a)[0]
e_shnum=unpack_from('<H',data,0x3c)[0]
e_shstrndx=unpack_from('<H',data,0x3e)[0]
secs=[]
for i in range(e_shnum):
    off=e_shoff+i*e_shentsize
    name,typ,flags,addr,offset,size,link,info,align,entsize=unpack_from('<IIQQQQIIQQ',data,off)
    secs.append(dict(i=i,name=name,typ=typ,addr=addr,offset=offset,size=size,entsize=entsize,link=link))
shstr=secs[e_shstrndx]
def sname(n):
    e=data.index(b'\0',shstr['offset']+n)
    return data[shstr['offset']+n:e].decode()
for s in secs:
    s['sname']=sname(s['name'])
for s in secs:
    print(f"{s['i']:>3} {s['sname']:<22} type={s['typ']:<3} addr=0x{s['addr']:08x} off=0x{s['offset']:08x} size={s['size']:>9} entsz={s['entsize']}")
