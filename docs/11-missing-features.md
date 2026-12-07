# 11 · 页面缺口清单（228 → 0）

对比依据：`docs/analysis/fitness_libraries.txt`（538 条 `package:fitness/**` 路径）
中 `pages/` 下的 245 个文件 vs 复刻工程 `lib/pages/` 的 22 个文件。

> **先说明一件事**：228 个「缺失文件」里，很大一部分是**内部 widget / 子组件**
> （如 `column_bar_view.dart`、`content_food_view.dart`），它们在复刻工程里被
> 合并进了父页面，不需要 1:1 建文件。真正需要补的是**功能级**缺失。
>
> 下面按「功能模块」归类，标注优先级与可做性。

---

## 一、优先级 P0（体验断裂，最该先补）

| 功能 | 原工程文件 | 说明 |
|---|---|---|
| ✅ **AI 设置与人设** | `aiAgent/page_ai_setting.dart`、`page_ai_persona_settings.dart` | 供应商配置已在 `page_ai_provider.dart` 实现；还需补「人设选择/自定义提示词」「回复风格」 |
| ✅ **多会话** | `aiAgent/widgets/ai_side_conversation_list.dart`、`ai_app_data_sync.dart` | 现在只有一条线性对话，无法新建/切换会话 |
| ✅ **SSE 流式响应** | `aiAgent/sse/sse_client.dart`、`sse_parser.dart`、`sse_event.dart` | 现在等整段返回；流式能边生成边显示 |
| ✅ **回复操作** | `aiAgent/widgets/ai_answer_actions.dart` | 复制 / 重新生成 / 追问（现只有「重新生成」） |

## 二、优先级 P1（核心功能缺失）

| 功能 | 原工程文件 | 说明 |
|---|---|---|
| ✅ **自定义食物** | `food/page_custom_food_edit.dart`、`page_food_custom_manager.dart`、`common_custom_food.dart` | 现在只能用内置 154 条，不能新建 |
| ✅ **饮食日记** | `hot/note/page_write_note.dart`、`page_note_list.dart`、`page_see_note.dart`、`page_diary_search.dart` | 原工程有带图日记，完全没做 |
| ✅ **营养比例编辑** | `body/nutrition_percent_edit.dart` | `Profile` 有 carbPercent/proteinPercent/fatPercent 字段，但没有编辑入口 |
| ✅ **目标体重 / 目标计划** | `body/page_target_weight.dart`、`BodyPlanViewOrCreate.dart`、`body_plan_view.dart` | `BodyPlan` 模型已存在但无 UI |
| ✅ **断食记录页** | `abrosia/page_fasting_record.dart` | 现在只有周视图，没有历史列表 |
| ✅ **自定义运动** | `sport/page_custom_sport_edit.dart`、`page_sport_custom_manager.dart` | 只有内置 20 种运动 |

## 三、优先级 P2（有价值的增强）

| 功能 | 原工程文件 | 说明 |
|---|---|---|
| ✅ **分享卡片** | `share/page_share.dart`、`share_hot_widget.dart`、`share_body_widget.dart`、`share_food_detail.dart` | 生成可保存/分享的图片 |
| **9 步引导** | `guide/page_guide1~9.dart`、`ThreeStageSlider.dart` | 现在 3 步，原版 9 步（其中 3 步是账号/付费，已剔除 → 实做 6 步） |
| ✅ **月报统计**（近 30 天固定窗口） | `hot/report/month_report_view.dart`、`monthView/*`、`diet_month_view.dart` | 现在只有柱状图 |
| **周历选择** | `hot/report/WeekRangeCalendar.dart`、`ChooseDateDialog.dart` | 报告页只能看固定区间 |
| ✅ **徽章** | `hot/report/BadgeDialog.dart` | 成就徽章 |
| ✅ **身体数据列表** | `body/page_body_list.dart`、`page_body_hori_data.dart`、`page_photo_view.dart` | 现在只有趋势图 + 删除 |
| ✅ **照片记录** | `body/body_pic_add.dart`、`pic_add_icon.dart` | 体型对比照 |
| ✅ **热力图** | `me/statistic/hot_map.dart` | 年视图热力图（桌面小组件里已有） |
| ✅ **关于 / 帮助 / 更多** | `me/page_about.dart`、`page_help.dart`、`page_more.dart`、`page_webview.dart` | 三个静态页 |
| **我的计划** | `me/page_my_plan.dart`、`guide/my_plan_common_view.dart` | 汇总展示 |

## 四、优先级 P3（需硬件或外部条件）

| 功能 | 原工程文件 | 说明 |
|---|---|---|
| ⚠️ **体脂秤**（手动录入模式，未引入 BLE） | `scale/` 全 14 个文件 | 需要 `flutter_blue_plus` + 真实秤；`unlock_scale_view` 还是付费解锁（应剔除） |
| **食物排行 / 公共库存 / 纠错** | `food/page_food_rank.dart`、`page_food_public_stock.dart`、`page_food_fix.dart` | 依赖后端数据 |
| ✅ **AI 拍照识食**（多模态）；语音搜索未做 | `hot/food_sport/ai_food/*`、`audio_search_bar.dart` | 需摄像头 + 语音识别 + 后端视觉模型 |
| **AI 分析页** | `hot/page_ai_analyse.dart`、`me/page_ai_report_center.dart` | 依赖后端报告 |

## 五、明确剔除（账号 / 会员 / 付费）

| 文件 | 原因 |
|---|---|
| `me/page_phone_login.dart`、`page_bind_phone_or_email.dart`、`page_account_safe.dart`、`page_account_destroy.dart` | 账号体系 |
| `me/page_vip.dart`、`PageAiNum.dart`、`page_score.dart`、`page_shop.dart`、`page_charge_record.dart` | 会员 / 积分 / 商店 / 充值 |
| `me/page_invite_friend.dart`、`page_invite_record.dart`、`sign_widget.dart`、`SignStarProgress.dart` | 邀请 / 签到奖励 |
| `me/page_my_address.dart`、`page_address_edit.dart` | 收货地址 |
| `scale/unlock_scale_view.dart` | 付费解锁秤 |
| `hot/Vip12HourWidget.dart`、`hot/ai_bottom_bubble.dart`（含 AI 次数） | 会员专属 |

## 六、基础设施（不影响功能，可视为已等价）

| 原工程 | 复刻工程的等价实现 |
|---|---|
| `page_loading.dart` | `SplashPage` + `LoadingOverlay` |
| `keep_alive_wrapper.dart` | `IndexedStack` + `AutomaticKeepAliveClientMixin` |
| `BottomUpPageRoute.dart` | `showModalBottomSheet` |
| `base/BaseFrag.dart`、`StateNavigatorObserver.dart`、`app_life_observer.dart` | `BaseViewModel` + provider 生命周期 |
| `hot/food_sport/*`（约 20 个渲染组件） | 合并进 `frag_hot.dart` / `page_food_list.dart` |
| `hot/report/*`（约 12 个） | 合并进 `page_report.dart` |

---

## 七、执行计划

| 批次 | 内容 | 状态 |
|---|---|---|
| **第 1 批** | AI 设置 / 人设 / 多会话 / SSE 流式 / 回复操作 | ✅ 完成 |
| 第 2 批 | 自定义食物、自定义运动、断食记录页 | ✅ 完成 |
| 第 3 批 | 饮食日记（含图）、营养比例编辑、目标体重与计划 | ✅ 完成 |
| 第 4 批 | 分享卡片、月报统计、徽章、热力图、身体列表、关于帮助 | ✅ 完成（引导维持 3 步） |
| 第 5 批 | 拍照识食（多模态）、体脂秤（手动录入） | ✅ 完成 |
| 第 6 批 | 体脂秤真 BLE 联动、语音搜索 | 条件受限（需硬件/语音栈） |

> 剔除项（账号/会员/付费）共 20 个文件，不做 —— 这是你在第 3 轮明确要求的
> 「所有需要账号的、会员的、付费的，全部剔除」。
