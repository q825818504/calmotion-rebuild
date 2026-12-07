# CHANGELOG

本仓库从「原应用解构」到「本地无限制版复刻」的完整演进记录。
版本号对应 `pubspec.yaml`；小节按**功能域**组织，而非提交顺序。

---

## v1.1.0 — 功能补齐（当前）

在 v1.0.0 基础上补齐 `docs/11` 列出的页面缺口。

### AI（P0）
- 接入真实供应商：OpenAI 兼容端点 + Bearer key + model（OpenCode Go / Magpie / 自定义）
- 配置页：拉模型列表、测试连接、温度、系统提示词、5 套人设
- 多会话（新建/切换/重命名/删除 + 旧数据迁移）
- SSE 流式响应（跨 chunk 残行拼接、多格式增量解析、无流自动回退）
- 回复操作：重新生成 + 复制
- **拍照识食**：多模态请求 + JSON 解析 + 一键记录

### 记录与计划（P1）
- 自定义食物（每 100g 九项营养 + 单位克重，并入搜索/分类）
- 自定义运动（MET 值 + 9 条参考表，并入运动列表）
- 断食记录页（统计 + 逐日明细 + 删单日）
- 饮食日记（写/列表/查看/搜索 + 配图本地化存储）
- 营养比例编辑（三滑杆联动恒 100% + 5 套配比）
- 目标体重与计划（进度条 + 四档节奏 + 结束计划）

### 回顾与分享（P2）
- 分享卡片（三种模板 → RepaintBoundary 渲染 PNG → 保存/系统分享）
- 月报统计（总摄入/日均/运动消耗/体重变化）
- 徽章（13 项，实时判定）
- 身体数据列表 + 体型照片
- 365 天记录热力图
- 关于 / 帮助（6 组 FAQ）/ 更多（诊断信息）

### 硬件与外部（P3）
- 体脂秤：手动录入九项体成分（共用 BodyData 落库路径），
  页面内说明为何未引入 BLE
- 拍照识食依赖供应商支持图片输入

### 工程
- 测试 79 → **93**（新增 AI 多模态 2 项 + 供应商配置 12 项）
- 新增依赖 `share_plus`；`image_picker` 正式启用

---

## v1.0.0 — 本地无限制版

### 解构

- 分包结构、`AndroidManifest`（33 KB 明文）、5 个 dex 的 30,973 个类
- `libapp.so` 快照指纹：Dart 3.13.4 / hash `0451907c…` / `compressed-pointers`
- 540 条 `package:fitness/**` library 路径、154 个 `fitnessApi/*` 接口
- 3,450 条真实中文文案（靠字体 cmap 白名单从 UTF-16 快照中提取）
- 376 个静态资源、42 个设计 Token、5 个字重
- 25 个原生类（含 7 个桌面小组件 Provider）

### 复刻 · 页面

- 一级页 5 个：首页、食谱、AI、断食、我的
- 二级页：启动、首次引导（3 步）、食物搜索、食物详情、记录食物、记录运动、营养分析、数据报告、身体数据、数据备份、单位设置、地区语言
- 长按饮食记录支持：改份量 / 改时间 / 删除
- 每个餐次超过 3 条自动折叠

### 复刻 · 数据层

- `LocalStore`（SharedPreferences 封装）+ `LocalRepository`（9 类业务 CRUD）
- 本地档案 `Profile`，热量推荐用 Mifflin-St Jeor 本地计算
- 内置 154 条食物库（14 个分类，含每 100g 完整营养与单位克重）
- 记录携带 calorie/carb/protein/fat/fiber/sodium/calcium/iron/cholesterol
- 食谱：创建（按三餐自动组合）/ 列表 / 详情 / 删除
- 食物收藏：星标切换 + 收藏分类 + 我的页入口

### 复刻 · 原生层

- 7 个 `AppWidgetProvider` + 2 个 `RemoteViewsService`，类名与 Manifest 声明一致
- 断食器用 `AlarmManager` 60s 驱动重绘
- 热力图用 `GridView` + `RemoteViewsFactory`，6 级色阶
- `values-night` 资源限定符实现深色跟随（零 Kotlin 改动）
- 点击直达：`add_calorie` 开食物列表、`add_water` 直接记 250ml、`hotmap` 开报告

### 复刻 · AI

- 分区渲染：`text` / `thought` / `card` / `url` / `action`
- 7 种结构化卡片，回复掺入真实本地数据
- 无限次对话（原应用按「AI 电量」计费）
- 会话本地持久化 + 清空 + 重新生成

### 品牌

- 桌面图标用原应用 logo（`fitness_logo_round.png`）重新生成，替换 Flutter 模板默认图标
- 5 个密度 legacy 图标（48~192px）+ 5 个密度自适应前景（108~432px）
- Android 8+ 自适应图标：`mipmap-anydpi-v26/ic_launcher.xml`，白底 + 品牌前景 + monochrome

- 原生启动屏改为白底 + 居中品牌 logo，与 Flutter `SplashPage` 视觉连续
  （`drawable-nodpi/launch_logo.png` + `launch_background.xml` + `splash_background` 色）

### 分发

- Release 签名配置（keystore 不入库，缺失时回退 debug 签名）
- R8 混淆 + 资源裁剪，`proguard-rules.pro` 保留桌面小组件类
- `--split-per-abi` 产物：arm64 63.6 MB / armv7 61.5 MB / x86_64 64.9 MB（debug 为 227 MB）
- AGP 9 的 `lintVitalAnalyzeRelease` 崩溃已绕过（`checkReleaseBuilds = false`）

### 工程化

- 79 个测试（5 个文件：数据层 349 行 / 序列化往返 416 行 / UI 渲染 170 行 / 备份 145 行 / 公式 130 行）
- GitHub Actions：`dart analyze` + `flutter test` + `build apk`
- `dart format` 全量统一

### 剔除（相对原应用）

- 账号体系：登录页、`UserModel`、token
- 会员：VIP 卡、套餐、AI 电量
- 付费：充值、订单、发票、积分商城、收货地址、邀请
- 网络层：`network/` 全目录 + `api_path.dart`（154 接口仅在文档中归档）

### 关键修复

| 问题 | 影响 |
|---|---|
| `DiaryItem.fromJson` 用 `containsKey('sportId')` 判断 `isSport` | **所有饮食记录读回变运动**，首页/报告/分析/小组件全空 |
| 食物单位克重未参与计算 | 1 碗米饭记成 116 而非 174 kcal |
| 断食开始未落盘 | App 被杀后正在进行的断食丢失 |
| `recordedDates` 依赖 `meta.dates` 索引 | 删光记录后「累计天数」虚高 |
| 档案变更不推首页 | 改完体重预算仍是旧值 |
| `updateRecordHeft` 用页面日期 | 跨天补记时会改错天 |
| 深色下轨道色过亮 | `#E6FBEB` 在深色背景上刺眼 |
| 月报只取本月 1 号至今 | 每月 1 号打开几乎全空 |

---

## 关键提交索引

> 只列有实质改动的提交，格式/文档微调从略。

| 提交 | 主题 |
|---|---|
| `a5de491` | 解构 + 复刻工程初始化 |
| `89fd54e` | 7 个桌面小组件与数据层 |
| `499f2ca` | 食物搜索/详情与设置页 |
| `0cd579f` | 改为本地无限制版，剔除账号/会员/付费 |
| `d7900ad` | AI 分区渲染，对话无限次 |
| `3e32533` | 154 条离线食物库 |
| `a190148` | 数据备份/恢复 + 体重趋势 |
| `9219ded` | 三步引导 |
| `8a720c2` | 断食周记录 + 报告真实数据 |
| `045b869` | 小组件深色跟随 |
| `28f319f` | 记录长按删除 + 深色对比度 |
| `f330362` | 饮水 7 天迷你柱 |
| `eb3b2e2` | 运动入口 + 天数虚高修复 |
| `d0b4765` | 修改份量 |
| `75904d9` | 份量口径统一 + 营养分析真实数据 |
| `0b04dd1` | 断食跨进程恢复 + 月报滚动 + 日期边界 |
| `0a8130a` | 档案联动 + 记录时刻显示 |
| `b3e58de` | 断食同日累加 / 弃用索引 / 月报近 30 天 |
| `631b174` | 体重记录删除 |
| `20033c9` | 断食跨天拆分 + AI 会话持久化 |
| `b8ea5d7` | 备份合并恢复 + 序列化加固 |
| `29f8236` | 小组件点击直达 |
| `1199315` | 食谱模块接本地数据 |
| `e820c24` | 36 个单测 + isSport 严重 bug 修复 |
| `c06ab28` | 全模型往返测试 + CI |
| `b10915c` | 修改记录时间 |
| `82a19de` | 钙/铁/胆固醇打通 |
| `f0c029b` | dart format |
| `734eac9` | 折叠 + 覆盖提示 + 每日计划判定 |
| `d940942` | 食物收藏 |
| `49b9018` | AI 重新生成 |
| `e62be1a` | 可交付文档：CHANGELOG / 功能清单 / 构建手册 |
| `ad6c957` | 12 个 UI 渲染测试 |
