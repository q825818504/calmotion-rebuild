package com.jk.fitness.widget

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONObject

/**
 * 小组件数据仓库。
 *
 * 数据流向（与原应用一致）：
 *   Dart 层 `lib/small_widget/record_widget_channel.dart`
 *     -> SharedPreferences("FlutterSharedPreferences", key = "flutter.widget.data")
 *     -> 本类解析 JSON
 *     -> RemoteViews 渲染
 *
 * 之所以走 SharedPreferences 而不是 MethodChannel 回传，
 * 是因为 AppWidgetProvider 的回调发生在进程被拉起时，
 * 此时 Flutter engine 并不一定存在。
 */
object WidgetData {

    private const val PREFS = "FlutterSharedPreferences"
    private const val KEY = "flutter.widget.data"

    private fun prefs(ctx: Context): SharedPreferences =
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** 读取原始 JSON，缺失时返回空对象 */
    fun raw(ctx: Context): JSONObject {
        val s = prefs(ctx).getString(KEY, null) ?: return JSONObject()
        return try {
            JSONObject(s)
        } catch (t: Throwable) {
            JSONObject()
        }
    }

    /** Dart 侧写入入口（供测试与调试使用） */
    fun write(ctx: Context, json: String) {
        prefs(ctx).edit().putString(KEY, json).apply()
    }

    fun int(o: JSONObject, key: String, def: Int = 0): Int =
        if (o.has(key)) o.optInt(key, def) else def

    fun dbl(o: JSONObject, key: String, def: Double = 0.0): Double =
        if (o.has(key)) o.optDouble(key, def) else def

    fun long(o: JSONObject, key: String, def: Long = 0L): Long =
        if (o.has(key)) o.optLong(key, def) else def

    /** 四舍五入成整数字符串，避免小组件里出现 860.33333 */
    fun num(v: Double): String = Math.round(v).toString()

    /** 热量环百分比 0..100 */
    fun percent(v: Double, total: Double): Int {
        if (total <= 0.0) return 0
        val p = (v / total * 100.0).toInt()
        return p.coerceIn(0, 100)
    }

    /** 剩余可摄入（预算 + 运动 - 已摄入） */
    fun remaining(o: JSONObject): Double =
        dbl(o, "calorieBudget") + dbl(o, "calorieOut") - dbl(o, "calorieIn")

    /** 断食已进行秒数（未开始返回 -1） */
    fun fastingElapsedSeconds(o: JSONObject): Long {
        val state = int(o, "fastingState")
        if (state != 1) return -1
        val start = long(o, "fastingStartAt")
        if (start <= 0L) return -1
        return (System.currentTimeMillis() - start) / 1000L
    }

    fun hhmmss(sec: Long): String {
        if (sec < 0) return "00:00:00"
        val h = sec / 3600
        val m = sec % 3600 / 60
        val s = sec % 60
        return String.format("%02d:%02d:%02d", h, m, s)
    }

    fun hhmm(sec: Long): String {
        if (sec < 0) return "00:00"
        val h = sec / 3600
        val m = sec % 3600 / 60
        return String.format("%02d:%02d", h, m)
    }
}
