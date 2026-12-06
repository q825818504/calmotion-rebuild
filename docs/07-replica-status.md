# 07 · 复刻完成度与后续路线

> 本文反映「本地无限制版」当前状态。原应用是云端订阅制，本仓库刻意去掉了账号/会员/付费，
> 改造边界见 [`08-local-edition.md`](08-local-edition.md)。

---

## 1. 总体进度

| 维度 | 原工程 | 本仓库 | 说明 |
|---|---|---|---|
| 后端接口常量 | 154 | 154（仅归档） | 运行时不调用，见 `docs/03-api-protocol.md` |
| 设计 Token（颜色） | 42 | 42 | 全部有 SVG/PNG 取证 |
| 字体 | 5 字重 | 5 字重 | 霞鹜文楷 975 + 阿里健康体 |
| 静态资源 | 376 | 376 | 原样复用 |
| **原生桌面小组件** | **7 + 2** | **7 + 2** | 含布局/图标/集合视图/深色跟随 |
| 原生 Kotlin 类 | 25 | 11 | Flutter 壳 + 全部小组件 |
| Dart 源文件 | 540 | 68 | 结构骨架 + 全部一级页 + 本地数据层 |
| 数据模型 | 55 | 18 | 只保留本地版需要的（去掉账号/交易类） |
| 多语言 | 4 | 4 | zh 完整，en/ja/ko 核心词条 |
| 页面 | ≈ 180 | 20 | 一级页全齐 + 关键二级页 |
| **测试** | — | **79** | 5 个文件（含 UI 渲染），CI 全绿 |
| CI | — | ✅ | `dart analyze` + `flutter test` + `build apk` |

---

## 2. 已完成清单

### 2.1 基础设施

| 文件 | 说明 |
|---|---|
| `constant/app_colors.dart` | 42 色值（主色 `#5CB370` 来自 12 个 SVG 交叉验证） |
| `constant/text_style.dart` | 字体族 + 15 档字号 |
| `constant/constant.dart` | 单位换算、断食计划、营养配比 |
| `local/local_store.dart` | SharedPreferences 封装（键前缀 `local.`），`dumpAll`/`restoreAll` |
| `local/local_repository.dart` | 饮食/运动/饮水/断食/体重/档案 CRUD + 报告聚合 |
| `local/food_db.dart` | 154 条内置食物加载、分类、搜索、单位换算 |
| `local/backup_service.dart` | 备份导出/解析/恢复（文件 + 剪贴板双通道） |
| `local/json_safe.dart` | JSON 兜底取值 |
| `widget/calorie_ring.dart` | 270° 渐变热量环 + 末端光点 + 深色自适应轨道 |
| `widget/app_card.dart` | 卡片 / 区块标题 / 空态 / 绿色按钮 / 药丸标签 |
| `widget/styled_text.dart` | 内联指令富文本（`<link1:提交纠错>` 等） |

### 2.2 状态层

| 文件 | 说明 |
|---|---|
| `view_model/base_view_model.dart` | 状态机 + 日期游标（无网络方法） |
| `view_model/profile_model.dart` | 本地档案（替代 `UserModel`） |
| `view_model/hot_model.dart` | 首页聚合 + 记录增删改 + 档案联动 |
| `view_model/config_model.dart` | 纯功能开关（无会员/无远端配置） |
| `view_model/theme_model.dart` | 浅/深/跟随系统，轨道色按亮度自适应 |
| `view_model/language_model.dart` | 语言 + 地区 |

### 2.3 页面

**一级页（5 个 tab 全齐）**

| 页面 | 文件 |
|---|---|
| 首页 | `pages/hot/frag_hot.dart` |
| 食谱 | `pages/recipe/FragRecipe.dart` |
| AI | `pages/ai/AITab.dart` |
| 断食 | `pages/abrosia/frag_fasting.dart` |
| 我的 | `pages/me/frag_me.dart` |

**二级页**

| 页面 | 文件 |
|---|---|
| 启动 | `pages/page_splash.dart` |
| 首次引导（3 步） | `pages/guide/page_guide.dart` |
| 食物搜索 | `pages/food/page_food_list.dart` |
| 食物详情 | `pages/food/page_food_deatil.dart` |
| 记录食物弹窗 | `pages/hot/food_sport/food_record/add_recod_dialog.dart` |
| 记录运动弹窗 | `pages/hot/food_sport/food_record/sport_recod_dialog.dart` |
| 营养分析 | `pages/hot/page_nutrition_analyse.dart` |
| 数据报告 | `pages/hot/report/page_report.dart` |
| 身体数据 | `pages/body/page_body_data.dart` |
| 数据备份 | `pages/me/page_backup.dart` |
| 单位设置 | `pages/me/page_unit_setting.dart` |
| 地区语言 | `pages/me/page_region_language_setting.dart` |

### 2.4 原生层

| 组件 | 文件 |
|---|---|
| 7 个 AppWidgetProvider | `widget/TodayWidgetSmall*/Medium*/AddCalorie*/AddWater*/FastingWidgetSmall*/CalorieMap*/SportMap*` |
| 2 个 RemoteViewsService | `widget/MapServices.kt`（`CalorieMapService` / `SportMapService` + `HeatmapFactory`） |
| 基座 | `widget/BaseWidgetProvider.kt` + `widget/WidgetData.kt` |
| 通道 | `MainActivity.kt`（`com.jk.fitness/widget` + `calmotion://widget/<route>`） |
| 深色 | `values-night/colors.xml`（资源限定符，零 Kotlin 改动） |

Dart 侧桥：`lib/small_widget/`（`record_widget_channel` / `WidgetCalorie` / `WidgetFatsing` / `WidgetHotMap` / `widget_sync`）。

### 2.5 本轮修复的正确性问题

| 问题 | 影响 | 修复 |
|---|---|---|
| 食物单位克重未参与计算 | 1 碗米饭记成 116 而非 174 kcal | `Food.unitGram` + `FoodDb.unitGramOf`，两个入口统一 |
| `fiber`/`sodium` 从未落库 | 营养分析只能显示写死值 | 全链路打通到 `HomeData` |
| 断食开始未落盘 | App 被杀后正在进行的断食丢失 | `_start` 落盘 + `_restoreState` |
| `recordedDates` 依赖索引 | 删光记录后天数虚高 | 直接枚举 `diary.*` 键 |
| 档案变更不推首页 | 改完体重预算仍是旧的 | `ChangeNotifierProxyProvider` + `Profile.==` |
| 深色下轨道色过亮 | `#E6FBEB` 在深色背景上刺眼 | 按 `isDark` 降到主色 18% |
| 月报 31 根柱挤成一团 | 标签重叠不可读 | 横向滚动，每天 ≥17px |

---

## 3. 后续路线

### P1 — 数据正确性

1. `page_report` 的「月报」跨月边界：当前 `monthCalories()` 只取本月，月初查看时几乎全空
2. 断食跨天归属：跨过 0 点的断食只记在结束那天，周视图会少一天
3. 备份恢复后 `recordedDates` 与 `meta.dates` 可能不一致（索引已不参与计算，但残留键未清）

### P2 — 功能补齐

4. 体重/围度的历史编辑与删除（目前只能新增，同日覆盖）
5. 食谱模块接本地数据（当前是静态示例卡片）
6. AI 对话的会话持久化（现在退出即清空）
7. 数据导入的「合并」模式（当前只有覆盖）

### P3 — 平台能力

8. BLE 智能体脂秤（原应用的核心硬件能力）
9. 端侧模型（ONNX 食物识别 / sherpa-onnx 语音），模型需自行训练或授权
10. 桌面小组件的点击直达细分路由（现在只切页签，不打开具体弹窗）

### P4 — 工程化

11. ~~引入 `flutter_test` 与关键路径单测~~ ✅ **已完成**（79 个用例，覆盖数据层、序列化往返、备份往返、UI 渲染）
12. ~~`dart format` 统一格式~~ ✅ **已完成**（39 个文件重排，测试仍全绿）
13. ~~CI（GitHub Actions：analyze + test + build apk）~~ ✅ **已完成**（真实环境两次验证通过）

### P5 — 待办

14. ~~首页饮食卡按餐次折叠 / 展开全部~~ ✅ **已完成**（每餐最多 3 条，可展开/收起）
15. ~~断食周视图按每日计划判定达标~~ ✅ **已完成**（`fasting.<date>.plan` 随记录落盘）
16. ~~体重记录「同日覆盖」提示~~ ✅ **已完成**（覆盖前弹确认并显示旧值）

### P6 — 待办

17. ~~Widget 层测试~~ ✅ **已完成**（12 个用例，覆盖热量环/宏量环/卡片/按钮/空态）
18. 自定义食物（记录时手动输入名称与营养，不依赖内置食物库）
19. 食谱「加入今日饮食」（现在只能创建/查看，不能一键把整份食谱记进当天）
20. 数据导出的加密选项（当前备份是明文 JSON）

---

## 4. 构建产物

```
flutter build apk --debug
→ build/app/outputs/flutter-apk/app-debug.apk   (227 MB)

dart analyze lib
→ 52 issues，全部 info 级，0 error / 0 warning
```

首次构建需下载 Gradle 9.5.0（已指向腾讯镜像）与 Android NDK r28c。
