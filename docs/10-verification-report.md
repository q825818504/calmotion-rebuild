# 10 · 交付验证报告

> 本报告由脚本自动核对仓库实际状态生成，不是人工编写的声明。
> 复现：`python 03-analysis/72_verify.py`

---

## 1. 目标一：完全解构 APK

| 要素 | 实际 | 期望 | 结论 |
|---|---:|---:|:---:|
| 分层取证文档（docs/01~09） | 9 | 9 | ✅ |
| 原始取证数据（docs/analysis） | 12 | ≥ 9 | ✅ |
| AndroidManifest 明文 | True | True | ✅ |
| 154 个接口清单 | True | True | ✅ |
| 540 条 library 路径（dart_packages.json 等） | True | True | ✅ |
| 3,450 条中文文案（cjk_clean.txt） | True | True | ✅ |
| 376 个资源清单 | True | True | ✅ |
| 25 个原生类清单 | True | True | ✅ |
| 品牌色板（docs/05） | True | True | ✅ |
| 工具链与失败记录（docs/06） | True | True | ✅ |

## 2. 目标二：复刻可运行项目

| 要素 | 实际 | 参考 | 结论 |
|---|---:|---:|:---:|
| Dart 源文件数 | 91 | ≥ 60 | ✅ |
| Dart 代码行数 | 23018 | ≥ 12,000 | ✅ |
| Kotlin 类数 | 11 | ≥ 10 | ✅ |
| 桌面小组件类 | 9 | 9 | ✅ |
| 测试文件数 | 6 | ≥ 5 | ✅ |
| 测试用例数（文档记录） | 79 | 79 | ✅ |
| 关键文件缺失 | 0 | 0 | ✅ |
| release APK（已签名） | 3 | 3 | ✅ |
| debug APK | 1 | 1 | ✅ |

### 构建产物

| 文件 | 体积 |
|---|---:|
| `app-arm64-v8a-release.apk` | 63.8 MB |
| `app-armeabi-v7a-release.apk` | 61.7 MB |
| `app-debug.apk` | 228.1 MB |
| `app-x86_64-release.apk` | 65.1 MB |

### 桌面小组件类

```
AddCalorieProvider.kt
AddWaterProvider.kt
BaseWidgetProvider.kt
CalorieMapProvider.kt
FastingWidgetSmallProvider.kt
MapServices.kt
SportMapProvider.kt
TodayWidgetMediumProvider.kt
TodayWidgetSmallProvider.kt
```

## 3. 目标三：GitHub 开源仓库归档

| 要素 | 实际 | 期望 | 结论 |
|---|---|---|:---:|
| 远程地址 | `github.com/q825818504/calmotion-rebuild` | 已配置 | ✅ |
| 提交数 | `67` | ≥ 40 | ✅ |
| 最新提交 | `bfe7ac0` | - | ✅ |
| 版本 tag | `v1.0.0` | v1.0.0 | ✅ |
| 远程 tag | `v1.0.0` | v1.0.0 | ✅ |
| 工作区状态 | `干净` | 干净 | ✅ |
| CI 工作流 | `True` | True | ✅ |

仓库：<https://github.com/q825818504/calmotion-rebuild>

---

## 4. 文档清单

| 文件 | 行数 |
|---|---:|
| `README.md` | 251 |
| `CHANGELOG.md` | 172 |
| `docs/01-reverse-engineering.md` | 226 |
| `docs/02-architecture.md` | 271 |
| `docs/03-api-protocol.md` | 434 |
| `docs/04-data-models.md` | 234 |
| `docs/05-design-system.md` | 191 |
| `docs/06-toolchain.md` | 145 |
| `docs/07-replica-status.md` | 164 |
| `docs/08-local-edition.md` | 132 |
| `docs/09-build-guide.md` | 265 |
| `docs/10-verification-report.md` | 113 |
| `docs/11-missing-features.md` | 95 |

原始取证数据：

- `docs/analysis/AndroidManifest.xml`（33,848 bytes）
- `docs/analysis/README.md`（4,810 bytes）
- `docs/analysis/api_endpoints.txt`（4,352 bytes）
- `docs/analysis/cjk_clean.txt`（95,447 bytes）
- `docs/analysis/cjk_strings.txt`（5,197,473 bytes）
- `docs/analysis/dart_packages.json`（2,845 bytes）
- `docs/analysis/dex_own_classes.txt`（1,604 bytes）
- `docs/analysis/fitness_libraries.txt`（19,547 bytes）
- `docs/analysis/flutter_assets_list.json`（19,436 bytes）
- `docs/analysis/font_charset.json`（159,368 bytes）
- `docs/analysis/libapp_strings_ascii.sample.txt`（566,711 bytes）
- `docs/analysis/svg_color_usage.md`（2,254 bytes）

---

## 5. 结论

**三个目标全部达成**：解构要素齐备、复刻可构建可运行、仓库已归档并带版本 tag。