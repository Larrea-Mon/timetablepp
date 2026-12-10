package com.larreadev.timetablepp

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Turns Do Not Disturb ("alarms only") on during lessons and off afterwards.
 *
 * The Dart side computes the mute windows (see lib/automute/mute_windows.dart)
 * and hands them over with [setWindows]. They are stored in SharedPreferences
 * so [AutoMuteReceiver] can act on them while the app is closed and after a
 * reboot. Each time it runs, [evaluate] decides from the clock whether the
 * phone should be muted right now and schedules an alarm for the next change,
 * so a late alarm or a reboot can't leave the phone in the wrong state.
 */
object AutoMute {
    const val ACTION_TICK = "com.larreadev.timetablepp.AUTO_MUTE_TICK"

    private const val PREFS = "auto_mute"
    private const val KEY_WINDOWS = "windows"
    private const val KEY_MUTED_BY_US = "muted_by_us"

    fun hasAccess(context: Context): Boolean =
        notificationManager(context).isNotificationPolicyAccessGranted

    /** [flat] holds window start/end pairs as epoch milliseconds. */
    fun setWindows(context: Context, flat: List<Long>) {
        val windows = flat.chunked(2).filter { it.size == 2 }.map { it[0] to it[1] }
        saveWindows(context, windows)
        evaluate(context)
    }

    /** Forgets all windows and unmutes the phone if auto-mute muted it. */
    fun disable(context: Context) {
        saveWindows(context, emptyList())
        evaluate(context)
    }

    fun evaluate(context: Context) {
        val now = System.currentTimeMillis()
        val windows = loadWindows(context).filter { (_, end) -> end > now }
        saveWindows(context, windows)

        applyMute(context, windows.any { (start, end) -> now in start until end })

        val next = windows.flatMap { (start, end) -> listOf(start, end) }
            .filter { it > now }
            .minOrNull()
        scheduleTick(context, next)
    }

    private fun applyMute(context: Context, shouldMute: Boolean) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val mutedByUs = prefs.getBoolean(KEY_MUTED_BY_US, false)
        val nm = notificationManager(context)
        if (!nm.isNotificationPolicyAccessGranted) {
            // Access was revoked: we can't change anything, so forget our state.
            if (mutedByUs) prefs.edit().putBoolean(KEY_MUTED_BY_US, false).apply()
            return
        }
        val filter = nm.currentInterruptionFilter
        if (shouldMute && !mutedByUs) {
            // If the user already has Do Not Disturb on, leave it alone.
            if (filter == NotificationManager.INTERRUPTION_FILTER_ALL) {
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALARMS)
                prefs.edit().putBoolean(KEY_MUTED_BY_US, true).apply()
            }
        } else if (!shouldMute && mutedByUs) {
            // Only undo our own change: if the user switched modes during the
            // lesson, keep their choice.
            if (filter == NotificationManager.INTERRUPTION_FILTER_ALARMS) {
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALL)
            }
            prefs.edit().putBoolean(KEY_MUTED_BY_US, false).apply()
        }
    }

    private fun scheduleTick(context: Context, atMillis: Long?) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val intent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, AutoMuteReceiver::class.java).setAction(ACTION_TICK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        if (atMillis == null) {
            alarms.cancel(intent)
            return
        }
        val canBeExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            alarms.canScheduleExactAlarms()
        if (canBeExact) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        } else {
            // Without exact-alarm permission Android may delay this by minutes.
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        }
    }

    private fun loadWindows(context: Context): List<Pair<Long, Long>> {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_WINDOWS, "") ?: ""
        return raw.split(',').mapNotNull { entry ->
            val parts = entry.split('-')
            val start = parts.getOrNull(0)?.toLongOrNull()
            val end = parts.getOrNull(1)?.toLongOrNull()
            if (start != null && end != null) start to end else null
        }
    }

    private fun saveWindows(context: Context, windows: List<Pair<Long, Long>>) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_WINDOWS, windows.joinToString(",") { (s, e) -> "$s-$e" })
            .apply()
    }

    private fun notificationManager(context: Context) =
        context.getSystemService(NotificationManager::class.java)
}
