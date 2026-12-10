import 'package:material_ui/material_ui.dart';

/// A named app theme the user can pick in Settings → Apariencia.
class AppTheme {
  const AppTheme({required this.id, required this.label, required this.data});

  /// Stored in [AppSettings.themeId]; never rename existing ids.
  final String id;

  /// Name shown to the user.
  final String label;

  final ThemeData data;
}

final List<AppTheme> appThemes = [
  _buildTheme(
    'winter',
    'Dark - winter',
    false,
    Colors.deepPurple[700]!,
    Colors.blueAccent[100]!,
  ),
  _buildTheme(
    'autumn',
    'Dark - autumn',
    false,
    Colors.brown[500]!,
    Colors.orangeAccent[100]!,
  ),
  _buildTheme(
    'spring',
    'Light - spring',
    true,
    Colors.pink[100]!,
    Colors.brown,
  ),
  _buildTheme(
    'summer',
    'Light - summer',
    true,
    Colors.green[100]!,
    Colors.green[700]!,
  ),
];

/// The theme with [id], or the first theme if [id] is unknown.
AppTheme appThemeById(String id) => appThemes.firstWhere(
  (theme) => theme.id == id,
  orElse: () => appThemes.first,
);

AppTheme _buildTheme(
  String id,
  String label,
  bool isBright,
  Color primaryColor,
  Color secondaryColor,
) {
  return AppTheme(
    id: id,
    label: label,
    data: ThemeData(
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStatePropertyAll(secondaryColor),
          foregroundColor: WidgetStatePropertyAll(
            isBright ? Colors.black : Colors.white,
          ),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        dayPeriodColor: secondaryColor,
        confirmButtonStyle: ButtonStyle(),
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: WidgetStatePropertyAll(secondaryColor),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(primaryColor),
          foregroundColor: WidgetStatePropertyAll(
            isBright ? Colors.black : Colors.white,
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTickMarkColor: isBright ? Colors.black : Colors.white,
        inactiveTickMarkColor: isBright ? Colors.black : Colors.white,
        showValueIndicator: ShowValueIndicator.onDrag,
        thumbColor: primaryColor,
        valueIndicatorColor: primaryColor,
        valueIndicatorStrokeColor: primaryColor,
        valueIndicatorTextStyle: TextStyle().apply(
          color: isBright ? Colors.black : Colors.white,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: isBright ? Colors.grey[200]! : Colors.grey[700],
        todayBackgroundColor: WidgetStatePropertyAll(secondaryColor),
        cancelButtonStyle: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(secondaryColor),
        ),
        confirmButtonStyle: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(secondaryColor),
        ),
        headerBackgroundColor: primaryColor,
        rangePickerBackgroundColor: secondaryColor,
        rangePickerHeaderHeadlineStyle: TextStyle(
          color: isBright ? Colors.grey[100]! : Colors.grey[850]!,
        ),
      ),
      appBarTheme: AppBarTheme(
        titleTextStyle: TextStyle(
          color: isBright ? Colors.black : Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: primaryColor,
        elevation: 3,
        shadowColor: Colors.black,
      ),
      dividerTheme: DividerThemeData(
        color: isBright ? Colors.grey[100] : Colors.grey[900],
      ),
      cardTheme: CardThemeData(color: primaryColor, elevation: 2),
      splashFactory: NoSplash.splashFactory,
      splashColor: secondaryColor.withValues(alpha: 0.3),
      colorScheme: ColorScheme(
        brightness: isBright ? Brightness.light : Brightness.dark,
        primary: isBright ? Colors.grey[100]! : Colors.grey[850]!,
        onPrimary: primaryColor,
        secondary: secondaryColor,
        onSecondary: isBright ? Colors.grey[100]! : Colors.grey[850]!,
        error: Colors.redAccent,
        onError: Colors.black,
        surface: isBright ? Colors.grey[50]! : Colors.grey[900]!,
        onSurface: isBright ? Colors.black : Colors.white,
      ),
      textTheme: TextTheme(),
      useMaterial3: true,
    ),
  );
}
