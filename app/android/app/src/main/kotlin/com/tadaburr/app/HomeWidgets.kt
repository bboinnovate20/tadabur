package com.tadaburr.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONException
import org.json.JSONObject
import java.time.LocalDate
import java.time.ZoneId

/**
 * The home-screen widgets: today's goals, a hadith and a dua a day. Dart
 * writes their content (lib/features/widgets/home_widgets.dart); the daily
 * ones come as a list taken in turn, so they change without opening the app.
 */
internal object HomeWidgets {
    const val ACTION_DAY = "com.tadaburr.app.WIDGETS_DAY"
    private const val FILE = "widgets"
    private const val DATA = "data"

    fun data(context: Context): JSONObject? = try {
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE)
            .getString(DATA, null)?.let(::JSONObject)
    } catch (_: JSONException) {
        null
    }

    fun setData(context: Context, json: String) {
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE)
            .edit().putString(DATA, json).apply()
        updateAll(context)
    }

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        var any = false
        for (widget in listOf(GoalsWidget(), HadithWidget(), DuaWidget())) {
            val ids = manager.getAppWidgetIds(ComponentName(context, widget.javaClass))
            if (ids.isEmpty()) continue
            any = true
            for (id in ids) widget.draw(context, manager, id)
        }
        if (any) tomorrow(context)
    }

    /** Draws them again just after midnight. */
    fun tomorrow(context: Context) {
        val at = LocalDate.now().plusDays(1).atStartOfDay(ZoneId.systemDefault())
            .plusMinutes(1).toInstant().toEpochMilli()
        val again = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, GoalsWidget::class.java).setAction(ACTION_DAY),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        context.getSystemService(AlarmManager::class.java).set(AlarmManager.RTC, at, again)
    }

    /** Today's entry of a list taken in turn, as Dart counts it. */
    fun today(list: String, context: Context): JSONObject? {
        val all = data(context)?.optJSONArray(list) ?: return null
        if (all.length() == 0) return null
        val start = data(context)?.optLong("${list}Start") ?: 0
        val at = Math.floorMod(LocalDate.now().toEpochDay() - start, all.length().toLong())
        return all.optJSONObject(at.toInt())
    }

    fun open(context: Context, route: String, code: Int): PendingIntent =
        PendingIntent.getActivity(
            context,
            code,
            AppBridge.openApp(context, route),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
}

abstract class HomeWidget : AppWidgetProvider() {
    /** [height] in dp: how much there is room for. */
    internal abstract fun views(context: Context, height: Int): RemoteViews

    internal fun draw(context: Context, manager: AppWidgetManager, id: Int) {
        val height = manager.getAppWidgetOptions(id)
            .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
        manager.updateAppWidget(id, views(context, if (height > 0) height else 180))
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) draw(context, manager, id)
        HomeWidgets.tomorrow(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = draw(context, manager, id)

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == HomeWidgets.ACTION_DAY) {
            HomeWidgets.updateAll(context)
        } else {
            super.onReceive(context, intent)
        }
    }
}

/** Today's goals: each with how far it has come, and a tick when done. */
class GoalsWidget : HomeWidget() {
    override fun views(context: Context, height: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_goals)
        views.setOnClickPendingIntent(R.id.widget_root, HomeWidgets.open(context, "/home", 10))
        views.removeAllViews(R.id.widget_rows)
        val goals = HomeWidgets.data(context)?.optJSONObject("goals")
        val items = goals?.optJSONArray("items")
        val count = items?.length() ?: 0
        if (goals == null || items == null || count == 0) {
            views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
            return views
        }
        views.setViewVisibility(R.id.widget_empty, View.GONE)
        // Yesterday's progress is not today's.
        val fresh = goals.optString("day") == LocalDate.now().toString()
        val room = ((height - 56) / 34).coerceIn(1, 8)
        var done = 0
        for (i in 0 until count) {
            val item = items.getJSONObject(i)
            val kept = fresh || item.optBoolean("weekly")
            val met = kept && item.optBoolean("done")
            if (met) done++
            if (i >= room) continue
            val row = RemoteViews(context.packageName, R.layout.widget_goal_row)
            row.setTextViewText(R.id.widget_goal_name, item.optString("name"))
            row.setTextViewText(
                R.id.widget_goal_label,
                item.optString(if (kept) "label" else "zero"),
            )
            row.setImageViewResource(
                R.id.widget_goal_mark,
                if (met) R.drawable.widget_done else R.drawable.widget_todo,
            )
            views.addView(R.id.widget_rows, row)
        }
        views.setTextViewText(R.id.widget_count, "$done/$count")
        return views
    }
}

/** A text a day: the Arabic when there is room, the English and where from. */
abstract class TextWidget(private val list: String, private val title: Int) : HomeWidget() {
    override fun views(context: Context, height: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_text)
        views.setTextViewText(R.id.widget_title, context.getString(title))
        val today = HomeWidgets.today(list, context)
        views.setOnClickPendingIntent(
            R.id.widget_root,
            HomeWidgets.open(context, today?.optString("route") ?: "/home", title),
        )
        if (today == null) {
            views.setViewVisibility(R.id.widget_arabic, View.GONE)
            views.setTextViewText(R.id.widget_english, context.getString(R.string.widget_empty))
            views.setTextViewText(R.id.widget_reference, "")
            return views
        }
        // A dua is its Arabic first; a hadith shows it when there is room.
        val arabic = today.optString("arabic")
        val arabicLines = when {
            arabic.isEmpty() -> 0
            list == "duas" -> if (height >= 220) 4 else 2
            height >= 200 -> 2
            else -> 0
        }
        views.setViewVisibility(
            R.id.widget_arabic,
            if (arabicLines > 0) View.VISIBLE else View.GONE,
        )
        views.setTextViewText(R.id.widget_arabic, arabic)
        views.setInt(R.id.widget_arabic, "setMaxLines", maxOf(arabicLines, 1))
        views.setTextViewText(R.id.widget_english, today.optString("english"))
        views.setInt(
            R.id.widget_english,
            "setMaxLines",
            ((height - 84 - arabicLines * 34) / 19).coerceIn(2, 16),
        )
        views.setTextViewText(R.id.widget_reference, today.optString("reference"))
        return views
    }
}

class HadithWidget : TextWidget("hadith", R.string.widget_hadith)

class DuaWidget : TextWidget("duas", R.string.widget_dua)
