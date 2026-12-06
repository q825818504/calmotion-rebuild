# 07 · 复刻完成度与后续路线

以原工程 540 个 Dart library 为分母，本仓库当前覆盖情况如下。

---

## 1. 总体进度

| 维度 | 原工程 | 已复刻 | 覆盖率 |
|---|---|---|---|
| Dart 业务文件 | 540 | 63 | 结构骨架 + 一级页面 + 数据层 |
| 一级页签 | 5 | 5 | 100% |
| 二级页面 | ≈ 180 | 5 | 入口页 |
| 后端接口常量 | 154 | 154 | **100%** |
| 设计 Token（颜色） | 42 | 42 | **100%** |
| 字体 | 5 字重 | 5 字重 | **100%** |
| 静态资源 | 376 | 376 | **100%**（原样复用） |
| 数据模型 | 55 | 24 | 核心模型全覆盖 |
| 多语言 | 4 | 4 | 骨架 + 核心词条 |
| **原生小组件** | **7 + 2** | **7 + 2** | **100%**（含布局/图标/集合视图） |
| 原生 Kotlin 类 | 25 | 11 | Flutter 壳 + 全部小组件 |

---

## 2. 已完成清单

### 2.1 基础设施

- `lib/constant/app_colors.dart` — 42 个色值，全部有 SVG/PNG 取证来源
- `lib/constant/text_style.dart` — 字体族 + 15 档字号
- `lib/constant/constant.dart` — 域名、协议链接、单位换算、断食计划、营养配比
- `lib/constant/api_path.dart` — **154 个接口常量** + `all` / `streaming` 清单
- `lib/network/` — Dio 单例、拦截器、统一响应、`JsonSafe` 兜底、SSE 流
- `lib/l10n/` — 4 语言（zh 完整，en/ja/ko 覆盖核心词条）
- `lib/view_model/` — `BaseViewModel`（状态机 + 统一请求）、`ThemeModel`（浅/深/系统）、`LanguageModel`（语言+地区联动）、`ConfigModel`（版本比对+远程配置）、`UserModel`（登录态+持久化）、`HotModel`（首页聚合）
- `lib/widget/` — `CalorieRing`（270° 渐变环 + 末端光点）、`MacroRing`、`NutritionBar`、`AppCard`、`SectionTitle`、`EmptyView`、`GreenButton`、`PillTag`

### 2.2 页面

| 页面 | 文件 | 说明 |
|---|---|---|
| 启动 | `pages/page_splash.dart` | Logo 缩放动效 + 登录态分流 |
| 主容器 | `pages/page_home.dart` | IndexedStack + 5 页签 + 中间抬起 AI + 双击退出 + 小组件路由 |
| 首页 | `pages/hot/frag_hot.dart` | 日期条 / 热量表盘 / 三宏 / 三餐记录 / 运动 / 饮水 |
| 记录弹窗 | `pages/hot/food_sport/food_record/add_recod_dialog.dart` | 搜索 + 三 tab + 列表 + 加号落库 |
| 营养分析 | `pages/hot/page_nutrition_analyse.dart` | 环 + 三宏 + 4 条营养条 + 建议 + 免责 |
| 数据报告 | `pages/hot/report/page_report.dart` | 自绘柱状图（周/月）+ 指标 + 总结 + 徽章墙 |
| 食谱 | `pages/recipe/FragRecipe.dart` | 推荐 / 我的 / AI 定制 |
| AI | `pages/ai/AITab.dart` | 对话流 + 打字动效 + 推荐问 + 电量计费提示 |
| 断食 | `pages/abrosia/frag_fasting.dart` | 圆环计时 + 7 档计划 + 周记录 + 重置确认 |
| 我的 | `pages/me/frag_me.dart` | 用户卡 / VIP / 12 宫格 / 退出 |
| 登录 | `pages/me/page_phone_login.dart` | 手机号 + 验证码 + 三方入口 + 地区语言 |

### 2.3 原生层（Android）

| 组件 | 文件 | 说明 |
|---|---|---|
| `MainActivity` | `MainActivity.kt` | FlutterFragmentActivity + 两条通道（widget / calmotion://） |
| 小组件基类 | `widget/BaseWidgetProvider.kt` | 统一 onUpdate、点击 PendingIntent、全局刷新 |
| 数据仓库 | `widget/WidgetData.kt` | 读 `flutter.widget.data` JSON，提供格式化/百分比/断食计时 |
| 今日饮食热量 | `widget/TodayWidgetSmallProvider.kt` | 剩余 kcal + 进度 + 三宏 |
| 今日饮食分析 | `widget/TodayWidgetMediumProvider.kt` | 大数字 + 进度 + 四餐 + 三宏 |
| 快捷饮食记录 | `widget/AddCalorieProvider.kt` | 2×2 快捷入口 |
| 快捷喝水记录 | `widget/AddWaterProvider.kt` | 2×2 快捷入口 |
| 断食器 | `widget/FastingWidgetSmallProvider.kt` | AlarmManager 60s 驱动计时重绘 |
| 热量热力图 | `widget/CalorieMapProvider.kt` + `CalorieMapService` | GridView 集合视图 |
| 运动热力图 | `widget/SportMapProvider.kt` + `SportMapService` | GridView 集合视图 |
| 热力图工厂 | `widget/MapServices.kt` | `RemoteViewsFactory` + 6 级色阶 |

配套资源：`res/layout/widget_*.xml`（6 个）、`res/xml/widget_info_*.xml`（7 个）、
`res/drawable/widget_*.xml`（背景/进度条/图标）、`res/values/{colors,strings_widget}.xml`。

Dart 侧桥：`lib/small_widget/` —— `record_widget_channel.dart`（双通道）、
`WidgetCalorie.dart`、`WidgetFatsing.dart`（保留原工程拼写）、`WidgetHotMap.dart`、`widget_sync.dart`。

### 2.4 数据模型（`lib/bean/`，24 个）

`User` `Diary` `HomeData` `food` `food_heft` `sport` `Fasting` `fasting_record`
`body_data` `body_plan` `vip_item` `shop_item` `IntegralHistory` `my_address`
`sign_data` `InviteRecord` `AINum` `AiNutrition` `AiReportOverview`
`nutrition_analysis` `ConfigVersion` `qi_niu_token` `request_user_field_info` `MeDynamicContent`

字段名全部取自 `libapp.so` 的 JSON key 取证，解析统一走 `JsonSafe` 兜底（int/double/String 三态兼容）。

---

## 3. 后续路线（按优先级）

### P0 — 数据层补齐

1. `lib/bean/` 补齐剩余 51 个模型（字段清单已在 `docs/04-data-models.md`）
2. `lib/network/` 增加 `CacheInterceptor`（离线优先）+ `RetryInterceptor`
3. `HotModel` 接入真实 `getDiaryByDay` 响应结构（当前用 `HomeData.demo()` 兜底）

### P1 — 核心流程闭环

4. 食物搜索 / 详情 / 份量选择（`searchFood` → `getFoodDetail` → `getFoodHeftList` → `addFoodRecord`）
5. AI 拍照识别链路（`aiFoodPhotoStream` SSE + 结果卡片）
6. AI Agent 结构化分区（`ai_part_registry` → `cards/*`）
7. 断食持久化（`getFastingState` / `updateFasting`）
8. 报告真实数据（`getStatistics` / `getCalorieHeapmap`）

### P2 — 平台能力

9. ~~7 个 Android 桌面小组件~~ ✅ **已完成**（7 Provider + 2 RemoteViewsService + 6 布局 + 7 ProviderInfo + Dart 双通道桥）
10. BLE 智能体脂秤（`getBindDeviceList` / `bindDevice` / `getSmartScaleData`）
11. 端侧模型（`onnxruntime` 食物识别 + `sherpa-onnx` 语音），模型需自行训练或授权
12. 三方登录支付（`wechat_kit` / `tencent_kit` / `alipay_kit`，需自有商户号）

### P3 — 体验打磨

13. `styled_text` 富文本内联指令（`<link1:提交纠错>` 这类）
14. 骨架屏 `MosaicShimmer` + 数值滚动 `NumberAnimationWidget`
15. 新手引导 9 步（`page_guide1` ~ `page_guide9`）
16. 分享海报（`page_share` / `share_hot_widget` / `share_scale_report`）

---

## 4. 已知差异（有意为之）

| 项 | 原应用 | 本复刻 | 原因 |
|---|---|---|---|
| `applicationId` | `com.jk.fitness` | `com.jk.fitness` | 保持 1:1；同设备安装会与原版冲突，如需共存改为 `com.jk.calmotion` |
| 签名 | 厂商私钥 | debug keystore | 无私钥 |
| 后端 | `api.calheal.com` | 同（只读调用） | 无服务端源码 |
| 广告 | 字节 Pangle | 未接入 | 需自有广告位 |
| 崩溃上报 | Bugly | 未接入 | 需自有 AppKey |
| 加固 | `libylpacker.so` / `tobEmbedEncrypt` | 无 | 复刻不加固 |
| AI 模型 | ONNX + sense_voice | 占位 | 模型文件不在 APK 内（运行时下载 `sense_voice.zip`） |

---

## 5. 构建产物说明

```
flutter build apk --debug
→ build/app/outputs/flutter-apk/app-debug.apk
```

首次构建需要：
- Gradle 9.5.0（约 130 MB，可换腾讯镜像 `mirrors.cloud.tencent.com/gradle/`）
- Android NDK r28c（约 700 MB，`flutter.ndkVersion`）
- Maven 依赖（AGP 9.3.1 / Kotlin 2.4.20）

已在 `android/gradle/wrapper/gradle-wrapper.properties` 中把 `distributionUrl`
指向腾讯镜像，避免官方源在国内长时间卡住。
