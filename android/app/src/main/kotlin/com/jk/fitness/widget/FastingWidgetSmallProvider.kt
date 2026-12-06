package com.jk.fitness.widget

import com.jk.fitness.R

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * 「断食器」小组件 —— 对应原应用
 * `com.jk.fitness.widget.FastingWidgetSmallProvider`。
 *
 * 断食进行中需要秒/分级别的重绘，而 AppWidgetProvider 的
 * `updatePeriodMillis` 最小粒度是 30 分钟，因此这里用 AlarmManager
 * 每 60 秒投递一次 ACTION_TICK 广播，驱动重绘。
 */
class FastingWidgetSmallProvider : BaseWidgetProvider() {

    override fun layoutId(): Int = R.layout.widget_fasting_small

    override fun widgetRoute(): String = "fasting"

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        scheduleTick(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelTick(context)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        scheduleTick(context)
    }

    override fun buildViews(ctx: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(ctx.packageName, layoutId())

        val state = WidgetData.int(data, "fastingState")
        val planHours = WidgetData.int(data, "fastingPlanHours", 16)
        val elapsed = WidgetData.fastingElapsedSeconds(data)

        when (state) {
            1 -> {
                views.setTextViewText(R.id.widget_state, "断食中")
                views.setTextViewText(R.id.widget_time, WidgetData.hhmmss(elapsed))
                views.setTextViewText(R.id.widget_plan, "目标 $planHours:${24 - planHours}")
                val totalSec = planHours * 3600L
                val p = if (totalSec <= 0) 0 else (elapsed * 100L / totalSec).toInt()
                views.setProgressBar(R.id.widget_progress, 100, p.coerceIn(0, 100), false)
            }
            2 -> {
                views.setTextViewText(R.id.widget_state, "已完成")
                views.setTextViewText(R.id.widget_time, WidgetData.hhmm(elapsed.coerceAtLeast(0)))
                views.setTextViewText(R.id.widget_plan, "今天已完成 $planHours 小时")
                views.setProgressBar(R.id.widget_progress, 100, 100, false)
            }
            else -> {
                views.setTextViewText(R.id.widget_state, "未开始")
                views.setTextViewText(R.id.widget_time, "$planHours:${24 - planHours}")
                views.setTextViewText(R.id.widget_plan, "点击开始断食")
                views.setProgressBar(R.id.widget_progress, 100, 0, false)
            }
        }
        return views
    }

    private fun scheduleTick(ctx: Context) {
        try {
            val mgr = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = tickIntent(ctx)
            mgr.setRepeating(
                AlarmManager.ELAPSED_REALTIME,
                SystemClock.elapsedRealtime() + 60_000L,
                60_000L,
                pi
            )
        } catch (t: Throwable) {
            // 部分 ROM 限制精确闹钟，失败时仅依赖手动/系统刷新
        }
    }

    private fun cancelTick(ctx: Context) {
        try {
            val mgr = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            mgr.cancel(tickIntent(ctx))
        } catch (t: Throwable) {
            // ignore
        }
    }

    private fun tickIntent(ctx: Context): PendingIntent {
        val intent = Intent(ctx, FastingWidgetSmallProvider::class.java).apply {
            action = ACTION_TICK
        }
        return PendingIntent.getBroadcast(
            ctx,
            1001,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}
