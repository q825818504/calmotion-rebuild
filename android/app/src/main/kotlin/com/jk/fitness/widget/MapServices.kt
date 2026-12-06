package com.jk.fitness.widget

import com.jk.fitness.R

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONArray
import org.json.JSONObject

/**
 * 热力图集合视图 Service —— 对应原应用
 * `com.jk.fitness.widget.CalorieMapService` / `SportMapService`。
 *
 * 两者只差数据 key，因此共用 [HeatmapFactory]。
 */
class CalorieMapService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        HeatmapFactory(applicationContext, HeatmapKind.CALORIE)
}

class SportMapService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        HeatmapFactory(applicationContext, HeatmapKind.SPORT)
}

enum class HeatmapKind(val title: String, val dataKey: String) {
    CALORIE("热量热力图", "heatCalorie"),
    SPORT("运动热力图", "heatSport")
}

/**
 * 热力图数据工厂：把 30 天的强度（0~5）渲染成色块。
 *
 * 色阶取自原应用设计系统（`docs/05-design-system.md` 的热力图阶梯）：
 *   #EBEDF0  #D4F1D7  #B1E4B4  #86CE97  #5CB370  #36AE52
 */
class HeatmapFactory(
    private val ctx: Context,
    private val kind: HeatmapKind
) : RemoteViewsService.RemoteViewsFactory {

    private var levels: IntArray = IntArray(0)

    private val palette = intArrayOf(
        Color.parseColor("#EBEDF0"),
        Color.parseColor("#D4F1D7"),
        Color.parseColor("#B1E4B4"),
        Color.parseColor("#86CE97"),
        Color.parseColor("#5CB370"),
        Color.parseColor("#36AE52")
    )

    override fun onCreate() {
        load()
    }

    override fun onDataSetChanged() {
        load()
    }

    private fun load() {
        val data: JSONObject = WidgetData.raw(ctx)
        val arr: JSONArray? = data.optJSONArray(kind.dataKey)
        if (arr == null) {
            levels = IntArray(0)
            return
        }
        val tmp = IntArray(arr.length())
        for (i in 0 until arr.length()) {
            tmp[i] = arr.optInt(i, 0).coerceIn(0, 5)
        }
        levels = tmp
    }

    override fun onDestroy() {
        levels = IntArray(0)
    }

    override fun getCount(): Int = levels.size

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(ctx.packageName, R.layout.widget_heatmap_cell)
        val level = if (position in levels.indices) levels[position] else 0
        views.setInt(R.id.heat_cell, "setBackgroundColor", palette[level])
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = false
}
