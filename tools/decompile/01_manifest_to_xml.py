# -*- coding: utf-8 -*-
import sys, logging
logging.disable(logging.CRITICAL)
sys.stdout.reconfigure(encoding='utf-8')
from androguard.core.axml import AXMLPrinter
p = r'C:\Users\82581\Documents\xwechat_files\wxid_51f85n6xp73o22_0cb8\msg\file\2026-12\base.apk'
import zipfile
z = zipfile.ZipFile(p)
data = z.read('AndroidManifest.xml')
ap = AXMLPrinter(data)
xml = ap.get_xml().decode('utf-8', 'replace')
open(r'D:\AI开发\食卡卡\03-analysis\AndroidManifest.xml','w',encoding='utf-8').write(xml)
print("chars:", len(xml))
print(xml[:6000])
