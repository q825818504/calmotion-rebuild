# 04 · 数据模型还原

字段名全部来自 `libapp.so` 中的 JSON key 字符串（`docs/analysis/cjk_clean.txt` 与
`libapp_strings_ascii.sample.txt` 可复核）。原工程共 **55 个 bean**，此处列出可确认的核心模型。

> 约定：所有数值字段服务端可能下发 `int` / `double` / `String` 三种形态，
> 解析统一走 `JsonSafe` 扩展（`lib/network/result.dart`）做兜底转换。

---

## 证据等级（重要）

| 等级 | 含义 | 范围 |
|---|---|---|
| 🟢 **字段名** | 逐字来自 `libapp.so` 的 JSON key 字符串（见 `docs/analysis/cjk_clean.txt`、`libapp_strings_ascii.sample.txt`） | 本文所有英文小驼峰标识符 |
| 🟡 **字段类型** | 按命名与同类惯例推断（如 `weight` 判为 double），未在二进制中验证 | 所有类型标注 |
| 🟡 **字段归属** | 某个 key 属于哪个类，按命名语义与上下文推断；原应用 55 个 bean 的**边界**未全部确证 | 各模型的字段划分 |
| 🔴 **默认值 / 单位** | 复刻工程自己的设定，不是原应用证据 | 「默认 0.56 / 0.16 / 0.28」「minSdk 24」之类 |

**一个例子**：`carbohydrate` / `carbohydrateGrams` / `carbohydratePlan` / `carbohydrateRate`
这几个 key 都在字符串表里（🟢），但「哪个属于 `HomeData`、哪个属于 `Food`」是我按语义分的（🟡）。
复刻工程 `lib/bean/` 里的 18 个模型就是这么组织的，**结构自洽但不保证与原应用字节级一致**。

---

## 1. 用户 `bean/User.dart`

| 字段 | 类型 | 说明 |
|---|---|---|
| `userId` | int | 主键 |
| `userName` | String | 昵称 |
| `userHead` / `avatarUrl` | String | 头像 |
| `phone` / `userPhoneNumber` | String | 手机号 |
| `email` / `userEmail` | String | 邮箱 |
| `userSex` | int | 0 未知 / 1 男 / 2 女 |
| `userBirth` | String | yyyy-MM-dd |
| `height` | double | cm |
| `weight` | double | kg |
| `targetWeight` | double | 目标体重 |
| `userVipType` | int | 0 普通 / 1 Premium / 2 Premium Plus |
| `userFitnessLevel` | int | 0 新手 ~ 3 高级 |
| `userSportsLevel` | int | 运动水平 |
| `bmi` / `bodyFatRate` / `idealWeight` | double | 体成分 |
| `caloriePlan` | double | 每日推荐摄入 |
| `carbPercent` / `proteinPercent` / `fatPercent` | double | 营养配比（默认 0.56 / 0.16 / 0.28） |
| `region` / `language` | String | 地区 / 语言 |
| `unitType` | int | 0 公制 / 1 英制 |
| `aiLeftTimes` / `aiNV`(AI电池) | int | AI 次数 / 电量 |
| `integral` | int | 积分 |
| `signDays` | int | 连续签到 |
| `userPrivacy` | bool | 是否同意协议 |
| `token` | String | 登录态 |

---

## 2. 首页聚合 `bean/HomeData.dart`

| 字段 | 说明 |
|---|---|
| `calorie` / `caloriePlan` | 每日预算热量 |
| `calorieIn` | 已摄入 |
| `calorieOut` | 运动消耗 |
| `calorieGap` | 剩余（可为负 = 超标） |
| `carbohydrate` / `protein` / `fat` | 已摄入三大营养素（g） |
| `carbohydratePlan` / `proteinPlan` / `fatPlan` | 目标值（g） |
| `water` / `waterIntakePlanDaily` | 饮水 ml / 目标 |
| `foods` | `List<DiaryItem>` 当日饮食 |
| `sport` | `List<DiaryItem>` 当日运动 |
| `fastingState` | 0 未开始 / 1 断食中 / 2 完成 |
| `weight` / `targetWeight` | 体重 |

派生：`remaining` / `over` / `caloriePercent` / `carbPercent` / `proteinPercent` / `fatPercent` /
`byPeriod(int)` / `sumPeriod(int)`。

---

## 3. 饮食记录 `bean/Diary.dart`

`DiaryItem`：

| 字段 | 说明 |
|---|---|
| `id` / `diaryId` / `foodId` | 主键 |
| `foodName` / `foodPic` / `brand` | 展示 |
| `foodPeriodType` | 1 早餐 / 2 午餐 / 3 晚餐 / 4 加餐 |
| `calorie` | 热量 |
| `carbohydrate` / `protein` / `fat` / `fiber` / `sodium` | 营养 |
| `heft` / `heftUnit` | 份数 + 单位（份 / 个 / 碗） |
| `gram` / `weight` | 克数 |
| `eatTime` | HH:mm |
| `sportId` / `sportMinutes` | 运动项 |

`Diary`（按天）：`diaryId` / `diaryDate` / `diaryText` / `diaryImage` / `calorie` / `foods`。

---

## 4. 其余 bean（按文件，字段来自字符串取证）

### 饮食与食物

| 文件 | 关键字段 |
|---|---|
| `food.dart` | `foodId` `foodName` `foodPic` `brand` `foodType` `calorie` `carbohydrate` `protein` `fat` `fiber` `sodium` `foodTagList` `foodSources` |
| `food_heft.dart` | `foodHeftId` `heft` `heftUnit` `gram` |
| `food_select_from.dart` | `food_select_from`（来源：搜索 / 最近 / 收藏 / 自定义 / AI） |
| `food_tag.dart` | `foodTagList` |
| `FoodAtlas.dart` | 食物图鉴 |
| `FoodHeftEstimate.dart` | AI 份量估算结果 |
| `FoodRecipe.dart` | 食谱内嵌食物 |
| `CustomWater.dart` | 自定义杯型（`cup_big` / `cup_bottle` / `cup_guan` / `cup_mark` / `cup_paper` / `cup_tea` 对应图） |
| `drink_type.dart` | 饮品分类 |
| `nutrition_analysis.dart` | `nutritionOk` `nutritionOverWarning` `nutritionPicList` |
| `nutrition_analyse_back.dart` | 营养分析返回 |
| `DietDiary`（`Diary.dart`） | 见上 |

### 运动

| 文件 | 关键字段 |
|---|---|
| `sport.dart` | `sportId` `sportName` `sportPic` `sportMinutes` `calorie` `sportLabels` |

### 断食

| 文件 | 关键字段 |
|---|---|
| `Fasting.dart` | `fastingPlan` `fastingPlanWithPeriod` `fastingStartTime` `fastingStatus` |
| `fasting_record.dart` | `fastingHourTotal` `fastingDayTotal` `fastingPerDayHour` `fastingPerDayMinute` |
| `fasting_report.dart` | `fastingAveragePerDay` `fastingDayLastContent` |
| `fasting_point.dart` | 断食时间点 |

### 身体与设备

| 文件 | 关键字段 |
|---|---|
| `body_data.dart` | `weight` `height` `bmi` `fatRate` `fatMass` `fat_free_mass` `proteinMass` `waterMass` `muscleMass` `boneMass` `visceralFat` `basalMetabolism` `bodyAge` `fattyLiverRisk` |
| `body_plan.dart` | `aimType` `aimValue` `aim_weight_edit` `aim_weight_reset` |
| `body_all_data.dart` | 全量趋势 |
| `body_pic_list.dart` | 身材照片（`body_pic_add` / `page_photo_view`） |
| `body_record_ai.dart` | AI 身体报告 |
| `BodyScaleItem.dart` | 秤测量项 |
| `ScaleBodyReport.dart` | 秤综合报告 |
| `scale_device.dart` / `member_device.dart` | 设备 / 成员绑定 |
| `CutInfo.dart` | 体型信息 |

### AI

| 文件 | 关键字段 |
|---|---|
| `AINum.dart` | AI 剩余次数 / 电量 |
| `AiNutrition.dart` | `aiNutrition` `aiFoodName` `aiEstimate` |
| `AiReportOverview.dart` | `aiSummaryReady` `reportTip` |
| `bean/url_bean.dart` | AI 返回的链接卡（`url_card`） |

### 会员与交易

| 文件 | 关键字段 |
|---|---|
| `vip_item.dart` | `name` `price` `originPrice` `days` `desc` `tag` `productId` |
| `charge_history.dart` | 充值记录 |
| `Points.dart` / `IntegralHistory.dart` | 积分 / 积分流水 |
| `shop_item.dart` | 商城商品 |
| `my_address.dart` | 收货地址 |
| `RequestIntegralOrderItem.dart` | 兑换下单 |
| `pay/alipay_order.dart` / `pay/wecht_order.dart` | 支付下单体 |
| `recharge_from.dart` | 充值来源 |

### 其它

| 文件 | 说明 |
|---|---|
| `config.dart` / `ConfigVersion.dart` | 服务端配置 + 版本比对 |
| `LanguageBean.dart` / `RegionBean.dart` | 语言 / 地区 |
| `HomeData.dart` | 首页聚合 |
| `MeDynamicContent.dart` | “我的”动态内容 |
| `InviteRecord.dart` / `my_invite_info.dart` | 邀请 |
| `sign_data.dart` / `sign_back.dart` | 签到 |
| `point_action.dart` | 积分任务 |
| `qi_niu_token.dart` | 七牛上传凭证 |
| `request_user_field_info.dart` / `user_field_option.dart` | 动态用户字段（引导页按地区/性别动态渲染，`page_user_filed_type`） |
| `RecommendedCaloriePlan.dart` | 推荐热量方案 |
| `total_record.dart` | 累计记录 |
| `ui/ui_hot_cate.dart` | 首页分类 |

---

## 5. 响应示例（从快照中还原的真实片段）

```json
{
  "badgeDesc": "累计饮食达标14天，获得\n「饮食达人」徽章"
}
```
```json
{
  "badgeDesc": "体重管理取得显著成果，获得\n「蜕变之星」徽章"
}
```
```json
{
  "personalityName": "汗水邪教徒",
  "personalityDesc": "你不是在运动，你是在用汗水召唤另一个自己。"
}
```
```json
{
  "summary": "这一周你在健身与饮食管理上都迈出了坚实的步伐！每一次运动的坚持、每一餐健康的饮食选择，都是你对自己最好的投资。身体的改变需要时间，但每一个数据都在记录你的进步。保持节奏，科学饮食，积极运动，好身材正在悄悄向你靠近。你已经比昨天更好了！",
  "reportTip": "当前为示例报告，请持续保持记录以生成统计"
}
```

> `personalityName` 说明 AI 有「人格」体系（`page_ai_persona_settings.dart`），
> 内置多种人格剧本，是可玩性设计的一部分。

---

## 6. 徽章体系

| 徽章 key | 名称 | 条件 |
|---|---|---|
| `DIET_3` | 健康新芽 | 累计饮食达标 3 天 |
| `DIET_7` | 饮食达人(7) | 累计饮食达标 7 天 |
| `DIET_14` | 饮食达人 | 累计饮食达标 14 天 |
| `DIET_21` | 饮食大师 | 累计饮食达标 21 天 |
| `SPORT_3` | 运动新芽 | 累计运动 3 天 |
| `SPORT_7` | 运动达人(7) | 累计运动 7 天 |
| `SPORT_14` | 运动达人 | 累计运动 14 天 |
| `SPORT_21` | 运动大师 | 累计运动 21 天 |
| `WEIGHT_LOSS_1/2/3` | 轻盈进阶 / 蜕变之星 … | 体重管理阶段达成 |

资源：`assets/images/3.0x/badge/DIET_3.png` 等 11 张图 + `personal/` 下 15 个人格化头像
（`calorie_arsonist` `carb_rebel` `data_alchemist` `night_snack_judge` `protein_summoner`
`silent_slimmer` `stability_monster` `sweat_believer` `weight_watcher` `comeback_king`
`early_bird` `goal_chaser` `hexagon_master` `life_trainer` `newbie_survivor`）。
