# 01 · APK 解构报告

目标：`base.apk`（128,559,897 bytes）
包名：`com.jk.fitness`　版本：`4.0.2 (294)`　minSdk 24 / targetSdk 36 / compileSdk 36

---

## 1. 包结构总览

| 分区 | 大小 | 说明 |
|---|---:|---|
| `lib/x86_64/` | 60.3 MB | 含 `libapp.so`、`libflutter.so`、`libonnxruntime.so`、`libsherpa-onnx-c-api.so` |
| `lib/arm64-v8a/` | 59.8 MB | 主发布架构 |
| `lib/armeabi-v7a/` | 45.5 MB | 32 位兼容 |
| `assets/flutter_assets/` | 55.7 MB | 376 个资源（图片 / 字体 / lottie / svg / mp4 / shader） |
| `classes*.dex` | 30.5 MB | 5 个 dex，共 30,973 个类 |

**关键技术判定**：这是一个 **Flutter AOT 应用** —— 全部业务逻辑在 `libapp.so`（Dart 3.13.4 snapshot），Java/Kotlin 层只是壳。

```
lib/arm64-v8a/libapp.so          15,008,648   Dart AOT 快照（业务代码 100%）
lib/arm64-v8a/libflutter.so      11,747,864   Flutter 引擎
lib/arm64-v8a/libonnxruntime.so  21,684,872   端侧推理（食物识别 / 营养估算）
lib/arm64-v8a/libsherpa-onnx-*.so             语音识别（sense_voice 模型）
lib/arm64-v8a/libmmkv.so                      KV 存储
lib/arm64-v8a/libBugly_Native.so              崩溃上报（腾讯 Bugly）
lib/arm64-v8a/libpangle*.so / libttmplayer_lite.so   字节 Pangle 广告 SDK
lib/arm64-v8a/libylpacker.so / libtobEmbedEncrypt.so  加固 / 加密
```

---

## 2. 原生层（DEX）

5 个 dex 共 **30,973 个类**，其中 `com.jk.fitness` 自有类仅 **25 个**，证明是纯 Flutter 壳。

> 溯源：`tools/decompile/05_dex_classes.py` → `docs/analysis/dex_own_classes.txt`

```
Lcom/jk/fitness/App;                          <- android.app.Application
Lcom/jk/fitness/MainActivity;                 <- io.flutter.embedding.android.FlutterFragmentActivity
Lcom/jk/fitness/PrivacyProxyResolver;
Lcom/jk/fitness/R;  R$color/R$dimen/R$drawable/R$id/R$layout/R$mipmap/R$string/R$style/R$xml
Lcom/jk/fitness/a;                            <- 混淆后辅助类
Lcom/jk/fitness/widget/BaseWidgetProvider;    <- android.appwidget.AppWidgetProvider
Lcom/jk/fitness/widget/TodayWidgetSmallProvider;   今日饮食热量
Lcom/jk/fitness/widget/TodayWidgetMediumProvider;  今日饮食分析
Lcom/jk/fitness/widget/AddCalorieProvider;         快捷饮食记录
Lcom/jk/fitness/widget/CalorieMapProvider;         热量热力图
Lcom/jk/fitness/widget/CalorieMapService;          RemoteViewsService
Lcom/jk/fitness/widget/SportMapProvider;           运动热力图
Lcom/jk/fitness/widget/SportMapService;            RemoteViewsService
Lcom/jk/fitness/widget/FastingWidgetSmallProvider; 断食器
Lcom/jk/fitness/widget/AddWaterProvider;           快捷喝水记录
```

### 桌面小组件（Android AppWidget）
7 个 Provider + 2 个 RemoteViewsService，即原应用的桌面能力：

| label | Provider | 类型 |
|---|---|---|
| 今日饮食热量 | `TodayWidgetSmallProvider` | 单格 |
| 今日饮食分析 | `TodayWidgetMediumProvider` | 中格 |
| 快捷饮食记录 | `AddCalorieProvider` | 点击直达 |
| 热量热力图 | `CalorieMapProvider` + `CalorieMapService` | 集合视图 |
| 运动热力图 | `SportMapProvider` + `SportMapService` | 集合视图 |
| 断食器 | `FastingWidgetSmallProvider` | 单格 |
| 快捷喝水记录 | `AddWaterProvider` | 点击直达 |

### 权限画像（核心）

```
INTERNET, ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE
CAMERA, RECORD_AUDIO                       <- AI 拍照识别 + 语音输入
READ_MEDIA_IMAGES, READ_MEDIA_VIDEO
BLUETOOTH_SCAN / CONNECT / ADVERTISE       <- 智能体脂秤
ACCESS_FINE_LOCATION (maxSdk 30)           <- 旧版蓝牙扫描
USE_BIOMETRIC, USE_FINGERPRINT             <- 应用锁
READ_PHONE_STATE
```

### 第三方接入（Manifest 证据）

| SDK | 证据 |
|---|---|
| 微信开放平台 | `com.jk.fitness.wxapi.WXEntryActivity` / `WXPayEntryActivity`，scheme `tencent102054573` |
| 支付宝 | `alipay_kit` 插件 |
| QQ 互联 | `qq_conn/102054573`、`TencentApi` |
| Facebook | `com.facebook.FacebookActivity`、`cct.com.jk.fitness` |
| 字节 Pangle 广告 | `com.bytedance.msdk.api.activity.TTDelegateActivity`、`com.byazt.*` 多进程 provider |
| Firebase | `FlutterFirebaseCoreRegistrar` |
| 图片选择/裁剪 | `io.flutter.plugins.imagepicker.ImagePickerFileProvider` |

---

## 3. Dart 层（`libapp.so`）

### 3.1 ELF 结构

```
.rodata   off=0x0002c0 size=5,856,256    <- _kDartSnapshotData（isolate 快照）
.text     off=0x5a0000 size=9,078,720    <- _kDartSnapshotText（指令段）
.dynsym   3 个导出符号：_kDartSnapshotText / _kDartSnapshotData / _kDartSnapshotBuildId
```

### 3.2 快照指纹

```
Dart version   : 3.13.4 (stable) (Tue Sep 15 01:01:15 2026 -0700) on "android_arm64"
snapshot hash  : 0451907c2eaa8467e848c0067bfe8ed4
build flags    : product no-asan no-msan no-tsan no-shared_data no-code_comments
                 no-dwarf_stack_traces arm64 android compressed-pointers
engine id      : af7e796e161ae0bb1ff0758c71a7105418bd9ded
                 8df24be66531469e576a806749a0202ae26b8d08
```

对应 **Flutter 3.50.x 时代**（`compressed-pointers` 已启用）。

### 3.3 源码构建路径泄露

```
file:///Users/xulinggang/AndroidStudioProjects/self/fitness_cnAndroid/fitness/
.dart_tool/flutter_build/dart_plugin_registrant.dart
```

→ 开发者工作机为 macOS，工程目录名为 `fitness`，Dart 包名 `fitness`。

### 3.4 字符串取证

| 提取方式 | 数量 |
|---|---:|
| ASCII 可打印 run（≥4） | 71,671 |
| `package:*` library URI | 1,891（去重后自有 540 条） |
| UTF-16LE 中文（字体 cmap 白名单过滤后） | 3,450 条独立文案 |
| URL / 域名 | 63 |
| `fitnessApi/*` 接口 | **154** |

> 溯源：上表每一行分别对应 `tools/decompile/` 下的脚本 ——
> `03_strings_and_urls.py`（ASCII 串）、`08_dart_packages.py`（library URI 与包名）、
> `10_cjk_strings.py`（中文）、`04_api_endpoints.py`（接口）。
> 原始输出在 `docs/analysis/`，对照表见 `docs/analysis/README.md`。

中文提取难点：Dart 快照里 two-byte string **无分隔符紧密排列**，直接扫描会跨边界粘连。解决办法是**用 `AlibabaHealthFont2.0CN` 的 cmap 字符集做白名单**（该字体只含应用实际用到的 7,713 字），把命中率从随机噪声级的 33% 降到可用水平。

### 3.5 域名与端点

```
生产网关   https://api.calheal.com/
文档站     https://doc.calheal.com/{locale}/search?q=userAgreement|privacy|vipAgreement
内容站     https://wp.calheal.com/?p=481|486|637
主站       https://www.calheal.com/
          https://www.calheal.com/universal_link/fitness/wechat/     <- 微信 Universal Link
          https://www.calheal.com/qq_conn/102054573/                  <- QQ 互联回调
CDN(七牛)  https://https7ny.calheal.com/
语音模型   https://https7ny.calheal.com/sense_voice.zip               <- 内含 model.int8.onnx + tokens.txt
客服邮箱   support@calheal.com
备案       https://beian.miit.gov.cn/#/home
```

### 3.6 依赖体系

`libapp.so` 中出现的 Dart 包共 **125 个**（溯源：`tools/decompile/08_dart_packages.py`），核心直接依赖：

```
provider           状态管理
dio / http         网络
shared_preferences / sqflite   存储
flutter_svg / cached_network_image / lottie / photo_view / flutter_markdown_plus
pull_to_refresh / flutter_slidable / modal_bottom_sheet / dropdown_button2
expandable_text / flutter_switch / simple_heatmap_calendar / dotted_border
fluttertoast / flutter_spinkit / flutter_easyloading / flutter_datetime_picker_plus
flutter_screen_lock / showcaseview             应用锁 / 新手引导
camera / image_picker / image_cropper / image_gallery_saver_plus
video_player / webview_flutter / record        视频 / H5 / 录音
local_auth / permission_handler                生物识别 / 权限
qiniu_flutter_sdk                             对象存储直传
wechat_kit / tencent_kit / alipay_kit          三方登录支付
flutter_bugly                                  崩溃上报
flutter_unionad                                广告聚合
sherpa_onnx                                    离线语音识别
phone_one_click_login                          号码一键登录
```

> 完整清单见 `docs/analysis/dart_packages.json`。

---

## 4. 后端接口命名空间

业务接口统一走 `fitnessApi/<method>` 网关路由（154 条，完整清单见 `docs/analysis/api_endpoints.txt` 与 `docs/03-api-protocol.md`；溯源：`tools/decompile/04_api_endpoints.py`）。

---

## 5. 复原出的产品形态

从 library 路径（540 条）+ 文案（3,450 条）+ 资源（376 个）可确定的产品骨架：

```
pages/
├── page_loading / page_home                   启动 / 主容器（5 tab）
├── hot/            首页：热量表盘 / 三餐 / 运动 / 饮水 / 热力图 / 日记
│   ├── food_sport/ai_food/    AI 拍照识别、营养估算、流式结果
│   ├── note/                  饮食日记（写作 / 搜索 / 查看）
│   └── report/                周报 / 月报 / 徽章
├── ai/             AI Tab（热区）
├── aiAgent/        重磅：AI 对话 Agent
│   ├── sse/                   SSE 流式解析
│   ├── widgets/cards/         结构化卡片（身体 / 断食 / 饮食 / 运动 / 目标 / 链接）
│   └── controller/            会话控制器
├── abrosia/        断食：16:8 / 18:6 / 20:4 / 24:0、断食报告
├── recipe/         食谱：推荐 / 我的 / AI 定制 / 详情 / 食材
├── body/           身体：体重 / 围度 / 体脂 / 照片 / 计划
├── scale/          智能秤：绑定 / 成员 / 测量 / 报告
├── me/             我的：资料 / VIP / 积分商城 / 邀请 / 地址 / 账号安全 / 注销
├── guide/          9 步新手引导（身高体重 / 目标 / 食谱 / 节奏）
└── share/          分享海报（食物 / 热力图 / 秤报告 / 身体）
```

**核心 AI 能力**（从接口名可判定）：
- `aiFoodPhoto` / `aiFoodPhotoStream` —— 拍照识别食物
- `aiFoodHeftEstimate` —— 份量估算
- `aiCompositionAnalysisStream` —— 成分分析（流式）
- `aiHealthAnalysisStream` / `aiHealthSummaryStream` —— 健康分析 / 总结（流式）
- `aiIngredientList(Stream)` —— 配料表识别
- `AI 电量`计费模型 + Premium 会员额度
