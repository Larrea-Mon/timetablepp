package com.larreadev.timetablepp

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var widgetChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Counterpart of lib/homescreen/home_widget_service.dart.
        widgetChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "timetablepp/home_widgets")
            .apply {
                setMethodCallHandler { call, result ->
                    when (call.method) {
                        "update" -> {
                            HomeWidgets.save(this@MainActivity, call.arguments as String)
                            result.success(null)
                        }
                        // The route of the widget tap that started the app,
                        // handed out once.
                        "takeLaunchRoute" -> {
                            val route = intent?.getStringExtra(HomeWidgets.EXTRA_ROUTE)
                            intent?.removeExtra(HomeWidgets.EXTRA_ROUTE)
                            result.success(route)
                        }
                        else -> result.notImplemented()
                    }
                }
            }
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
        // Counterpart of lib/notifications/notification_service.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "timetablepp/system")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Once the user has denied the permission prompt twice,
                    // Android won't show it again: send them here instead.
                    "openNotificationSettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** A widget was tapped while the app was already running. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val route = intent.getStringExtra(HomeWidgets.EXTRA_ROUTE) ?: return
        intent.removeExtra(HomeWidgets.EXTRA_ROUTE)
        widgetChannel?.invokeMethod("open", route)
    }
}
