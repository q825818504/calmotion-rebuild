package com.jk.fitness

import android.content.Intent
import android.net.Uri
import com.jk.fitness.widget.BaseWidgetProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * 对应原应用 `com.jk.fitness.MainActivity`
 * （原 class 声明：extends io.flutter.embedding.android.FlutterFragmentActivity）。
 *
 * 除 Flutter 容器职责外，本类还承担两条通道：
 * 1. `com.jk.fitness/widget` —— Dart 触发小组件刷新 / 接收小组件点击路由
 * 2. `calmotion://widget/<route>` —— 桌面小组件点击后把目标路由回传给 Dart
 */
class MainActivity : FlutterFragmentActivity() {

    private var channel: MethodChannel? = null
    private var pendingRoute: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "refreshWidgets" -> {
                    try {
                        BaseWidgetProvider.refreshAll(this)
                        result.success(true)
                    } catch (t: Throwable) {
                        result.error("REFRESH_FAILED", t.message, null)
                    }
                }
                "getInitialRoute" -> result.success(pendingRoute ?: parseRoute(intent))
                "consumeInitialRoute" -> {
                    val r = pendingRoute
                    pendingRoute = null
                    result.success(r)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val route = parseRoute(intent)
        if (route != null) {
            pendingRoute = route
            channel?.invokeMethod("openRoute", route)
        }
    }

    /** calmotion://widget/<route> -> "<route>" */
    private fun parseRoute(intent: Intent?): String? {
        val uri: Uri = intent?.data ?: return null
        if (uri.scheme != "calmotion" || uri.host != "widget") return null
        return uri.lastPathSegment
    }

    companion object {
        const val CHANNEL = "com.jk.fitness/widget"
    }
}
