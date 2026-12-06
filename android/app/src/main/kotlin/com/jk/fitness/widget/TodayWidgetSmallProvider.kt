package com.jk.fitness.widget

import com.jk.fitness.R

import android.content.Context
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * 「今日饮食热量」单格小组件 —— 对应原应用
 * `com.jk.fitness.widget.TodayWidgetSmallProvider`。
 *
 * 展示：剩余可摄入 kcal 大数字 + 摄入进度 + 三宏小字。
 */
class TodayWidgetSmallProvider : BaseWidgetProvider() {

    override fun layoutId(): Int = R.layout.widget_today_small

    override fun widgetRoute(): String = "home"

    override fun buildViews(ctx: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(ctx.packageName, layoutId())

        val budget = WidgetData.dbl(data, "calorieBudget")
        val eaten = WidgetData.dbl(data, "calorieIn")
        val remain = WidgetData.remaining(data)

        views.setTextViewText(
            R.id.widget_value,
            if (remain >= 0) WidgetData.num(remain) else "0"
        )
        views.setTextViewText(
            R.id.widget_value_unit,
            if (remain >= 0) "还可摄入 kcal" else "已超出 ${WidgetData.num(-remain)} kcal"
        )
        views.setTextViewText(
            R.id.widget_sub,
            "预算 ${WidgetData.num(budget)} · 已摄入 ${WidgetData.num(eaten)}"
        )
        views.setProgressBar(
            R.id.widget_progress,
            100,
            WidgetData.percent(eaten, budget),
            false
        )

        val carb = WidgetData.num(WidgetData.dbl(data, "carb"))
        val protein = WidgetData.num(WidgetData.dbl(data, "protein"))
        val fat = WidgetData.num(WidgetData.dbl(data, "fat"))
        views.setTextViewText(R.id.widget_macro, "碳${carb}g  蛋${protein}g  脂${fat}g")

        return views
    }
}
