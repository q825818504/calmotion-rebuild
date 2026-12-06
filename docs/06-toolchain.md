# 06 · 工具链与失败记录

记录本次解构实际用到的工具、版本，以及**没能走通**的路线（对后来者最有价值的部分）。

---

## 1. 实际生效的工具链

| 工具 | 版本 | 用途 |
|---|---|---|
| Python | 3.12 | 全部自写解析脚本 |
| androguard | 4.1.4 | AXML / ARSC 解析（`AXMLPrinter`） |
| fontTools | 最新 | 字体 cmap 提取（中文文案白名单，本次的关键技巧） |
| Pillow | 12.3 | PNG 主色统计 |
| pyelftools | 最新 | `libapp.so` / `libflutter.so` ELF 结构与 `.rodata` 提取 |
| Flutter SDK | 3.50.2 (stable) / Dart 3.14.2 | 复刻工程构建 |
| JDK | Temurin 17.0.2 | Gradle |
| Android SDK | platform 36 / build-tools 36.0.0 | APK 打包 |
| Git | 2.56.1 | 仓库（注意：Flutter 的 `update_engine_version.ps1` 强依赖 `git` 在 PATH） |

### 自写的解析器（都在 `03-analysis/` 里，可复用）

| 脚本 | 作用 |
|---|---|
| `01_manifest.py` / `02_axml.py` | Manifest 二进制 → 明文 XML |
| `03_elfinfo.py` | ELF 段表 / `.dynsym` 枚举 |
| `04_strings.py` | ASCII 字符串 + URL 提取 |
| `11_dex.py` | **自写 DEX 解析**：string_ids / type_ids / class_defs + ULEB128 解 class_data，统计每类方法数 |
| `13_cjkextract.py` / `19_cjkclean.py` | UTF-16LE 双相位扫描 + 字体白名单过滤 |
| `14_fontcmap.py` | 字体字符集（7,713 字） |
| `20_genapi.py` | 接口常量代码生成 |
| `21_apidoc.py` | 接口文档生成 |

---

## 2. 失败路线：blutter（Dart AOT 反汇编）

### 2.1 为什么想用它

`libapp.so` 是 Dart AOT 快照，没有符号表。`blutter` 的思路是**按快照版本重新编译 Dart VM**，
再利用 VM 的 `RawObject` 布局解析快照，从而拿到类、函数、反汇编。这是目前唯一成熟的
Flutter AOT 反编译方案。

### 2.2 卡点一：符号名变更

`blutter/extract_dart_info.py` 硬编码查找 `_kDartVmSnapshotData`：

```python
sym = dynsym.get_symbol_by_name('_kDartVmSnapshotData')[0]
```

但本 APK 的 `libapp.so` `.dynsym` 只有 3 个符号：

```
_kDartSnapshotText     0x5a0000  size 9,078,720
_kDartSnapshotData     0x0002c0  size 5,856,256
_kDartSnapshotBuildId  0x0001c8  size 32
```

**没有** `_kDartVmSnapshotData`。原因是 Flutter 新版把 VM 快照并入了 `libflutter.so`
（本包的 flags 里有 `no-shared_data`），`libapp.so` 只剩 isolate 快照且改名 `_kDartSnapshotData`。

> 修复尝试（已打补丁，保留了回退链）：
> ```python
> for _name in ('_kDartVmSnapshotData', '_kDartSnapshotData',
>               '_kDartIsolateSnapshotData', '_kDartSnapshotText'):
>     _found = dynsym.get_symbol_by_name(_name)
>     if _found:
>         sym = _found[0]; break
> ```
> 打补丁后 Dart 信息提取成功：
> ```
> Dart version: 3.13.4, Snapshot: 0451907c2eaa8467e848c0067bfe8ed4, Target: android arm64
> flags: product no-asan no-msan no-tsan no-shared_data no-code_comments
>        no-dwarf_stack_traces arm64 android compressed-pointers
> ```

### 2.3 卡点二：Dart 3.13.4 编译失败（终止点）

`blutter` 随后 `git clone dart-lang/sdk` 到 tag `v3.13.4`，用 CMake + Ninja + MSVC 2022
编译 `dartvm3.13.4_android_arm64` 目标（280 个编译单元）。拉到第 118/280 时失败：

```
[118/280] Building CXX object CMakeFiles\dartvm3.13.4_android_arm64.dir\runtime\vm\os_win.cc.obj
...
ninja: build stopped: subcommand failed.
```

**结论**：`blutter` 的 shim 层与 Dart 3.13.4 的 `runtime/vm/*` 内部结构不兼容
（`compressed-pointers` + 新版 `class_table` / `ffi_callback_metadata` 变化）。
需要修改 `blutter` 的 `external/dartvm/*.cc` 系列 shim，成本不低于自行实现。

### 2.4 放弃后的替代方案（本次采用）

不解析对象图，而是把快照当作**带旁证的字符串容器**：

1. ASCII run 提取 → 拿到全部 `package:fitness/**` library 路径（540 条）、
   `fitnessApi/*`（154 条）、URL、类名、字段名；
2. UTF-16LE 双相位 + **字体 cmap 白名单** → 拿到 3,450 条真实 UI 文案；
3. 资源文件名 + SVG `fill` + PNG 主色 → 还原设计系统；
4. 用以上四类旁证重建页面结构与交互。

这条路拿不到函数级控制流，但**足以做到结构与视觉的高保真复刻**，且成本低一个数量级。

---

## 3. 其它踩坑记录

| 坑 | 现象 | 解法 |
|---|---|---|
| 中文路径 + `.bat` | cmd 用 GBK 读 bat，中文路径被截断（`'nit' is not recognized`） | 把工作目录搬到纯 ASCII 路径（`C:\jkrev`），或改用 PowerShell 直接调进程 |
| `Expand-Archive` 解压 jadx | 报「找不到中央目录结尾记录」 | 用 Python `zipfile` 解压 |
| GitHub Release 下载 | 返回 0 字节或 HTML | 换镜像源（如华为云 `mirrors.huaweicloud.com`） |
| `flutter pub get` 版本冲突 | `flutter_screen_lock ^9.3.0` 不存在；`intl` 需 `^0.20.3`（被 `flutter_localizations` 顶死） | 精简依赖 + 按 SDK 约束改版本 |
| `dart.bat analyze` | 报 `git : The term 'git' is not recognized`，`Unable to determine engine version` | 必须把 `C:\Program Files\Git\cmd` 加进 PATH |
| Flutter 3.50 模板 | 生成 `import 'package:material_ui/material_ui.dart'`，`package:flutter/material.dart` 变为 deprecated | 保留 `flutter/material.dart`（仍可用，仅 info 级告警）；如需对齐新版可全局替换 |
| `flutter create --overwrite` | 覆盖了 `lib/main.dart` | 先备份 `pubspec.yaml`，`create` 后重写 `main.dart`；或先 `create` 到临时目录再拷 `android/` |

---

## 4. 复现命令

```powershell
# 1. 解包
python -c "import zipfile;zipfile.ZipFile('base.apk').extractall('01-extract/apk')"

# 2. Manifest → 明文
python 03-analysis/02_axml.py

# 3. 字符串（ASCII + URL）
python 03-analysis/04_strings.py

# 4. DEX 类表
python 03-analysis/11_dex.py

# 5. 字体字符集 → 中文文案
python 03-analysis/14_fontcmap.py
python 03-analysis/19_cjkclean.py

# 6. 接口清单 / 文档
python 03-analysis/10_apis.py
python 03-analysis/20_genapi.py
python 03-analysis/21_apidoc.py
```
