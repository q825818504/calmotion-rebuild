# tools · 解构与生成脚本

`docs/` 里的结论不是手写的 —— 都由这里的脚本从 APK 里跑出来。
把它们放进仓库是为了**可复现**：拿到 `base.apk` 的人可以重跑一遍，核对每一个数字。

> 脚本是分析过程中逐步写出来的，**内部有硬编码的绝对路径**
> （形如 `D:\AI开发\食卡卡\...`）。使用时把它改成你自己的路径即可，
> 逻辑本身与路径无关。

---

## 目录

```
tools/
├── decompile/          从 APK 提取数据（只读）
├── generate/           生成项目内产物（接口常量 / 食物库 / 图标 / 启动图）
└── verify/             交付验证
```

---

## decompile/ · 从 APK 提取

在解包后的 APK 目录（`01-extract/apk/`）上运行。依赖 `androguard`、`fonttools`、`pillow`、`pyelftools`。

| 脚本 | 输入 | 输出 | 说明 |
|---|---|---|---|
| `01_manifest_to_xml.py` | `AndroidManifest.xml`（二进制） | `docs/analysis/AndroidManifest.xml` | AXML → 明文；拿到组件树、权限、scheme、7 个小组件声明 |
| `02_elf_sections.py` | `lib/arm64-v8a/libapp.so` | 终端输出 | 段表与 `.dynsym`；确认只有 3 个导出符号、快照在 `.rodata` |
| `03_strings_and_urls.py` | `libapp.so` | `docs/analysis/libapp_strings_ascii.sample.txt` | ASCII run 提取 + URL/域名聚类；71,671 条串的来源 |
| `04_api_endpoints.py` | `libapp.so` | `docs/analysis/api_endpoints.txt` | 从字符串里捞出 154 个 `fitnessApi/*` |
| `05_dex_classes.py` | `classes*.dex` | `docs/analysis/dex_own_classes.txt` | **自写 DEX 解析器**（ULEB128 解 class_data），统计 30,973 类中的 25 个自有类 |
| `06_asset_inventory.py` | `assets/flutter_assets/` | `docs/analysis/flutter_assets_list.json` | 376 个资源的清单与体积 |
| `07_font_charset.py` | `*.ttf` | `docs/analysis/font_charset.json` | 字体 cmap；`AlibabaHealth` 只含 7,713 字，是中文提取白名单的来源 |
| `08_dart_packages.py` | `libapp.so` | `docs/analysis/dart_packages.json` | 125 个 Dart 依赖包 |
| `09_color_palette.py` | `images/3.0x/*.png` | 终端输出 | 主色统计；配合 SVG `fill` 得出 `#5CB370` |
| `10_cjk_strings.py` | `libapp.so` | `docs/analysis/cjk_clean.txt` | **关键技巧**：UTF-16LE 双相位扫描 + 字体 cmap 白名单，把中文文案的噪声从 33% 压到可用 |

### 中文文案为什么需要白名单

Dart AOT 快照里 two-byte string **没有分隔符、紧密排列**，直接按 2 字节扫描会把相邻字符串粘连，
且随机字节对落进 U+4E00–U+9FA5 的概率约 33%。

`10_cjk_strings.py` 的做法：用 `AlibabaHealth` 字体的 cmap（7,713 字，正好等于应用实际用字）
作为白名单过滤，再叠加「长度 ≥ 5」「同字重复不超过 1/4」两条规则，最终得到 3,450 条可用文案。

---

## generate/ · 生成项目产物

| 脚本 | 输出 | 说明 |
|---|---|---|
| `01_api_constants.py` | `lib/constant/api_path.dart` | 154 个接口常量（原始清单 → Dart 常量类） |
| `02_food_database.py` | `assets/data/food_db.json` | 154 条食物，14 个分类；每 100g 营养 + 单位克重 |
| `03_launcher_icons.py` | `res/mipmap-*/ic_launcher*.png`、`mipmap-anydpi-v26/*.xml` | 从 logo 生成 5 密度 legacy + 5 密度自适应前景（抠白 + 66% 安全区） |
| `04_splash_screen.py` | `res/drawable-nodpi/launch_logo.png`、`launch_background.xml` | 原生启动屏，与 Flutter `SplashPage` 视觉连续 |

---

## verify/ · 交付验证

```bash
python tools/verify/verify_delivery.py
```

逐项核对三大目标的每个要素（解构文档数、原始数据、代码规模、测试数、APK 产物、
远程/tag/工作区状态），生成 `docs/10-verification-report.md`。

**这条命令的输出就是交付状态的证据** —— 不需要人工逐条声明。

---

## 未归档的脚本

解构与生成之外的约 60 个脚本是**改造脚本**（对具体文件做精确文本替换，实现每一轮的功能改动），
它们是一次性过程记录：目标文件改完即失效，参考价值低于上面这些工具脚本，因此没有入库。
每个改动在 `CHANGELOG.md` 与提交信息里有完整说明。

---

## 依赖

```bash
pip install androguard fonttools pillow pyelftools requests
```

| 包 | 用于 |
|---|---|
| `androguard` | AXML / ARSC 解析（`01_manifest_to_xml.py`）|
| `fonttools` | 字体 cmap（`07_font_charset.py`、`10_cjk_strings.py`）|
| `pillow` | 图片主色统计与图标生成 |
| `pyelftools` | ELF 段表与符号（`02_elf_sections.py`）|
