# R8 rules for release builds (picked up automatically by the Flutter Gradle
# plugin).

# Glance creates widget action callbacks (e.g. ToggleDayAction in
# DayWidget.kt) by reflection through their no-argument constructor, which
# R8's full mode would otherwise remove.
-keep class * implements androidx.glance.appwidget.action.ActionCallback {
    <init>();
}

# Glance tells widgets apart by class (GlanceAppWidgetManager.getGlanceIds).
# Without this, R8 can merge DayWidget and TasksWidget into one class, and
# then every widget gets drawn as a day widget.
-keep class * extends androidx.glance.appwidget.GlanceAppWidget {
    <init>();
}
