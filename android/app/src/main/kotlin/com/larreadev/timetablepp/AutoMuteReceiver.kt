package com.larreadev.timetablepp

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Runs [AutoMute.evaluate] at each scheduled lesson start/end, and after a
 * reboot, app update or clock change (which clear or shift pending alarms).
 */
class AutoMuteReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            AutoMute.ACTION_TICK,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> AutoMute.evaluate(context)
        }
    }
}
