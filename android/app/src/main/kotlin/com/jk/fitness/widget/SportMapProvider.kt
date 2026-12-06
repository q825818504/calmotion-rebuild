package com.jk.fitness.widget

import com.jk.fitness.R

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * 「运动热力图」小组件 —— 对应原应用
 * `com.jk.fitness.widget.SportMapProvider` + `SportMapService`。
 */
class SportMapProvider : BaseWidgetProvider() {

    override fun layoutId(): Int = R.layout.widget_heatmap

    override fun widgetRoute(): String = "hotmap"

    override fun buildViews(ctx: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(ctx.packageName, layoutId())
        views.setTextViewText(R.id.widget_title, "运动热力图")

        val intent = Intent(ctx, SportMapService::class.java).apply {
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0)
        }
        views.setRemoteAdapter(R.id.widget_grid, intent)
        views.setEmptyView(R.id.widget_grid, R.id.widget_empty)
        return views
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        appWidgetIds.forEach { id ->
            appWidgetManager.notifyAppWidgetViewDataChanged(id, R.id.widget_grid)
        }
    }
}
