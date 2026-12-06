package com.jk.fitness.widget

import com.jk.fitness.R

import android.content.Context
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * 「快捷喝水记录」小组件 —— 对应原应用
 * `com.jk.fitness.widget.AddWaterProvider`。
 */
class AddWaterProvider : BaseWidgetProvider() {

    override fun layoutId(): Int = R.layout.widget_quick_action

    override fun widgetRoute(): String = "add_water"

    override fun buildViews(ctx: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(ctx.packageName, layoutId())

        val water = WidgetData.dbl(data, "water")
        val plan = WidgetData.dbl(data, "waterPlan", 2000.0)

        views.setImageViewResource(R.id.widget_icon, R.drawable.widget_ic_water)
        views.setTextViewText(R.id.widget_title, "喝水")
        views.setTextViewText(
            R.id.widget_desc,
            "${WidgetData.num(water)} / ${WidgetData.num(plan)} ml"
        )
        views.setTextViewText(R.id.widget_action, "记录喝水")
        return views
    }
}
