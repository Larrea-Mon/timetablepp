import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'mute_windows.dart';

/// Talks to the native auto-mute code (android/.../AutoMute.kt).
class AutoMuteService {
  const AutoMuteService();

  static const MethodChannel _channel = MethodChannel('timetablepp/auto_mute');

  /// Whether the user has given the app Do Not Disturb access.
  Future<bool> hasAccess() async =>
      await _channel.invokeMethod<bool>('hasAccess') ?? false;

  /// Opens the system screen where the user grants Do Not Disturb access.
  Future<void> requestAccess() => _channel.invokeMethod<void>('requestAccess');

  /// Replaces the scheduled mute windows. The native side mutes or unmutes
  /// immediately if a window is (or is no longer) in progress.
  Future<void> setWindows(List<MuteWindow> windows) =>
      _channel.invokeMethod<void>('setWindows', {
        'windows': [
          for (final window in windows) ...[
            window.start.millisecondsSinceEpoch,
            window.end.millisecondsSinceEpoch,
          ],
        ],
      });

  /// Clears every window and unmutes the phone if auto-mute had muted it.
  Future<void> disable() => _channel.invokeMethod<void>('disable');
}

final autoMuteServiceProvider = Provider<AutoMuteService>(
  (ref) => const AutoMuteService(),
);

/// What the native side should be doing: muting during [windows] when
/// [enabled], or nothing. Recomputed whenever lessons, holidays or the
/// relevant settings change.
typedef AutoMutePlan = ({bool enabled, List<MuteWindow> windows});

/// The current [AutoMutePlan], or null while lessons and holidays are still
/// loading. Syncing an empty list during that moment would briefly unmute a
/// phone that is in the middle of a lesson.
final autoMutePlanProvider = Provider<AutoMutePlan?>((ref) {
  final bool enabled = ref.watch(
    settingsProvider.select((s) => s.autoMuteEnabled),
  );
  if (!enabled) return (enabled: false, windows: const []);
  final lessons = ref.watch(lessonsProvider);
  final holidays = ref.watch(holidaysProvider);
  if (!lessons.hasValue || !holidays.hasValue) return null;
  return (
    enabled: true,
    windows: computeMuteWindows(
      lessons: lessons.requireValue,
      holidays: holidays.requireValue,
      settings: ref.watch(settingsProvider),
      now: DateTime.now(),
    ),
  );
});

/// Sends [plan] to the native side.
Future<void> syncAutoMute(AutoMuteService service, AutoMutePlan plan) =>
    plan.enabled ? service.setWindows(plan.windows) : service.disable();
