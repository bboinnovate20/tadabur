package com.tadaburr.app

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.drawable.Icon
import android.os.Build
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

/** One reminder, as Dart planned it (lib/features/goals/notifications.dart). */
internal class Reminder(val json: JSONObject) {
    val id = json.getInt("id")
    val at = json.getLong("at")
    val prayer = json.optString("kind") == "prayer"
    val title: String = json.getString("title")
    val tasks: List<String> = json.optJSONArray("tasks").strings()
    val arabic: String = json.optString("arabic")
    val english: String = json.optString("english")
    val reference: String = json.optString("reference")
    val route: String = json.optString("route", "/home")

    /** The routine's and the prayer's each replace their own last one. */
    val notificationId get() = if (prayer) 2 else 1

    companion object {
        fun parse(json: String?): Reminder? = try {
            json?.let { Reminder(JSONObject(it)) }
        } catch (_: JSONException) {
            null
        }
    }
}

private fun JSONArray?.strings(): List<String> =
    if (this == null) emptyList() else List(length()) { getString(it) }

/** Schedules the planned reminders and shows them when their time comes. */
internal object Reminders {
    const val ACTION_FIRE = "com.tadaburr.app.REMINDER"
    const val ACTION_LATER = "com.tadaburr.app.REMINDER_LATER"
    const val EXTRA_ID = "id"
    const val EXTRA_REMINDER = "reminder"

    private const val FILE = "reminders"
    private const val PLAN = "plan"

    /** Ids in a plan run from 0 to this; a postponed one comes after. */
    private const val MAX = 220
    private const val LATER_MILLIS = 10 * 60_000L

    /** A phone that was off: what is older than this is not shown. */
    private const val STALE_MILLIS = 60 * 60_000L

    private fun prefs(context: Context) =
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    private fun plan(context: Context): JSONObject? = try {
        prefs(context).getString(PLAN, null)?.let(::JSONObject)
    } catch (_: JSONException) {
        null
    }

    private fun items(context: Context): List<Reminder> {
        val list = plan(context)?.optJSONArray("items") ?: return emptyList()
        return (0 until list.length()).mapNotNull { Reminder.parse(list.getString(it)) }
    }

    fun label(context: Context, name: String, fallback: String): String =
        plan(context)?.optJSONObject("labels")?.optString(name)?.ifEmpty { null } ?: fallback

    fun setPlan(context: Context, json: String) {
        prefs(context).edit().putString(PLAN, json).apply()
        schedule(context)
    }

    private fun firing(context: Context, id: Int, flags: Int): PendingIntent? =
        PendingIntent.getBroadcast(
            context,
            id,
            Intent(context, ReminderReceiver::class.java)
                .setAction(ACTION_FIRE)
                .putExtra(EXTRA_ID, id),
            flags or PendingIntent.FLAG_IMMUTABLE,
        )

    /** Sets an alarm for each one still to come, and drops the old ones. */
    fun schedule(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val now = System.currentTimeMillis()
        val due = items(context).filter { it.at > now && it.id < MAX }.associateBy { it.id }
        for (id in 0 until MAX) {
            val next = due[id]
            if (next == null) {
                firing(context, id, PendingIntent.FLAG_NO_CREATE)?.let {
                    alarms.cancel(it)
                    it.cancel()
                }
            } else {
                set(
                    context,
                    alarms,
                    next.at,
                    firing(context, id, PendingIntent.FLAG_UPDATE_CURRENT)!!,
                )
            }
        }
    }

    private fun set(context: Context, alarms: AlarmManager, at: Long, what: PendingIntent) {
        try {
            if (AppBridge.canExact(context)) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, what)
                return
            }
        } catch (_: SecurityException) {
            // Taken back a moment ago.
        }
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, what)
    }

    fun fire(context: Context, id: Int) {
        val reminder = items(context).firstOrNull { it.id == id } ?: return
        if (System.currentTimeMillis() - reminder.at > STALE_MILLIS) return
        show(context, reminder)
    }

    /** Closes it now and shows it again in ten minutes. */
    fun later(context: Context, reminder: Reminder) {
        dismiss(context, reminder)
        val again = PendingIntent.getBroadcast(
            context,
            MAX + reminder.notificationId,
            Intent(context, ReminderReceiver::class.java)
                .setAction(ACTION_FIRE)
                .putExtra(EXTRA_REMINDER, reminder.json.toString()),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        set(
            context,
            context.getSystemService(AlarmManager::class.java),
            System.currentTimeMillis() + LATER_MILLIS,
            again,
        )
    }

    fun dismiss(context: Context, reminder: Reminder) =
        context.getSystemService(NotificationManager::class.java)
            .cancel(reminder.notificationId)

    fun show(context: Context, reminder: Reminder) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        val manager = context.getSystemService(NotificationManager::class.java)
        val channel = if (reminder.prayer) "prayer" else "routine"
        manager.createNotificationChannel(
            NotificationChannel(
                channel,
                if (reminder.prayer) {
                    label(context, "prayerChannel", "Prayer times")
                } else {
                    label(context, "routineChannel", "Routine")
                },
                NotificationManager.IMPORTANCE_HIGH,
            ).apply { lockscreenVisibility = Notification.VISIBILITY_PUBLIC },
        )

        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val open = PendingIntent.getActivity(
            context,
            reminder.notificationId,
            AppBridge.openApp(context, reminder.route),
            flags,
        )
        val later = PendingIntent.getBroadcast(
            context,
            reminder.notificationId,
            Intent(context, ReminderReceiver::class.java)
                .setAction(ACTION_LATER)
                .putExtra(EXTRA_REMINDER, reminder.json.toString()),
            flags,
        )
        // The tasks, then the verse with its reference. The Arabic is only on
        // the full screen, in the app's own font: a phone's font may not have
        // every mark of the mushaf.
        val words = listOf(
            reminder.tasks.joinToString("\n") { "•  $it" },
            listOf(reminder.english, reminder.reference)
                .filter { it.isNotEmpty() }
                .joinToString("\n"),
        ).filter { it.isNotEmpty() }
        val line = reminder.tasks.joinToString(" · ").ifEmpty { reminder.english }

        val builder = Notification.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_launcher_monochrome)
            .setColor(context.getColor(R.color.brand))
            .setContentTitle(reminder.title)
            .setContentText(line)
            .setStyle(Notification.BigTextStyle().bigText(words.joinToString("\n\n")))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(open)
            .setAutoCancel(true)
        val icon = Icon.createWithResource(context, R.drawable.ic_launcher_monochrome)
        if (!reminder.prayer) {
            builder.addAction(
                Notification.Action.Builder(icon, label(context, "begin", "Begin"), open).build(),
            )
        }
        builder.addAction(
            Notification.Action.Builder(icon, label(context, "later", "In 10 minutes"), later)
                .build(),
        )
        // Over the lock screen when the phone isn't in use; otherwise the
        // phone shows the notification at the top.
        if (plan(context)?.optBoolean("fullScreen") == true && AppBridge.canFullScreen(context)) {
            val full = PendingIntent.getActivity(
                context,
                reminder.notificationId,
                Intent(context, ReminderActivity::class.java)
                    .putExtra(EXTRA_REMINDER, reminder.json.toString())
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                flags,
            )
            builder.setFullScreenIntent(full, true)
        }
        manager.notify(reminder.notificationId, builder.build())
    }
}

/** Alarms, "In 10 minutes", and setting the alarms again after a restart. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val reminder = Reminder.parse(intent.getStringExtra(Reminders.EXTRA_REMINDER))
        when (intent.action) {
            Reminders.ACTION_FIRE ->
                if (reminder != null) {
                    Reminders.show(context, reminder)
                } else {
                    Reminders.fire(context, intent.getIntExtra(Reminders.EXTRA_ID, -1))
                }

            Reminders.ACTION_LATER -> reminder?.let { Reminders.later(context, it) }

            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
            -> {
                Reminders.schedule(context)
                HomeWidgets.updateAll(context)
            }
        }
    }
}
