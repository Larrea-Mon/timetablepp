package com.larreadev.timetablepp

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Counterpart of lib/automute/auto_mute_service.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "timetablepp/auto_mute")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasAccess" -> result.success(AutoMute.hasAccess(this))
                    "requestAccess" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS))
                        result.success(null)
                    }
                    "setWindows" -> {
                        val flat = call.argument<List<Number>>("windows")
                            ?.map { it.toLong() } ?: emptyList()
                        AutoMute.setWindows(this, flat)
                        result.success(null)
                    }
                    "disable" -> {
                        AutoMute.disable(this)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
