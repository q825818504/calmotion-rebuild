# 09 · 从零构建手册

面向第一次拿到这个仓库的人。按顺序执行即可，包含国内网络环境的镜像配置与常见报错。

---

## 1. 环境要求

| 组件 | 版本 | 说明 |
|---|---|---|
| Flutter | 3.50.2 (stable) | 更高版本未验证；3.24+ 应该也能跑 |
| Dart | 随 Flutter 附带（3.14.2） | 不需要单独装 |
| JDK | 17 | Gradle 需要 |
| Android SDK | Platform 36 / Build-Tools 36.0.0 | `compileSdk = 36` |
| Git | 任意 | Flutter 的 `update_engine_version.ps1` 依赖它在 PATH |

---

## 2. 国内网络配置（重要）

```bash
# Flutter 与 Dart 包镜像
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

Windows PowerShell：

```powershell
$env:PUB_HOSTED_URL="https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL="https://storage.flutter-io.cn"
```

**Gradle 分发**建议改镜像（首次构建会拉 ~130 MB，官方源在国内常卡死）：

`android/gradle/wrapper/gradle-wrapper.properties`

```properties
# 注意转义是单个反斜杠 + 冒号
distributionUrl=https\://mirrors.cloud.tencent.com/gradle/gradle-9.5.0-all.zip
```

---

## 3. 依赖解析

```bash
flutter pub get
```

已知约束（踩过的坑）：

- `intl` 必须 `^0.20.3` —— 被 `flutter_localizations` 顶死，写 `^0.19.0` 会解析失败
- `flutter_screen_lock ^9.3.0` 不存在，已从依赖中移除
- `fluttertoast` 的 `compileSdk` 停在 33，会让 AGP 9 报 AAR metadata 错误，已移除（改用 `SnackBar`）

---

## 4. Android 工程配置

`android/local.properties`（**不要提交**，已在 `.gitignore`）：

```properties
sdk.dir=C:/androidsdk
```

**路径不要含中文**。如果仓库放在中文目录（如 `D:\AI开发\...`），Gradle/NDK 可能解析失败。两个解法：

1. 建 junction 到纯 ASCII 路径再构建：
   ```
   cmd /c mklink /J C:\calmotionproj "D:\AI开发\食卡卡\04-replica\calmotion"
   cd C:\calmotionproj && flutter build apk --debug
   ```
2. 直接放纯英文路径

---

## 5. 构建与测试

```bash
dart analyze lib test     # 期望 0 error / 0 warning（只有 info 级 lint）
flutter test              # 期望 79 个用例全绿
flutter build apk --debug # 产物 build/app/outputs/flutter-apk/app-debug.apk
```

首次构建还需下载 **Android NDK r28c**（~700 MB），Flutter 会自动处理。

---

## 6. 常见报错

| 报错 | 原因 | 解法 |
|---|---|---|
| `git : The term 'git' is not recognized` + `Unable to determine engine version` | `dart.bat` 内部调用 git，PATH 里没有 | 把 `C:\Program Files\Git\cmd` 加进 PATH |
| `Failed to connect to github.com:443` | 网络抖动 | 重试；`pub get` 用镜像 |
| `Could not read from remote repository` | 推送用 HTTPS 且凭据管理器阻塞 | 改用 SSH：`git remote set-url origin git@github.com:<user>/<repo>.git` |
| `Script compilation errors` in `build.gradle.kts` | 模板缺 Kotlin 插件声明 | `plugins {}` 里加 `id("org.jetbrains.kotlin.android")` |
| `Dependency requires compileSdk 34` | 某插件 AAR 元数据要求更高 compileSdk | 移除该插件，或在根 `build.gradle.kts` 用 `subprojects` 覆盖 |
| `Unresolved reference 'R'` | Kotlin 子包不自动解析父包 R | 每个 widget 文件加 `import com.jk.fitness.R` |
| `The method 'toJson' isn't defined` | 模型缺序列化 | 补 `toJson`（往返测试会抓出来） |
| `const_with_non_constant_argument` | 给 `const` 构造传了运行时值 | 去掉 `const` |
| `DateTime` 的 `const` 构造不存在 | `const DateTime(2020,1,1)` 非法 | 改 `final` |

---

## 7. 工程结构速查

```
lib/
├── bean/          18 个数据模型（全部有 toJson/fromJson，往返有测试）
├── constant/      色板 / 字阶 / 常量
├── l10n/          zh / en / ja / ko
├── local/         本地存储层（Store / Repository / FoodDb / Backup）
├── pages/         页面（hot / food / recipe / ai / aiAgent / abrosia / body / me / guide）
├── small_widget/  桌面小组件 Dart 侧桥
├── view_model/    provider 状态层
└── widget/        通用组件（热量环 / 卡片 / 富文本）

android/app/src/main/
├── kotlin/com/jk/fitness/        MainActivity + widget/（7 Provider + 2 Service）
└── res/
    ├── layout/widget_*.xml       6 个小组件布局
    ├── xml/widget_info_*.xml     7 个 AppWidgetProviderInfo
    ├── values/colors.xml         品牌色 + 小组件语义色
    └── values-night/colors.xml   深色覆盖

test/              79 个用例（仓库 / 序列化往返 / 备份 / 公式 / UI 渲染）
docs/              解构报告 + 协议 + 模型 + 设计系统 + 工具链 + 完成度 + 本文
```

---

## 8. 关键数据的位置

| 内容 | 位置 |
|---|---|
| 档案 | `local.profile` |
| 每日饮食/运动 | `local.diary.<yyyy-MM-dd>` |
| 每日饮水 | `local.water.<yyyy-MM-dd>` |
| 断食状态 | `local.fasting.state` |
| 每日断食时长 | `local.fasting.<yyyy-MM-dd>` |
| 体重体成分 | `local.body.records` |
| 食谱 | `local.recipe.list` |
| 食物收藏 | `local.food.collect` |
| AI 会话 | `local.ai.history` |

都在 `SharedPreferences`（文件名 `FlutterSharedPreferences`），**卸载应用即清除**。备份走 `我的 - 数据备份`，可导出 JSON 到文件或剪贴板。

---

## 9. 验证清单

新环境跑通后，按这个顺序确认功能正常：

1. 首次启动 → 进入 3 步引导 → 填身高体重目标 → 首页显示推荐热量
2. 首页「+」→ 添加食物（搜索「米饭」）→ 热量环变化
3. 长按记录 → 改份量 0.5 → 热量减半
4. 喝水卡「+250ml」→ 进度条与 7 天柱变化
5. 断食页 → 开始断食 → 杀进程重开 → 计时仍在
6. 身体数据 → 记录体重 → 曲线出现
7. 报告 → 周报有柱子 → 月报可横向滚动
8. 我的 → 数据备份 → 导出 → 清除数据 → 恢复
9. 桌面长按 → 添加「今日饮食热量」小组件 → 数值与首页一致
