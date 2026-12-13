package com.tadaburr.app

import android.app.Activity
import android.app.KeyguardManager
import android.content.Intent
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.text.format.DateFormat
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.util.Date

/**
 * A reminder over the lock screen: the time, what is due, and a verse or
 * hadith, with Begin, "In 10 minutes" and Close.
 */
class ReminderActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
            )
        }
        setContentView(R.layout.reminder)
        keepClearOfBars(findViewById(R.id.reminder_root))
        bind(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        bind(intent)
    }

    private fun bind(intent: Intent) {
        val reminder = Reminder.parse(intent.getStringExtra(Reminders.EXTRA_REMINDER))
        if (reminder == null) {
            finish()
            return
        }
        val display = font("DMSerifDisplay-Regular.ttf")
        val body = font("Figtree-Regular.ttf")
        val strong = font("Figtree-SemiBold.ttf")
        text(R.id.reminder_time, DateFormat.getTimeFormat(this).format(Date()), display)
        text(R.id.reminder_title, reminder.title, display)
        text(R.id.reminder_arabic, reminder.arabic, font("ScheherazadeNew-Regular.ttf"))
        text(R.id.reminder_english, reminder.english, body)
        text(R.id.reminder_reference, reminder.reference, strong)

        val tasks = findViewById<LinearLayout>(R.id.reminder_tasks)
        tasks.removeAllViews()
        tasks.visibility = if (reminder.tasks.isEmpty()) View.GONE else View.VISIBLE
        for (task in reminder.tasks) {
            val row = layoutInflater.inflate(R.layout.reminder_task, tasks, false)
            row.findViewById<TextView>(R.id.reminder_task).apply {
                this.text = task
                typeface = strong
            }
            tasks.addView(row)
        }

        button(R.id.reminder_begin, Reminders.label(this, "begin", "Begin"), strong) {
            begin(reminder)
        }.visibility = if (reminder.prayer) View.GONE else View.VISIBLE
        button(R.id.reminder_later, Reminders.label(this, "later", "In 10 minutes"), strong) {
            Reminders.later(this, reminder)
            finish()
        }
        button(R.id.reminder_close, Reminders.label(this, "close", "Close"), strong) {
            Reminders.dismiss(this, reminder)
            finish()
        }
    }

    /** Unlocks first, then opens the app where the routine is. */
    private fun begin(reminder: Reminder) {
        val keyguard = getSystemService(KeyguardManager::class.java)
        fun go() {
            Reminders.dismiss(this, reminder)
            startActivity(AppBridge.openApp(this, reminder.route))
            finish()
        }
        if (!keyguard.isKeyguardLocked) {
            go()
            return
        }
        keyguard.requestDismissKeyguard(
            this,
            object : KeyguardManager.KeyguardDismissCallback() {
                override fun onDismissSucceeded() = go()
            },
        )
    }

    private fun text(id: Int, words: String, face: Typeface) =
        findViewById<TextView>(id).run {
            text = words
            typeface = face
            visibility = if (words.isEmpty()) View.GONE else View.VISIBLE
        }

    private fun button(id: Int, words: String, face: Typeface, tap: () -> Unit): Button =
        findViewById<Button>(id).apply {
            text = words
            typeface = face
            setOnClickListener { tap() }
        }

    /** The app's own fonts, from its Flutter assets. */
    private fun font(file: String): Typeface = try {
        Typeface.createFromAsset(assets, "flutter_assets/assets/fonts/$file")
    } catch (_: RuntimeException) {
        Typeface.DEFAULT
    }

    private fun keepClearOfBars(root: View) {
        val side = root.paddingLeft
        val end = root.paddingBottom
        val start = root.paddingTop
        root.setOnApplyWindowInsetsListener { view, insets ->
            val (top, bottom) = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                insets.getInsets(
                    WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout(),
                ).let { it.top to it.bottom }
            } else {
                @Suppress("DEPRECATION")
                insets.systemWindowInsetTop to insets.systemWindowInsetBottom
            }
            view.setPadding(side, start + top, side, end + bottom)
            insets
        }
    }
}
