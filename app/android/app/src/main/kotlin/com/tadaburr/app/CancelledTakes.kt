package com.tadaburr.app

import android.os.Looper

/**
 * Cancelling a Quran Lab take must not close the app.
 *
 * quranlab_tajweedformer (seen in 4.2.0 and 4.2.1) listens to each take in a coroutine with no exception handler. A
 * cancelled take ends that coroutine with `TajweedError(cancelled)`, which reaches the process's uncaught-exception
 * handler and kills the app. Only that error, and only off the main thread, is dropped here: the take is already over.
 * Everything else goes to the handler that was there before. Remove once the plugin handles it.
 */
object CancelledTakes {
    private var installed = false

    fun install() {
        if (installed) return
        installed = true
        val before = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            val cancelled = error.toString().startsWith("TajweedError(cancelled)")
            if (cancelled && thread !== Looper.getMainLooper().thread) return@setDefaultUncaughtExceptionHandler
            before?.uncaughtException(thread, error)
        }
    }
}
