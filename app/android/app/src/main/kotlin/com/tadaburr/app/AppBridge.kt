package com.tadaburr.app

import android.app.AlarmManager
import android.app.NotificationManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings

/**
 * What Dart calls, over JNI (lib/native/android_bridge.dart). Kept by name in
 * proguard-rules.pro: change the two together.
 */
object AppBridge {
    /** Replaces every planned reminder with the ones in [json]. */
    @JvmStatic
    fun setReminders(context: Context, json: String) = Reminders.setPlan(context, json)

    /** New content for the home-screen widgets. */
    @JvmStatic
    fun setWidgets(context: Context, json: String) = HomeWidgets.setData(context, json)

    /** Whether a reminder may cover the screen (asked for on Android 14+). */
    @JvmStatic
    fun canFullScreen(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
            context.getSystemService(NotificationManager::class.java).canUseFullScreenIntent()

    @JvmStatic
    fun openFullScreenSettings(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            open(context, Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT)
        }
    }

    /** Whether alarms go off on the minute, not a few minutes late. */
    @JvmStatic
    fun canExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            context.getSystemService(AlarmManager::class.java).canScheduleExactAlarms()

    @JvmStatic
    fun openExactSettings(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            open(context, Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
        }
    }

    /** Asks the launcher to place a widget: "goals", "hadith" or "dua". */
    @JvmStatic
    fun pinWidget(context: Context, name: String): Boolean {
        val widgets = context.getSystemService(AppWidgetManager::class.java)
        if (!widgets.isRequestPinAppWidgetSupported) return false
        val provider = when (name) {
            "goals" -> GoalsWidget::class.java
            "hadith" -> HadithWidget::class.java
            else -> DuaWidget::class.java
        }
        return widgets.requestPinAppWidget(ComponentName(context, provider), null, null)
    }

    private fun open(context: Context, action: String) {
        val intent = Intent(action, Uri.fromParts("package", context.packageName, null))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            context.startActivity(intent)
        } catch (_: RuntimeException) {
            // Not on this phone: the app's own settings page instead.
            context.startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.fromParts("package", context.packageName, null),
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    /** Opens the app at [route], e.g. `/goal/quran`. */
    internal fun openApp(context: Context, route: String): Intent =
        Intent(Intent.ACTION_VIEW, Uri.parse("tadabr:/$route"), context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
}
