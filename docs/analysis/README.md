# analysis · 原始取证数据

本目录是 `docs/01`~`docs/06` 里所有数字的**原始出处**。
每个文件都能用 `tools/decompile/` 下的脚本从 `base.apk` 重新生成。

> 目标 APK：`base.apk`（128,559,897 bytes）　包名 `com.jk.fitness`　版本 4.0.2 (294)
> 解包位置：`01-extract/apk/`（`python -c "import zipfile;zipfile.ZipFile('base.apk').extractall('01-extract/apk')"`）

---

## 文件对照表

| 文件 | 来源 | 生成脚本 | 说明 |
|---|---|---|---|
| `AndroidManifest.xml` | `apk/AndroidManifest.xml`（二进制 AXML） | `tools/decompile/01_manifest_to_xml.py` | 33,848 字节明文。含组件树、42 条权限、深链 scheme、7 个小组件的 `android.appwidget.provider` 元数据 |
| `api_endpoints.txt` | `lib/arm64-v8a/libapp.so` | `tools/decompile/04_api_endpoints.py` | **154** 个 `fitnessApi/<method>`，一行一个，按原顺序 |
| `cjk_clean.txt` | `libapp.so` | `tools/decompile/10_cjk_strings.py` | **3,450** 条高置信中文文案（字体白名单过滤后）。这是复刻 UI 文案的主要依据 |
| `cjk_strings.txt` | `libapp.so` | 早期版本（未过滤） | 5.2 MB 的原始扫描结果，噪声大，仅作对照；实际使用的是 `cjk_clean.txt` |
| `dart_packages.json` | `libapp.so` | `tools/decompile/08_dart_packages.py` | **125** 个 Dart 依赖包名（含 flutter 自身与三方插件） |
| `dex_own_classes.txt` | `apk/classes*.dex` | `tools/decompile/05_dex_classes.py` | 从 30,973 个类里筛出的 **25** 个 `com.jk.fitness` 自有类，含父类 |
| `flutter_assets_list.json` | `apk/assets/flutter_assets/` | `tools/decompile/06_asset_inventory.py` | **376** 个资源的路径与字节数 |
| `font_charset.json` | `apk/assets/flutter_assets/assets/fonts/*.ttf` | `tools/decompile/07_font_charset.py` | 两款字体的 cmap 字符集。`AlibabaHealth` 只有 **7,713** 字 —— 这是中文提取白名单的来源 |
| `fitness_libraries.txt` | `libapp.so` | `tools/decompile/03_strings_and_urls.py` + 按前缀筛选 | **538** 条有效 `package:fitness/**` 路径（字符串表里 540 条，2 条因相邻串粘连带尾字符）。`docs/02` 架构还原的文件级依据 |
| `svg_color_usage.md` | `images/svg/*.svg` | 本仓库 `03-analysis/80_evidence_files.py` | 56 个 SVG 的色值频次：文件数 / 出现次数 / 具体文件名。`docs/05` 主色结论的原始依据 |
| `libapp_strings_ascii.sample.txt` | `libapp.so` | `tools/decompile/03_strings_and_urls.py` | 71,671 条 ASCII 串的前 20,000 条（完整表约 4 MB，未入库）。含 `package:fitness/**` 路径、类名、字段名、URL |

---

## 关键结论的溯源

| 结论 | 出自 |
|---|---|
| 这是 **Flutter AOT 应用**，业务 100% 在 `libapp.so` | `dex_own_classes.txt`（30,973 类里只有 25 个自有类）+ `docs/01` 的 ELF 结构 |
| Dart **3.13.4** / 快照 hash `0451907c…` | `libflutter.so` 的 `.rodata`（`tools/decompile/02_elf_sections.py` 辅助定位） |
| 源码构建路径 `/Users/xulinggang/.../fitness/` | `libapp_strings_ascii.sample.txt` 里的 `file:///` 记录 |
| 主色 **`#5CB370`** | `docs/05` 的 SVG `fill` 频次统计（12 个 SVG 交叉验证）+ `tools/decompile/09_color_palette.py` 的 PNG 采样 |
| **154** 个后端接口 | `api_endpoints.txt` |
| **3,450** 条中文文案 | `cjk_clean.txt` |
| **7** 个桌面小组件 + **2** 个 RemoteViewsService | `AndroidManifest.xml` 的 `<receiver>` / `<service>` 声明 |
| 字体族 `LXGW 975 Yuan SC` / `AlibabaHealth` | `docs/analysis` 里没有单独文件，原始出处是 `flutter_assets/FontManifest.json`（内容已抄入 `docs/05`） |

---

## 未入库的中间产物

解构过程中还生成过一些文件，因为体积或价值原因没有放进仓库：

| 文件 | 体积 | 为什么没入库 |
|---|---|---|
| 完整 ASCII 串表（71,671 条） | ~4 MB | 只保留了前 20,000 条样本，完整版可用脚本重跑 |
| `cjk_strings.txt` 的完整版 | 5.2 MB | 已入库（噪声大但保留作对照） |
| 各 dex 的完整类表（30,973 条） | ~2 MB | 只保留了 25 个自有类，其余全是 androidx / kotlin / 三方 SDK |
| `libapp.so` / `libflutter.so` | 27 MB | 二进制不入库；用 `base.apk` 自己解包即可 |

---

## 复核方式

```bash
# 1. 准备
pip install androguard fonttools pillow pyelftools
python -c "import zipfile;zipfile.ZipFile('base.apk').extractall('01-extract/apk')"

# 2. 重跑任意一项（脚本内的路径需按实际位置调整）
python tools/decompile/04_api_endpoints.py    # → 应得到 154 行
python tools/decompile/10_cjk_strings.py      # → cjk_clean.txt 行数应 ≈ 3450
python tools/decompile/05_dex_classes.py      # → 应列出 25 个自有类
```
