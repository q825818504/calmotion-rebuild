# 05 · UI 设计系统还原

所有色值均来自 APK 内的原始素材，不是目测。

**取证方法**

1. `assets/flutter_assets/images/svg/*.svg` 是纯文本 SVG，直接读 `fill=` 属性 → 精确色 + 使用频次。
2. `images/3.0x/*.png` 用 Pillow 统计主色 → 品牌渐变与金色。
3. `FontManifest.json` → 字体族与字重映射。

---

## 1. 色板

### 品牌绿（`fill` 频次交叉验证）

> **计数口径**：下表的「SVG × N」是**出现次数**，不是文件数。
> 完整明细（文件数 / 出现次数 / 具体文件名）见
> [`docs/analysis/svg_color_usage.md`](analysis/svg_color_usage.md)。
> 例：`#5CB370` 出现在 11 个 SVG 文件里、共 12 次；`#4F4F4F` 是 10 个文件、14 次。


| 名称 | 值 | 出现次数 / 来源 | 用途 |
|---|---|---:|---|
| `primary` | `#5CB370` | SVG × 12 | 主按钮、选中态、图表主色 |
| `primaryDeep` | `#36AE52` | SVG × 3 | 渐变暗端、强调 |
| `primaryDark` | `#43A047` | SVG × 1 | 深色强调 |
| `primaryLight` | `#A1E6B1` | SVG × 4 | 渐变亮端 |
| `primaryPale` | `#CCF2D5` | SVG × 1 | 浅底块 |
| `primaryWash` | `#E6FBEB` | SVG × 1 | 卡片浅底（热量环轨道） |
| `primarySurface` | `#E6F3E8` | SVG × 1 | 次级浅底 |

### 文本

| 名称 | 值 | 出现次数 |
|---|---|---:|
| `textPrimary` | `#4F4F4F` | SVG × 14 |
| `textSecondary` | `#797979` | SVG × 11 |
| `textHint` | `#A0A0A0` | SVG × 11 |
| `textDisabled` | `#C3C3C3` | SVG × 3 |
| `textTitle` | `#303030` | SVG × 1 |

### 结构与背景

| 名称 | 值 |
|---|---|
| `background` | `#F7F8F7` |
| `surface` | `#FFFFFF` |
| `divider` | `#EEEEEE` |
| `dividerDark` | `#E7E7E7` |

### 语义与业务色

| 名称 | 值 | 说明 |
|---|---|---|
| `success` | `#36AE52` | 达标 |
| `warning` | `#FFC107` | 提示 |
| `error` | `#F44336` | 超标 / 危险 |
| `errorSurface` | `#FFD8D6` | 错误浅底 |
| `info` | `#448AFF` | 信息蓝 |
| `carb` | `#F2C14E` | 碳水（三餐图表的金黄） |
| `protein` | `#6CAAF2` | 蛋白质 |
| `fat` | `#F2966C` | 脂肪 |
| `water` | `#49A6D7` | 饮水 |
| `vipGold` | `#F3C200` | 签到按钮（`sign_btn.png` 主色） |
| `vipGoldLight` | `#FFD328` | 金色高光 |
| `vipCream` | `#FFF1DC` | VIP 卡背景（`vip_bg.png` 主色） |
| `darkSurface` | `#39322F` | 登录页深色（`jk_login_bg.png` 主色） |

### 第三方品牌

`wechat #07C160` / `alipay #1677FF` / `facebook #1877F2` / `googleRed #EA4335` / `instagram #E4405F` / `redBook #FF2442`

### 热力图

6 级阶梯（热量 / 运动热力图）：

```
#EBEDF0  #D4F1D7  #B1E4B4  #86CE97  #5CB370  #36AE52
   0        1        2        3        4        5
```

---

## 2. 字体

`FontManifest.json` 原始内容：

```json
[
  {"family":"MaterialIcons","fonts":[{"asset":"fonts/MaterialIcons-Regular.otf"}]},
  {"family":"LXGW 975 Yuan SC","fonts":[
    {"weight":400,"asset":"assets/fonts/LXGW975YuanSC-400W.ttf"},
    {"weight":500,"asset":"assets/fonts/LXGW975YuanSC-500W.ttf"},
    {"weight":600,"asset":"assets/fonts/LXGW975YuanSC-700W.ttf"},
    {"weight":700,"asset":"assets/fonts/LXGW975YuanSC-700W.ttf"}]},
  {"family":"AlibabaHealth","fonts":[
    {"weight":400,"asset":"assets/fonts/AlibabaHealthFont2.0CN-45R.ttf"},
    {"weight":500,"asset":"assets/fonts/AlibabaHealthFont2.0CN-45R.ttf"},
    {"weight":600,"asset":"assets/fonts/AlibabaHealthFont2.0CN-85B.ttf"},
    {"weight":700,"asset":"assets/fonts/AlibabaHealthFont2.0CN-85B.ttf"}]}
]
```

- 主字体 **霞鹜文楷 975 Yuan SC**（LXGW WenKai 系列，圆润楷体感）
- 辅助字体 **阿里健康体 2.0 CN**（45R 常规 / 85B 粗体）
- 数字建议启用 `FontFeature.tabularFigures()` 保持列对齐

字体 cmap 也是本次解构的关键工具：`AlibabaHealth` 只含 **7,713** 个字形 —— 正好等于应用实际用到的汉字集合，用它做白名单把 Dart 快照里的 UTF-16 中文提取出 3,450 条。

---

## 3. 尺寸与形状

| Token | 值 | 说明 |
|---|---|---|
| 卡片圆角 | `16` | `AppCard` 默认 |
| 底部弹窗圆角 | `20` | 仅顶部圆角 |
| 按钮圆角 | `24`（高 48）/ `23`（高 46） | 全圆角药丸 |
| 输入框圆角 | `12` | 填充式，无边框 |
| 主按钮高度 | 46–48 | `GreenButton` |
| 页面水平内边距 | `14`（卡片）/ `16`（标题） | |
| 卡片内边距 | `14` | |
| 卡片间距 | `12` | |
| 图标尺寸 | 15 / 16 / 20 / 23 / 24 | |
| 阴影 | `#1C2B22 @ 3.5%`，blur 14，y+4 | 极轻，几乎不可见 |

---

## 4. 布局骨架

### 底部导航（5 tab）

```
首页      食谱      AI(抬起)    断食      我的
spa      restaurant_menu  auto_awesome  timelapse  person
```

中间 AI 按钮特殊处理：直径 46 的圆形，**上移 8px**，白描边 2.5px，主色渐变 + 主色投影（alpha 0.35，blur 12）。

### 首页（`frag_hot`）自上而下

1. 日期条：`‹ 今天 ›` + 年月日周 + 右侧「报告 / 分析」两个浅绿小入口
2. 热量卡：`CalorieRing`（208px，270° 弧，起于 135°）+ 四项指标（预算 / 已摄入 / 运动消耗 / 剩余）
3. 营养素卡：三个 `MacroRing`（62px，5px 描边）+ 膳食纤维 / 钠 两条 `NutritionBar`
4. 饮食记录卡：早 / 午 / 晚 / 加餐四行，每行左侧 26px 圆角色块（首字），右侧 + 号添加；有记录时列出食物行（34px 缩略图 + 名称 + 份量 + 热量）
5. 运动记录卡
6. 喝水卡（`cup_big.png` + 进度条 + `+250ml`）

### 热量环几何

```
起始角 = 135°（左下）
总扫角 = 270°
末端圆点 = 描边宽 × 0.42（外白光晕 × 0.24）
轨道色 = primaryWash
渐变 = [primaryLight, primary, primaryDeep]，超预算时切 [fat, error]
中心：说明文字 + 大数字（字号 = 直径 × 0.24）+ 预算/已摄入副行
```

---

## 5. 动效

| 场景 | 参数 |
|---|---|
| 热量环进场 | `TweenAnimationBuilder` 0→progress，900ms，`easeOutCubic` |
| 营养素环 | 700ms，`easeOutCubic` |
| 启动页 Logo | `ScaleTransition` + `easeOutBack` 900ms，文字 900ms 淡入 |
| 页面切换 | 320ms `FadeTransition`（启动 → 首页/登录） |
| 数值滚动 | `NumberAnimationWidget`（原工程有独立实现） |
| 骨架屏 | `MosaicShimmer`（原工程） |

---

## 6. 文案风格

从 3,450 条真实文案归纳出的语气规范：

- **称呼**：用「你」，不用「您」（除法律/声明类文本用「您」）。
- **句尾**：常带「哦」「~」「～」，例如
  - `今天还没有运动记录哦`
  - `系统推荐的每日净摄入热量值，已经为您预留好缺口了哦，照着吃，就能达成您设定的体重目标~`
  - `建议您回忆一下是否漏记了某次进食/断食，并将时间调整到实际发生的时间点哦～`
- **错误兜底**：`网络异常，建议关闭VPN保持网络通畅`（原应用真实提示，多次出现）
- **反常识细节**：原文案里有 `脏食卡卡需要访问您的相机…`、`脏我们会在1-7个工作日内…` —— 说明原工程文案里混入了未清理的字符，复刻时已修正。
- **免责声明**（原文照录见 `docs/analysis/cjk_clean.txt`）：
  - 营养：`免责声明：营养标准和建议基于健康成年人一般膳食参考值，仅供健康管理参考，不作为医疗诊断或治疗依据。…`
  - 食谱：`本食谱及达成效果仅为可能性预测，饮食内容不构成医学建议，实际效果因个人体质、生活习惯等差异而不同。…`
  - BMI：`根据《中国肥胖预防和控制蓝皮书》的体质指数判定标准，BMI <18.5为体重过低（消瘦）；…`
