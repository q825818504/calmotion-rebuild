package com.jk.fitness.widget

import com.jk.fitness.R

import android.content.Context
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * 「快捷饮食记录」小组件 —— 对应原应用
 * `com.jk.fitness.widget.AddCalorieProvider`。
 *
 * 点击后打开 App 的「记录食物」弹窗。
 */
class AddCalorieProvider : BaseWidgetProvider() {

    override fun layoutId(): Int = R.layout.widget_quick_action

    override fun widgetRoute(): String = "add_calorie"

    override fun buildViews(ctx: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(ctx.packageName, layoutId())

        views.setImageViewResource(R.id.widget_icon, R.drawable.widget_ic_calorie)
        views.setTextViewText(R.id.widget_title, "记录饮食")
        views.setTextViewText(
            R.id.widget_desc,
            "剩 ${WidgetData.num(WidgetData.remaining(data))} kcal"
        )
        views.setTextViewText(R.id.widget_action, "记录饮食")
        return views
    }
}
