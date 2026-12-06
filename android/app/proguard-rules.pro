# Release 混淆规则
#
# 本项目是 Flutter + 少量 Kotlin（桌面小组件）。Flutter engine 自身会处理
# Dart 侧符号；Kotlin 侧主要是 AppWidgetProvider / RemoteViewsService，
# 由 Android 系统按类名反射实例化，因此必须保留。

# ── Android 组件（系统按类名反射创建）─────────────────────────
-keep class com.jk.fitness.widget.** { *; }
-keep class com.jk.fitness.MainActivity { *; }
-keep class com.jk.fitness.App { *; }

# ── AppWidget 相关（RemoteViews 通过反射调用 setXxx）──────────
-keepclassmembers class * extends android.appwidget.AppWidgetProvider {
    public *;
}
-keepclassmembers class * extends android.widget.RemoteViewsService {
    public *;
}
-keepclassmembers class * {
    public void set*(...);
}

# ── Flutter 嵌入层 ────────────────────────────────────────────
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# ── JSON / 反射（若后续引入）──────────────────────────────────
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# ── 去掉调试信息，减小体积 ────────────────────────────────────
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
