# SVG 色值使用频次

> 来源：`assets/flutter_assets/images/svg/`（原样复制到本仓库 `assets/images/svg/`）
> 方法：逐个 SVG 读 `fill=` / `stroke=` 里的 6 位十六进制色值，按「出现在多少个文件里」计数。
> 作用：`docs/05` 里「主色 `#5CB370` 来自 12 个 SVG 交叉验证」这句话的原始依据。

共扫描 **56** 个 SVG。

## 按出现文件数排序

| 色值 | 文件数 | 出现次数 | 出现在哪些文件 |
|---|---:|---:|---|
| `#5CB370` | 11 | 12 | ai_photo.svg, clock.svg, eat_breakfast.svg, eat_dinner.svg, eat_launch.svg, eat_snack.svg… |
| `#4F4F4F` | 10 | 14 | assessment.svg, body.svg, clock_forward.svg, earth.svg, fire.svg, goal.svg… |
| `#A0A0A0` | 8 | 11 | account.svg, bxs_hot.svg, copy.svg, icon_save_pic.svg, icon_share.svg, like.svg… |
| `#797979` | 6 | 11 | ai_report.svg, arrow_left_right.svg, icon_close.svg, icon_more_vert.svg, stream_light.svg, weight.svg |
| `#EEEEEE` | 4 | 4 | icon_close.svg, icon_more_vert.svg, icon_save_pic.svg, icon_share.svg |
| `#C3C3C3` | 3 | 3 | check_gou.svg, icon_arrow_down.svg, icon_warn.svg |
| `#36AE52` | 3 | 3 | icon_add.svg, icon_copy.svg, pie.svg |
| `#A1E6B1` | 2 | 4 | ai_photo.svg, date.svg |
| `#6CAAF2` | 2 | 2 | sport.svg, sync_health.svg |
| `#49A6D7` | 1 | 1 | add_water_custom.svg |
| `#86CE97` | 1 | 1 | ai_photo.svg |
| `#CCF2D5` | 1 | 1 | diet_in.svg |
| `#1877F2` | 1 | 1 | facebook.svg |
| `#43A047` | 1 | 1 | google.svg |
| `#FFC107` | 1 | 1 | google.svg |
| `#F44336` | 1 | 1 | google.svg |
| `#448AFF` | 1 | 1 | google.svg |
| `#303030` | 1 | 1 | hori.svg |
| `#E7E7E7` | 1 | 1 | icon_scale.svg |
| `#D4F1D7` | 1 | 1 | scaning.svg |
| `#E6F3E8` | 1 | 1 | scaning.svg |
| `#B1E4B4` | 1 | 1 | scaning.svg |
| `#FFD8D6` | 1 | 1 | vip_again_bg.svg |
| `#E6FBEB` | 1 | 1 | vip_again_bg.svg |

> **两列口径不同**：
> - 「文件数」= 有多少个 SVG 用到它（判断是否为全局 Token 更可靠）
> - 「出现次数」= 所有 SVG 里总共画了多少次（会被插画的局部用色拉高）
>
> `docs/05` 里写作「SVG × 12」指的是**出现次数**；按文件数是 11 个。
> 两者都说明 `#5CB370` 是全应用使用最广的颜色。