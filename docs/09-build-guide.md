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

## 5.1 Release 构建（可分发包）

已配置好签名、R8 混淆与资源裁剪。**keystore 不入库**：`android/key.properties`
与 `android/app/*.jks` 都在 `.gitignore` 里；本地没有时构建脚本自动回退 debug 签名，
因此别人 clone 后也能跑通 `--release`。

生成自己的 keystore：

```bash
keytool -genkeypair -v -keystore calmotion-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias calmotion
```

`android/key.properties`：

```properties
storePassword=你的密码
keyPassword=你的密码
keyAlias=calmotion
storeFile=calmotion-release.jks
```

构建：

```bash
flutter build apk --release --split-per-abi
```

实测产物体积：

| 文件 | 体积 |
|---|---|
| `app-arm64-v8a-release.apk` | 63.6 MB |
| `app-armeabi-v7a-release.apk` | 61.5 MB |
| `app-x86_64-release.apk` | 64.9 MB |
| `app-debug.apk`（对照） | 227.2 MB |

体积主要来自 53 MB 静态资源（图片/字体/lottie/mp4），代码与 so 已裁到很小。

三个注意点：

1. `--split-per-abi` 会把 versionCode 变成 `1000 × ABI + 294`（arm64 为 2294）。
   需要保持 294 就加 `-P force-version-code-ignoring-abi=true`，或不分包。
2. AGP 9 的 `lintVitalAnalyzeRelease` 在本工程依赖组合下会内部崩溃
   （`LintDriver$Companion.handleDetectorError`，与代码无关），已在
   `build.gradle.kts` 用 `lint { checkReleaseBuilds = false }` 跳过；
   静态检查由 `dart analyze` 覆盖。
3. release 开启 R8 混淆，桌面小组件类（`AppWidgetProvider` /
   `RemoteViewsService`）由系统按类名反射创建，已在
   `proguard-rules.pro` 中 `-keep`，**不要在裁剪规则里删掉这些行**。

签名验证：

```bash
apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

### 打 tag 与发布 Release

仓库已有 `v1.0.0` 标签（annotated，指向 release 配置完成的那个提交）：

```bash
git tag -a v1.0.0 -m "v1.0.0 — 本地无限制版"
git push origin v1.0.0
```

在 GitHub 上创建 Release 页面（附 changelog 与构建说明即可）：

```bash
gh release create v1.0.0 --title "v1.0.0 本地无限制版" --notes-file CHANGELOG.md
```

> **关于是否附带 APK**：本仓库的 APK 内含原应用的品牌资源
> （`fitness_logo_round.png`、`LXGW975YuanSC` / `AlibabaHealth` 字体、
> 各类插画），公开分发存在版权风险。建议 Release **只发布源码与文档**，
> 需要安装包的人按本文自行构建。若确认已获得授权或已替换全部品牌资源，
> 再附 `app-*-release.apk`。

---

## 5.2 CI 的触发规则

```yaml
on:
  push:        { branches: [master, main], paths-ignore: ['**.md', 'docs/**'] }
  pull_request:{ branches: [master, main], paths-ignore: ['**.md', 'docs/**'] }
  workflow_dispatch:
```

- **纯文档改动不触发** —— 完整构建要 8~12 分钟（含 release 三个 ABI），
  只改 Markdown 时不必等这么久。`.github/**` 不在忽略列表里，
  所以改 workflow 本身仍会触发。
- **release 分包构建只在 `push` / 手动触发时跑** —— PR 阶段
  `analyze + test + debug build` 通过即可，release 留到合并后验证。
- 实测：连续推送会让免费 runner 排队，单个 run 从 3 分钟涨到 12 分钟以上，
  曾出现两个 run 同时 `in_progress` 超过 30 分钟（最终都 success）。
  改动攒一起再推，比逐个提交快得多。

---

## 6. 常见报错

| 报错 | 原因 | 解法 |
|---|---|---|
| `git : The term 'git' is not recognized` + `Unable to determine engine version` | `dart.bat` 内部调用 git，PATH 里没有 | 把 `C:\Program Files\Git\cmd` 加进 PATH |
| `Failed to connect to github.com:443` | 网络抖动 | 重试；`pub get` 用镜像 |
| `Could not read from remote repository` | 推送用 HTTPS 且凭据管理器阻塞 | 改用 SSH：`git remote set-url origin git@github.com:<user>/<repo>.git` |
| `Script compilation errors` in `build.gradle.kts` | 模板缺 Kotlin 插件声明 | `plugins {}` 里加 `id("org.jetbrains.kotlin.android")` |
| `Dependency requires compileSdk 34` | 某插件 AAR 元数据要求更高 compileSdk | 移除该插件，或在根 `build.gradle.kts` 用 `subprojects` 覆盖 |
| `Build debug APK` 在 CI 失败但无 Java 异常 | Gradle 堆设为 8G，GitHub runner 只有 7G，被 OOM kill | `android/gradle.properties` 降到 `-Xmx4G -XX:MaxMetaspaceSize=1G` |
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
