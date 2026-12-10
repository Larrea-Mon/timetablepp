import 'package:material_ui/material_ui.dart';

/// A named app theme the user can pick in Settings → Appearance.
///
/// Every theme is generated from a single seed colour with
/// [ColorScheme.fromSeed], so all Material 3 colour roles stay consistent.
class AppTheme {
  const AppTheme({
    required this.id,
    required this.label,
    required this.seed,
    this.brightness,
  });

  /// Stored in [AppSettings.themeId]; never rename existing ids.
  final String id;

  /// Name shown to the user.
  final String label;

  final Color seed;

  /// Fixed brightness, or null to follow the phone's light/dark setting.
  final Brightness? brightness;

  ThemeMode get mode => switch (brightness) {
    null => ThemeMode.system,
    Brightness.light => ThemeMode.light,
    Brightness.dark => ThemeMode.dark,
  };

  ThemeData get light => _buildTheme(seed, Brightness.light);
  ThemeData get dark => _buildTheme(seed, Brightness.dark);
}

const String defaultThemeId = 'system';

const List<AppTheme> appThemes = [
  AppTheme(id: defaultThemeId, label: 'System', seed: Colors.deepPurple),
  AppTheme(
    id: 'winter',
    label: 'Winter (dark)',
    seed: Colors.deepPurple,
    brightness: Brightness.dark,
  ),
  AppTheme(
    id: 'autumn',
    label: 'Autumn (dark)',
    seed: Colors.deepOrange,
    brightness: Brightness.dark,
  ),
  AppTheme(
    id: 'spring',
    label: 'Spring (light)',
    seed: Colors.pink,
    brightness: Brightness.light,
  ),
  AppTheme(
    id: 'summer',
    label: 'Summer (light)',
    seed: Colors.green,
    brightness: Brightness.light,
  ),
];

/// The theme with [id], or the default theme if [id] is unknown.
AppTheme appThemeById(String id) => appThemes.firstWhere(
  (theme) => theme.id == id,
  orElse: () => appThemes.first,
);

ThemeData _buildTheme(Color seed, Brightness brightness) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
    sliderTheme: const SliderThemeData(
      showValueIndicator: ShowValueIndicator.onDrag,
    ),
  );
}
