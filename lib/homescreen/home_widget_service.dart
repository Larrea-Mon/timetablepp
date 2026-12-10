import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'home_widget_data.dart';

/// Talks to the native home-screen widgets (android/.../HomeWidgets.kt).
abstract final class HomeWidgetService {
  static const MethodChannel _channel = MethodChannel(
    'timetablepp/home_widgets',
  );

  /// Called with a route when a widget row or button is tapped while the app
  /// is running.
  static void Function(String route)? onOpen;

  static String? _lastJson;

  /// Starts listening for widget taps. Call once at startup.
  static void init() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'open' && call.arguments is String) {
        onOpen?.call(call.arguments as String);
      }
    });
  }

  /// The route of the widget tap that launched the app, if any. Returns it
  /// only once.
  static Future<String?> takeLaunchRoute() async {
    try {
      return await _channel.invokeMethod<String>('takeLaunchRoute');
    } on PlatformException catch (error) {
      debugPrint('Reading the widget launch route failed: $error');
      return null;
    }
  }

  /// Sends [data] (from [computeWidgetData]) to the widgets and redraws them.
  /// Skipped when nothing changed.
  static Future<void> update(Map<String, Object?> data) async {
    final String json = jsonEncode(data);
    if (json == _lastJson) return;
    try {
      await _channel.invokeMethod<void>('update', json);
      _lastJson = json;
    } on PlatformException catch (error) {
      debugPrint('Updating home-screen widgets failed: $error');
    }
  }
}

/// What the home-screen widgets should show, or null while lessons, events
/// and holidays are still loading.
final homeWidgetDataProvider = Provider<Map<String, Object?>?>((ref) {
  final lessons = ref.watch(lessonsProvider);
  final events = ref.watch(eventsProvider);
  final holidays = ref.watch(holidaysProvider);
  if (!lessons.hasValue || !events.hasValue || !holidays.hasValue) {
    return null;
  }
  return computeWidgetData(
    lessons: lessons.requireValue,
    events: events.requireValue,
    holidays: holidays.requireValue,
    settings: ref.watch(settingsProvider),
    now: DateTime.now(),
  );
});
