package com.jk.fitness.widget

import com.jk.fitness.R

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

/**
 * 小组件基类 —— 对应原应用 `com.jk.fitness.widget.BaseWidgetProvider`。
 *
 * 职责：
 * 1. 统一处理 onUpdate / onReceive
 * 2. 提供「点击打开 App 指定路由」的 PendingIntent
 * 3. 提供刷新入口，供 Dart / 其他组件触发
 * 4. 处理断食计时所需的周期性重绘
 */
abstract class BaseWidgetProvider : AppWidgetProvider() {

    /** 子类实现：构建 RemoteViews */
    abstract fun buildViews(ctx: Context, data: org.json.JSONObject): RemoteViews

    /** 子类实现：布局资源 id */
    abstract fun layoutId(): Int

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val data = WidgetData.raw(context)
        appWidgetIds.forEach { id ->
            try {
                val views = buildViews(context, data)
                bindClick(context, views)
                appWidgetManager.updateAppWidget(id, views)
            } catch (t: Throwable) {
                // 单个小组件失败不影响其它实例
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_REFRESH -> refreshAll(context)
            ACTION_TICK -> refreshAll(context)
        }
    }

    /** 点击整块区域 -> 打开 App */
    protected fun bindClick(ctx: Context, views: RemoteViews, route: String? = null) {
        val intent = Intent(ctx, Class.forName("$PKG.MainActivity")).apply {
            action = Intent.ACTION_VIEW
            data = Uri.parse("calmotion://widget/${route ?: widgetRoute()}")
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        views.setOnClickPendingIntent(R.id.widget_root, PendingIntent.getActivity(ctx, 0, intent, flags))
    }

    /** 子类可覆盖：点击进入的路由名 */
    open fun widgetRoute(): String = "home"

    companion object {
        const val PKG = "com.jk.fitness"
        const val ACTION_REFRESH = "com.jk.fitness.widget.REFRESH"
        const val ACTION_TICK = "com.jk.fitness.widget.TICK"

        /** 刷新全部已放置的小组件 */
        fun refreshAll(ctx: Context) {
            listOf(
                TodayWidgetSmallProvider::class.java,
                TodayWidgetMediumProvider::class.java,
                AddCalorieProvider::class.java,
                AddWaterProvider::class.java,
                FastingWidgetSmallProvider::class.java,
                CalorieMapProvider::class.java,
                SportMapProvider::class.java
            ).forEach { cls ->
                try {
                    val mgr = AppWidgetManager.getInstance(ctx)
                    val ids = mgr.getAppWidgetIds(ComponentName(ctx, cls))
                    if (ids != null && ids.isNotEmpty()) {
                        val intent = Intent(ctx, cls).apply { action = ACTION_REFRESH }
                        ctx.sendBroadcast(intent)
                    }
                } catch (t: Throwable) {
                    // ignore
                }
            }
        }
    }
}
