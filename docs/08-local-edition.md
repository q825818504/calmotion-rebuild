# 08 · 本地无限制版改造说明

> 本文记录从「1:1 复刻原应用（含账号/会员/付费）」到「**本地无限制版**」的改动边界。

## 1. 目标

| 要求 | 落地方式 |
|---|---|
| 不要账号 | 删除登录页、`UserModel`、token 体系；首次启动即用 |
| 不要会员 | 删除 VIP 卡、会员套餐、`vip_item` 模型与相关文案入口 |
| 不要付费 | 删除充值/支付/订单/发票/积分商城/收货地址整条链路 |
| 不要额度限制 | AI 对话去掉「电量」计费，改无限次；去掉 Premium 升级提示 |
| 本地运行 | 删除网络层与 154 个接口常量；所有数据落 `SharedPreferences` |

## 2. 删除清单（15 个文件）

### 网络层（整体移除）

```
lib/network/result.dart
lib/network/http_manager.dart
lib/network/dio_control.dart
lib/network/abs_dio_control.dart
lib/network/interceptors/header_interceptor.dart
lib/network/interceptors/response_interceptor.dart
lib/network/interceptors/json_pretty_printer.dart
lib/constant/api_path.dart            # 154 个 fitnessApi/* 常量
```

> 接口协议仍完整保留在 `docs/03-api-protocol.md` 与 `docs/analysis/api_endpoints.txt`，
> 供将来接入自有后端时参考。

### 账号与会员

```
lib/bean/User.dart                    # 含 userId / token / phone / vipType / aiBattery
lib/view_model/user_model.dart        # 登录 / 登出 / token 持久化
lib/pages/me/page_phone_login.dart    # 手机号 + 验证码 + 三方登录
```

### 交易与权益

```
lib/bean/vip_item.dart                # 会员套餐
lib/bean/shop_item.dart               # 积分商品
lib/bean/IntegralHistory.dart         # 积分流水
lib/bean/InviteRecord.dart            # 邀请记录
lib/bean/my_address.dart              # 收货地址（商城）
lib/bean/qi_niu_token.dart            # 七牛上传凭证（云端直传）
lib/bean/AINum.dart                   # AI 额度 / 电量
```

## 3. 新增：本地数据层

```
lib/local/json_safe.dart        # 原 network/result.dart 里的 JsonSafe 扩展搬过来
lib/local/local_store.dart      # SharedPreferences 封装，键前缀 local.
lib/local/local_repository.dart # 饮食/运动/饮水/断食/体重/档案 的本地 CRUD
lib/bean/Profile.dart           # 本地档案（唯一"用户"概念，无账号）
lib/view_model/profile_model.dart # 档案状态（替代 UserModel）
```

### 存储结构

| 键 | 内容 |
|---|---|
| `local.profile` | 昵称 / 性别 / 身高 / 体重 / 目标体重 / 热量目标 / 三宏比例 / 饮水目标 |
| `local.diary.<yyyy-MM-dd>` | 当日饮食与运动记录数组 |
| `local.water.<yyyy-MM-dd>` | 当日饮水毫升 |
| `local.fasting.state` | 断食状态、开始时间、计划小时数 |
| `local.fasting.<yyyy-MM-dd>` | 当日完成断食小时 |
| `local.body.records` | 体重/体成分历史 |
| `local.meta.dates` | 有记录的日期索引（用于连续天数统计） |

## 4. 行为变化对照

| 场景 | 云端版（原应用） | 本地无限制版 |
|---|---|---|
| 首次启动 | 手机号/微信/QQ 登录 | 直接进入首页 |
| 每日热量预算 | `getRecommendedCaloriePlan` 接口 | 本地 Mifflin-St Jeor + 活动系数 + 减脂缺口（`Profile.recommendCalorie`） |
| 食物数据 | 70 万条服务端库 | 内置示例库（10 条）+ 从记录中提取的「最近常吃」 |
| AI 对话 | SSE 流式 + 电量计费 | 本地规则回复 + 无限次 |
| AI 拍照识别 | 端侧 ONNX + 服务端分析 | 入口保留，提示本地模型未内置 |
| 断食 | `getFastingState` / `updateFasting` | 本地状态机 + 磁盘持久化 |
| 报告 | `getStatistics` / `getCalorieHeapmap` | 由本地记录聚合（示例数据兜底） |
| 桌面小组件 | 读 FlutterPrefs + 服务端数据 | 读同一份 FlutterPrefs，数据来自本地记录 |
| 换手机 | 账号同步 | 数据不迁移（卸载即清除），需自行导出 |

## 5. 本地版新增的能力（原应用没有或不完整的）

| 能力 | 文件 | 说明 |
|---|---|---|
| 数据备份 / 恢复 | `local/backup_service.dart`、`pages/me/page_backup.dart` | 双通道：导出到应用文档目录 + 整段 JSON 复制到剪贴板；导入支持剪贴板与本机备份文件 |
| 身体数据与体重趋势 | `pages/body/page_body_data.dart` | 当前体重/BMI/目标差/理想体重 + 自绘折线（含目标虚线）+ 体成分 + 历史 |
| 首次引导 3 步 | `pages/guide/page_guide.dart` | 欢迎 → 性别/身高/体重/年龄 → 目标体重与节奏，直接算出推荐热量 |
| 内置食物库 | `assets/data/food_db.json`、`local/food_db.dart` | 154 条常见食物，分类筛选 + 关键字搜索 + 一键落库 |
| AI 分区渲染 | `pages/aiAgent/**` | `text/thought/card/url/action` 五类分区 + 7 种卡片，回复掺入真实本地数据 |

### 备份文件格式

```json
{
  "app": "calmotion",
  "version": 1,
  "exportedAt": "2026-12-06T22:40:00.000",
  "count": 12,
  "data": {
    "profile": "{\"name\":\"我\",\"height\":170,...}",
    "diary.2026-12-06": "[{\"id\":1,\"foodName\":\"米饭(熟)\",...}]",
    "water.2026-12-06": "{\"ml\":900}"
  }
}
```

恢复时会先清空 `local.*` 再逐条写回，属**覆盖式恢复**，因此 UI 上做了二次确认。

## 6. 保留下来的"原样"部分

为了仍然是"复刻"，以下与原应用保持一致：

- 视觉：主色 `#5CB370`、字体、圆角、阴影、热量环几何
- 结构：`bean/constant/l10n/pages/view_model/widget` 分层与文件命名
- 文案：3,450 条真实中文文案中的功能性部分（免责声明、BMI 判定、引导语）
- 原生：7 个桌面小组件 + 2 个 RemoteViewsService，类名与 Manifest 声明一致
- 协议文档：154 个接口仍完整归档，只是运行时不调用

## 6. 后续可选

- 若要恢复联网：`docs/03-api-protocol.md` 已给出完整接口，重建 `network/` 层即可
- 若要账号体系：`Profile` 已是单一档案模型，加一层远端同步即可
- 若要会员：所有付费点已集中在原 `bean/vip_item.dart`，可对照 `docs/04-data-models.md` 恢复
