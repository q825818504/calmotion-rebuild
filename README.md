# CalMotion / 食卡卡 · 逆向复刻工程（本地无限制版）

[![CI](https://github.com/q825818504/calmotion-rebuild/actions/workflows/ci.yml/badge.svg)](https://github.com/q825818504/calmotion-rebuild/actions/workflows/ci.yml)
[![tests](https://img.shields.io/badge/tests-93%20passing-brightgreen)]()
[![analyze](https://img.shields.io/badge/dart%20analyze-0%20error%20%2F%200%20warning-brightgreen)]()
[![release](https://img.shields.io/badge/release-v1.0.0-blue)](https://github.com/q825818504/calmotion-rebuild/releases/tag/v1.0.0)

**仓库**：<https://github.com/q825818504/calmotion-rebuild>　|　**产物**：`app-debug.apk`（`com.jk.fitness` 4.0.2 / 294 / targetSdk 36）

> **本地无限制版**：无账号、无会员、无付费、无次数限制。所有数据只存在本机，不发起任何网络请求。
> 改造边界与删除清单见 [`docs/08-local-edition.md`](docs/08-local-edition.md)。

> 对 Android 应用 **`com.jk.fitness`（食卡卡 / CalMotion v4.0.2，versionCode 294）** 的完整静态解构与 Flutter 重建工程。
>
> 原应用：**Flutter 3.x（Dart 3.13.4 AOT）** + 原生 Kotlin 组件（桌面小组件 / 推送 / 支付）。
> 本仓库包含：**解构报告** + **协议还原** + **设计系统** + **可编译运行的 Flutter 复刻实现**。

---

## 1. 这是什么

| 项目 | 说明 |
|---|---|
| 目标 APK | `base.apk`（128,559,897 bytes，`com.jk.fitness` 4.0.2 / 294） |
| 技术栈 | Flutter AOT（`libapp.so`，arm64-v8a）+ Kotlin 原生层 |
| 业务域 | 饮食热量记录 · 营养分析 · 间歇性断食 · 身体数据 · 智能体脂秤 · AI 健康助理 · 食谱 · 会员商城 |
| 解构产物 | 540 个 Dart library 路径、154 个后端接口、376 个静态资源、3450 条中文文案、25 个原生类、完整品牌色板 |
| 复刻产物 | `lib/` 下 68 个 Dart 文件（14,000+ 行）+ `android/` 下 11 个 Kotlin 文件（7 个桌面小组件 + 2 个 RemoteViewsService）；`dart analyze` 零 error/warning，`flutter build apk` 通过 |

---

## 2. 已实现功能

> 全部离线可用，无登录、无会员、无次数限制。

### 饮食记录
- 一日四餐（早/午/晚/加餐）分组记录，单餐超过 3 条自动折叠
- 内置 **154 条**常见食物（14 个分类），支持分类筛选 + 关键字搜索 + 星标收藏
- 份量按食物自身单位克重折算（1 碗米饭 = 150g = 174 kcal），列表与详情口径一致
- 记录长按可**改份量 / 改时间 / 删除**；改份量按比例缩放热量与七项营养
- 热量环（270° 渐变）+ 三宏环 + 膳食纤维/钠/钙/铁/胆固醇五项指标

### 运动与饮水
- 20 种运动 × MET 值，按体重与时长估算消耗
- 饮水 +250ml 累加，附带本周 7 天迷你柱

### 断食
- 7 档计划（16:8 / 18:6 / 20:4 / 14:10 / 12:12 / 24:0 / 36:12）
- 圆环计时，**杀进程重开仍在计时**（状态落盘）
- 跨天断食按自然日拆分归属（22:00→次日14:00 记 2h + 14h）
- 周视图按**当天使用的计划**判定达标，切换计划不改历史

### 身体与报告
- 体重/体脂录入，同日覆盖前明确提示；长按删除
- 体重趋势折线（含目标虚线）+ 体成分明细
- 周报 / 近 30 天月报柱状图（超预算标红，月报可横向滚动）

### AI 健康助理
- **可接入真实模型**：OpenCode Go（`opencode.ai/inference/go/openai/v1`）、
  Magpie 本地网关（`127.0.0.1:3425`）或任意 OpenAI 兼容端点
- 配置页支持拉取模型列表、测试连接、温度、系统提示词
- **5 套人设**：均衡助理 / 严格营养师 / 健身教练 / 温和陪伴 / 只给结论
- **多会话**：新建、切换、重命名、删除；旧对话自动迁移不丢
- **SSE 流式**：边生成边显示（80ms 节流），端点不支持时自动回退
- **AI 拍照识食**：选图 → 多模态识别 → 解析 JSON → 一键记进指定餐次
- 每次请求自动附 `[本机数据]` 摘要（摄入/三宏/运动/饮水/断食/体重/连续天数）
- 未配置供应商时走本地规则，离线可用；回复支持重新生成与复制

### 自定义与计划
- **自定义食物**：按包装营养表新建（每 100g 九项营养 + 单位克重），
  自动进入搜索与分类，与内置 154 条同口径换算
- **自定义运动**：填 MET 值（附 9 条参考表），自动并入运动选择列表
- **营养比例**：碳水/蛋白/脂肪三滑杆联动恒 100%，5 套常见配比一键
- **目标与计划**：目标体重 + 四档节奏 + 进度条，可随时结束重设

### 内容与回顾
- **饮食日记**：写/编辑/删除、按日期分组、搜索、配图（复制到应用目录不裂图）
- **断食记录**：总次数/达标/平均/最长 + 逐日明细，可删单日
- **身体数据**：全部体重记录列表 + 逐日体型照片
- **记录热力图**：365 天网格，五档色阶，点格看当天数值
- **徽章**：13 项成就，全部按本机数据实时判定
- **分享卡片**：今日热量 / 身体数据 / 饮食明细三种模板，
  渲染成 PNG 后可保存或调起系统分享
- **体脂秤**：手动录入九项体成分（未内置蓝牙栈，页面内说明原因）

### 数据
- 三步首次引导（性别/身高/体重/年龄 → 目标与节奏 → 推荐热量）
- 备份：导出到文件 / 复制 JSON 到剪贴板
- 恢复：**覆盖式**或**合并式**（换机迁移不冲掉新机数据）
- 单位（能量/体重/身高/容量）、地区与语言、浅色/深色/跟随系统

### 桌面小组件（Android 原生）
- 7 个小组件：今日热量、今日分析、快捷饮食、快捷喝水、断食器、热量热力图、运动热力图
- 跟随系统深色模式
- 点击直达：记录饮食直接弹食物列表、喝水直接记 250ml、热力图直接开报告

---

## 3. 快速开始

```bash
# 依赖
flutter --version          # 需要 Flutter >= 3.24（开发验证于 3.50.2 / Dart 3.14.2）

flutter pub get
dart analyze lib           # 期望：0 error / 0 warning

# 运行（需 Android 设备或模拟器）
flutter run

# 打包
flutter build apk --debug
```

> 首次 `pub get` 建议配置镜像：
> ```bash
> export PUB_HOSTED_URL=https://pub.flutter-io.cn
> export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
> ```

### 已有实现（可直接看到界面）

| 模块 | 路径 | 说明 |
|---|---|---|
| 启动页 | `lib/pages/page_splash.dart` | Logo 动效 + 登录态分流 |
| 主容器 | `lib/pages/page_home.dart` | 5 个一级页签 + 中间抬起 AI 按钮 |
| 首页（记录） | `lib/pages/hot/frag_hot.dart` | 热量表盘 / 三大营养素 / 三餐 / 运动 / 饮水 |
| 食谱 | `lib/pages/recipe/FragRecipe.dart` | 推荐 / 我的 / AI 定制 三段式 |
| AI 助理 | `lib/pages/ai/AITab.dart` | 对话流 + 推荐问 + 输入条 |
| 断食 | `lib/pages/abrosia/frag_fasting.dart` | 计时圆环 + 计划切换 + 记录 |
| 我的 | `lib/pages/me/frag_me.dart` | 用户卡 / VIP / 功能宫格 |
| 登录 | `lib/pages/me/page_phone_login.dart` | 手机号 + 验证码 + 三方登录 |
| 食物搜索 | `lib/pages/food/page_food_list.dart` | 搜索 / 最近·收藏·自定义 / 一键落库 |
| 食物详情 | `lib/pages/food/page_food_deatil.dart` | 三宏环 + 微量元素 + 份量步进 |
| 单位设置 | `lib/pages/me/page_unit_setting.dart` | 能量/体重/身高/容量 |
| 地区语言 | `lib/pages/me/page_region_language_setting.dart` | 地区影响食物库来源 |

### 原生桌面小组件（7 + 2，与原 Manifest 一一对应）

| 小组件 | Kotlin 类 | 说明 |
|---|---|---|
| 今日饮食热量 | `widget/TodayWidgetSmallProvider` | 剩余 kcal + 进度 + 三宏 |
| 今日饮食分析 | `widget/TodayWidgetMediumProvider` | 大数字 + 四餐明细 |
| 快捷饮食记录 | `widget/AddCalorieProvider` | 2×2 直达记录 |
| 快捷喝水记录 | `widget/AddWaterProvider` | 2×2 直达喝水 |
| 断食器 | `widget/FastingWidgetSmallProvider` | AlarmManager 60s 计时重绘 |
| 热量热力图 | `widget/CalorieMapProvider` + `CalorieMapService` | GridView 集合视图 |
| 运动热力图 | `widget/SportMapProvider` + `SportMapService` | GridView 集合视图 |

数据流：`lib/small_widget/record_widget_channel.dart` → `SharedPreferences("flutter.widget.data")`
→ `WidgetData.kt` → `RemoteViews`；点击回传 `calmotion://widget/<route>` → 页签切换。

---

## 4. 解构方法论

原应用把 **全部业务逻辑编译进 Dart AOT 快照**（`libapp.so`），没有可读 Dart 源码，因此采用分层取证：

| 层 | 手段 | 产出 |
|---|---|---|
| 清单层 | 自写 AXML 解析（androguard） | `AndroidManifest.xml` 明文（33 KB）、组件树、权限、scheme |
| 原生层 | 自写 DEX 类表解析器 | 25 个 `com.jk.fitness` 类、8 个桌面小组件 Provider |
| Dart 层 | 自写 `libapp.so` 字符串提取（ASCII + UTF-16LE 双相位 + 字体字集白名单过滤） | 71,671 条 ASCII 串、3,450 条高置信中文文案、540 条 `package:fitness/**` library 路径、125 个 Dart 依赖包 |
| 协议层 | 从字符串表还原 `fitnessApi/<method>` 命名空间 | **154 个后端接口** |
| 资源层 | `flutter_assets` 全量导出 + `FontManifest.json` + SVG `fill` 采样 + PNG 主色统计 | 376 个资源、精确色板、字体族 |
| 引擎层 | `libflutter.so` `.rodata` 解析 | Dart 3.13.4 (stable)、snapshot hash、编译 flags |

**关键取证数据**（全部可复核）：

```
Dart version : 3.13.4 (stable) (Tue Sep 15 01:01:15 2026 -0700) on "android_arm64"
Snapshot hash: 0451907c2eaa8467e848c0067bfe8ed4
Flags        : product no-asan no-msan no-tsan no-shared_data no-code_comments
               no-dwarf_stack_traces arm64 android compressed-pointers
源码构建路径 : /Users/xulinggang/AndroidStudioProjects/self/fitness_cnAndroid/fitness/
```

> 尝试过的深度路线：`blutter`（Dart AOT → 反汇编）。该工具需按快照版本重编译 Dart VM，在 **Dart 3.13.4** 上编译失败（ninja 在 `runtime/vm/*` 报错），已在 `docs/06-toolchain.md` 记录失败点与补丁；因此改用「快照字符串 + 结构符号 + 资源语义」的静态重建路线。

---

## 5. 仓库结构

```
.
├── docs/                     # 解构与还原文档
│   ├── 01-reverse-engineering.md   APK 分层取证报告
│   ├── 02-architecture.md          540 条 library 路径还原的架构
│   ├── 03-api-protocol.md          154 个接口（分类 + 完整清单）
│   ├── 04-data-models.md           55 个 bean 的字段还原
│   ├── 05-design-system.md         色板 / 字体 / 尺寸 / 动效 / 文案风格
│   ├── 06-toolchain.md             工具链与 blutter 失败记录
│   ├── 07-replica-status.md        复刻完成度与后续路线
│   ├── 08-local-edition.md         本地无限制版改造边界
│   ├── 09-build-guide.md           从零构建手册（镜像/报错/验证清单）
│   ├── 10-verification-report.md   交付验证报告（脚本自动生成）
│   └── analysis/                   原始提取数据（可复核）
│       ├── AndroidManifest.xml
│       ├── api_endpoints.txt
│       ├── dart_packages.json
│       ├── flutter_assets_list.json
│       ├── cjk_clean.txt
│       ├── dex_own_classes.txt
│       └── libapp_strings_ascii.sample.txt
├── lib/
│   ├── bean/                 # 数据模型
│   ├── constant/             # 色板 / 文案样式 / 常量 / 接口路径
│   ├── l10n/                 # zh / en / ja / ko
│   ├── network/              # Dio 封装 + 拦截器 + 统一响应
│   ├── pages/                # 页面
│   ├── view_model/           # provider 状态管理
│   └── widget/               # 通用组件（热量环 / 卡片 / 按钮）
├── assets/                   # 原应用资源（图片 / 字体 / lottie / svg / mp4 / shader）
├── android/                  # 原生壳
└── pubspec.yaml
```

---

## 6. 设计系统（逆向得到的真实值）

品牌主色 **`#5CB370`** —— 来自 12 个 SVG 的 `fill` 属性交叉验证。

| Token | 值 | 来源 |
|---|---|---|
| primary | `#5CB370` | SVG × 12 |
| primaryDeep | `#36AE52` | SVG × 3 |
| textPrimary | `#4F4F4F` | SVG × 14 |
| textSecondary | `#797979` | SVG × 11 |
| textHint | `#A0A0A0` | SVG × 11 |
| divider | `#EEEEEE` | SVG × 4 |
| VIP 金 | `#F3C200` / `#FFD328` | `sign_btn.png` 采样 |
| 碳水 / 蛋白 / 脂肪 | `#F2C14E` / `#6CAAF2` / `#F2966C` | 营养素图表 |
| 字体 | `LXGW 975 Yuan SC`（400/500/700）+ `AlibabaHealth`（45R/85B） | `FontManifest.json` |

---

## 7. 合规声明

- 本仓库为**技术研究与学习**用途的兼容性复现，不含原应用任何私有密钥、证书或可运行的原版二进制。
- `com.jk.fitness` 的名称、商标、美术资源与业务数据权利归原权利人所有。若要公开分发，请**自行替换**品牌名、Logo、字体与图片资源，或取得授权。
- 引用本仓库代码产生的任何后果由使用者自行承担。

---

## 8. 致谢

- [Androguard](https://github.com/androguard/androguard) — AXML / ARSC 解析
- [blutter](https://github.com/worawit/blutter) — Dart AOT 逆向思路参考
- [fontTools](https://github.com/fonttools/fonttools) — 字体 cmap 字符集取证
