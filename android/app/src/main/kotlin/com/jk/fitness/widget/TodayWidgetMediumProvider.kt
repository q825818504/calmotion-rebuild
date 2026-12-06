package com.jk.fitness.widget

import com.jk.fitness.R

import android.content.Context
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * 「今日饮食分析」中格小组件 —— 对应原应用
 * `com.jk.fitness.widget.TodayWidgetMediumProvider`。
 *
 * 展示：热量环状进度 + 三餐明细 + 三宏。
 */
class TodayWidgetMediumProvider : BaseWidgetProvider() {

    override fun layoutId(): Int = R.layout.widget_today_medium

    override fun widgetRoute(): String = "home"

    override fun buildViews(ctx: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(ctx.packageName, layoutId())

        val budget = WidgetData.dbl(data, "calorieBudget")
        val eaten = WidgetData.dbl(data, "calorieIn")
        val out = WidgetData.dbl(data, "calorieOut")
        val remain = WidgetData.remaining(data)

        views.setTextViewText(R.id.widget_value, WidgetData.num(remain))
        views.setTextViewText(R.id.widget_value_unit, "kcal 剩余")
        views.setTextViewText(
            R.id.widget_sub,
            "预算 ${WidgetData.num(budget)} · 摄入 ${WidgetData.num(eaten)} · 消耗 ${WidgetData.num(out)}"
        )
        views.setProgressBar(
            R.id.widget_progress,
            100,
            WidgetData.percent(eaten, budget),
            false
        )

        // 三餐 + 加餐
        val meals = arrayOf("早餐", "午餐", "晚餐", "加餐")
        val keys = arrayOf("breakfast", "lunch", "dinner", "snack")
        val ids = intArrayOf(
            R.id.widget_meal_1,
            R.id.widget_meal_2,
            R.id.widget_meal_3,
            R.id.widget_meal_4
        )
        for (i in meals.indices) {
            views.setTextViewText(ids[i], "${meals[i]}  ${WidgetData.num(WidgetData.dbl(data, keys[i]))}")
        }

        val carb = WidgetData.num(WidgetData.dbl(data, "carb"))
        val protein = WidgetData.num(WidgetData.dbl(data, "protein"))
        val fat = WidgetData.num(WidgetData.dbl(data, "fat"))
        views.setTextViewText(R.id.widget_macro, "碳水 ${carb}g / 蛋白 ${protein}g / 脂肪 ${fat}g")

        return views
    }
}
