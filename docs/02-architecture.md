# 02 · 架构还原

原工程是标准 Flutter 单体 App，采用 **provider + ChangeNotifier** 的分层结构，业务与 UI 严格分包。

以下目录树来自 `libapp.so` 中 `package:fitness/**` 的 library URI —— **不是推测，是编译期真实路径**。

> **完整性与节选说明**
>
> 字符串表里 `package:fitness/*` 共 540 条，其中 538 条是完整 `.dart` 路径
> （另 2 条因相邻 Dart 字符串在快照中粘连带尾字符，见
> [`docs/analysis/fitness_libraries.txt`](analysis/fitness_libraries.txt) 的头部说明）。
>
> 下面各节的目录树是**节选**：
>
> | 目录 | 总数 | 本文列出 |
> |---|---:|---|
> | `pages/` | 245 | 约 60（按业务分组，列主要页面） |
> | `widget/` | 116 | 约 35（按用途分类，列代表组件） |
> | `bean/` | 57 | 全部（在 `docs/04` 中逐个说明） |
> | `src/` `utils/` | 34 / 34 | 约 20 |
> | `third/` `view_model/` `network/` `l10n/` `health/` `small_widget/` `constant/` `custom_route/` `extension/` | 10/10/7/5/6/4/4/2/2 | **全部** |
>
> 需要逐条核对时看 [`docs/analysis/fitness_libraries.txt`](analysis/fitness_libraries.txt)。

---

## 1. 顶层结构

```
lib/
├── main.dart                    入口（由 .dart_tool/flutter_build 注册）
├── application.dart             MaterialApp 根 + 全局 Provider 装配
├── bean/                        数据模型（55 个）
├── constant/                    app_colors / constant / global / text_style
├── custom_route/                自定义路由（DatePickedRoute 等）
├── extension/                   jsonUtil / widget_layout_extension
├── health/                      健康平台同步（HealthKit / 华为运动健康）
├── l10n/                        app_localizations (+_zh/_en/_ja/_ko)
├── network/                     Dio 封装
├── pages/                       页面（见下）
├── src/                         自绘图表库（fl_chart 魔改版）
├── third/                       三方能力：支付 / 微信 / QQ / 支付宝
├── utils/                       工具（30+）
├── view_model/                  provider 状态层
├── widget/                      通用组件（70+）
└── small_widget/                Android 桌面小组件的 Dart 桥
```

---

## 2. 网络层

```
network/
├── abs_dio_control.dart         抽象 HTTP 客户端
├── dio_control.dart             Dio 实现
├── http_manager.dart            单例 + 拦截链
├── result.dart                  统一响应 + PageResult + JsonSafe 扩展
└── interceptors/
    ├── header_interceptor.dart      注入 token / 语言 / 地区 / 设备号
    ├── response_interceptor.dart    拆包 / 401 登出 / 空值兜底
    └── json_pretty_printer.dart     debug 日志美化
```

**约定**

- 路径：`Constant.apiNs + <method>`，即 `fitnessApi/getConfig`
- 响应：`{ code, msg, data }`，`code == 200` 为成功
- 错误：`DioException` 统一翻译为中文提示（`网络异常，建议关闭VPN保持网络通畅`）
- SSE：`sse_client.dart` + `sse_parser.dart` + `sse_event.dart` 三件套（AI 流式）

---

## 3. 状态层（`view_model/`）

| 文件 | 职责 |
|---|---|
| `base_view_model.dart` | 基类：`PageStatus`、统一 `runRequest()`、日期游标 |
| `page_state.dart` | `idle/loading/refreshing/success/empty/error` |
| `hot_model.dart` | 首页聚合（当日饮食 / 运动 / 饮水） |
| `config_model.dart` | 服务端配置（版本比对 + 广告开关 + AI 免费次数） |
| `theme_model.dart` | 主题（浅色/深色/跟随系统，`useMaterial3` + `ColorScheme.fromSeed`） |
| `language_model.dart` | 语言 + 地区（地区影响食物库来源） |
| `calorie_unit_model.dart` | 热量单位（kcal / kJ） |
| `food_sport_model.dart` | 食物/运动记录编辑 |
| `model_record_time.dart` | 记录时间选择 |
| `OtherConfigModel.dart` | 其它偏好 |

---

## 4. 页面层（`pages/`）关键子树

### 4.1 主流程

```
page_loading.dart            启动
page_home.dart               主容器（IndexedStack + 底部导航）
guides/                      9 步新手引导
  page_guide1 ~ page_guide9
```

九步引导的真实主题（由文件名还原）：
`guide1`（总览）→ `guide2_height_weight` → `guide3_sport_eat` → `guide4_where`（在哪吃）→ `guide5_target`（目标）→ `guide6_weight_target` → `guide7_recipte`（食谱）→ `guide8_speed`（节奏）→ `guide9_final`

### 4.2 首页 `hot/`

```
frag_hot.dart
column_bar_view.dart                热量柱状
horizon_data_widget.dart            横向数据条
hot_bar_chart.dart                  热力图
food_sport/
  content_food_view.dart            三餐内容
  content_sport_view.dart           运动内容
  food_record/                      记录弹窗族
    add_recod_dialog.dart
    add_water_dialog.dart
    custom_water_dialog.dart
    fast_extra_record_dialog.dart
    food_record_date_bar.dart
    food_record_eat_bar.dart
    sport_recod_dialog.dart
  ai_food/                          AI 拍照识别
    PageAiPhoto.dart
    ai_helper.dart
    ai_result_pop.dart
    ai_stream_exception.dart
    stream_text_layout.dart
    ai_nutrition_result_layout.dart
    ai_food_record_result_layout.dart
    ai_composition_result_layout.dart
  note/                             饮食日记
    page_note_list / page_write_note / page_see_note / page_diary_search
  report/                           报告
    page_report.dart
    monthView/month_report_view.dart
    WeekRangeCalendar.dart
    BadgeDialog.dart
```

### 4.3 AI Agent `aiAgent/`（本应用的核心卖点）

```
api/ai_agent_api.dart
controller/ai_chat_controller.dart
sse/sse_client.dart | sse_parser.dart | sse_event.dart
models/ai_models.dart | ai_result.dart
widgets/
  ai_message_bubble.dart
  ai_composer_bar.dart
  ai_thought_steps.dart            “思考步骤”逐步展开
  ai_typing_dots.dart
  ai_part_registry.dart            结构化内容分区注册表
  ai_part_views.dart
  cards/                           结构化卡片
    body_record_card / fasting_plan_card / food_record_card
    health_analyse_card / sport_record_card / targets_card / url_card
  gemini_diffuse_background.dart   弥散光背景
```

> 结构化卡片 + `part registry` 的设计说明：AI 返回的不是纯文本，而是**可渲染的语义分区**（`text` / `card` / `url` / `thought`），由 `ai_part_registry` 分派给具体 Widget。复刻时保留了同样的分层。

### 4.4 断食 `abrosia/`

```
frag_fasting.dart
eat_period.dart / fasting_actions.dart / fasting_count_time.dart
fasting_home_card.dart / fasting_session.dart / fasting_state.dart
page_fasting_record.dart
```

### 4.5 食谱 `recipe/`

```
FragRecipe.dart
PageRecipeCreateEdit.dart / PageRecipeDetail.dart / PageMyRecipe.dart
PageRecipeRecommend.dart / page_ai_recipe.dart
recipe_create_card / recipe_nutrition_bar / recipe_field_manager
estimated_weight_pop / RecipeListView / RecipeItemView
```

### 4.6 身体 `body/` + 智能秤 `scale/`

```
body/frag_body.dart
body/page_body_list.dart / page_body_hori_data.dart / page_target_weight.dart
body/body_plan_view.dart / BodyPlanViewOrCreate.dart / nutrition_percent_edit.dart

scale/page_bind_scale.dart / page_add_scale.dart / page_device_manager.dart
scale/page_member_manager.dart / page_body_health_report.dart
scale/BodyScaleOneView.dart / unlock_scale_view.dart
```

智能秤走 **BLE**（`BLUETOOTH_SCAN/CONNECT`），支持「一台秤最多 5 个账号绑定」、
`utils/ScaleHelper.dart`、`health/body/body_sync_manager.dart`。

### 4.7 我的 `me/`

```
frag_me.dart
page_profile / page_phone_login / page_account_safe / page_account_destroy
page_vip / page_shop / page_score / PageAiNum
page_invite_friend / page_invite_record
page_my_address / page_address_edit / page_charge_record
page_region_language_setting / page_unit_setting / page_more / page_about
page_help / page_privacy_pwd / page_webview
statistic/hot_map.dart
```

---

## 5. 组件层（`widget/`，70+）

按用途分类：

| 类别 | 组件 |
|---|---|
| 弹窗骨架 | `base_bottom_sheet` / `base_bottom_sheet2` / `base_dialog` / `op_dialog` / `base_bottom_auto_pop` |
| 进度/表盘 | `arc_view` / `bounded_arc_progress_bar` / `RoundedProgressBar` / `CustomProogressIndicator` / `NumberAnimationWidget` |
| 图表 | `PointTextPainer` / `line_grid_view` / `SimpleHeatmap` / `hot_bar_chart` / `RoundedProgressBar` |
| 输入 | `CalorieAndUnitEditView` / `GramAndMlEditView` / `multi_line_input_widget` / `number_input_limit` |
| 选择器 | `custom_segment_control` / `SegmentedControl` / `wheel_view` / `list_choose_one` / `two_slider_new` |
| 图片 | `pic_choose_view` / `pic_choose_gride` / `PicChooseHori` / `apng_player` / `VideoDialog` |
| 语音 | `voice_hold_session` / `voice_level_waveform` |
| 文本 | `styled_text`（支持 `<link1:...>` 内联标签）/ `fix_text` / `brand_text` |
| 其他 | `StickyHeaderDelegate` / `slide_delete_widget` / `bmi_view` / `food_score_view` |

> **`styled_text` 值得注意**：原工程大量文案带 `<link1:提交纠错>`、`<terms:《用户协议》>` 这类内联指令，由 `styled_text` 解析成可点击富文本。复刻时该机制应保留。

---

## 6. 与原生层的通道

```
utils/flutter_native.dart
small_widget/
  record_widget_channel.dart     Dart → Android 小组件刷新
  WidgetCalorie.dart             今日饮食热量
  WidgetFatsing.dart             断食器
  WidgetHotMap.dart              热力图
```

MethodChannel 名称可从 `libapp.so` 字符串取证（`small_widget` 相关 channel 常量）。

---

## 7. 复刻工程的落地映射

| 原工程 | 复刻实现 | 状态 |
|---|---|---|
| `constant/app_colors.dart` | `lib/constant/app_colors.dart` | ✅ 42 个色值全部还原 |
| `constant/text_style.dart` | `lib/constant/text_style.dart` | ✅ |
| `constant/constant.dart` | `lib/constant/constant.dart` | ✅ 域名 / 协议链接 / 单位换算 |
| — | `lib/constant/api_path.dart` | ✅ 154 个接口常量（新增，替代字符串拼接） |
| `network/*` | `lib/network/*` | ✅ Dio + 拦截器 + SSE |
| `view_model/*` | `lib/view_model/*` | ✅ 6 个核心 VM |
| `bean/*` | `lib/bean/User.dart` / `Diary.dart` / `HomeData.dart` | 🟡 核心 3 个（其余待补） |
| `l10n/*` | `lib/l10n/*` | ✅ zh/en/ja/ko |
| `pages/page_home.dart` | `lib/pages/page_home.dart` | ✅ |
| `pages/hot/frag_hot.dart` | `lib/pages/hot/frag_hot.dart` | ✅ |
| `pages/me/frag_me.dart` | `lib/pages/me/frag_me.dart` | ✅ |
| `pages/recipe/FragRecipe.dart` | `lib/pages/recipe/FragRecipe.dart` | ✅ |
| `pages/ai/AITab.dart` | `lib/pages/ai/AITab.dart` | ✅ |
| `pages/abrosia/frag_fasting.dart` | `lib/pages/abrosia/frag_fasting.dart` | ✅ |
| `widget/arc_view.dart` | `lib/widget/calorie_ring.dart` | ✅ |
| 卡片/按钮/空态 | `lib/widget/app_card.dart` | ✅ |
| 桌面小组件（Kotlin） | — | ⬜ 待补 |
| BLE 体脂秤 | — | ⬜ 待补 |
| 三方支付/登录 | — | ⬜ 需自有商户号 |
| 端侧模型（ONNX/语音） | `lib/utils/` 预留 | ⬜ 需模型文件 |
