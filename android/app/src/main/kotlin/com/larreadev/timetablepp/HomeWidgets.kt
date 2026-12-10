package com.larreadev.timetablepp

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.state.updateAppWidgetState
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.TextStyle
import java.util.Locale

/** A day as the day widget shows it. */
data class WidgetDay(
    val date: LocalDate,
    val weekday: String,
    val next: LocalDate?,
    val note: String?,
    val lessons: List<WidgetLesson>,
)

data class WidgetLesson(
    val subject: String,
    val start: String,
    val end: String,
    val place: String,
    val color: Int?,
)

/** An exam or homework as the tasks widget shows it. */
data class WidgetTask(
    val id: Long,
    val name: String,
    val isExam: Boolean,
    val subject: String,
    val date: LocalDate,
    val color: Int?,
)

data class WidgetData(val days: Map<LocalDate, WidgetDay>, val tasks: List<WidgetTask>)

/**
 * Shared plumbing for the home-screen widgets ([DayWidget], [TasksWidget]).
 *
 * The Flutter app works out what the widgets show (lib/homescreen/
 * home_widget_data.dart) and sends it here as JSON whenever the timetable
 * changes. The widgets only read that JSON, so they work while the app is
 * closed. A daily alarm redraws them after midnight, when "today" changes.
 */
object HomeWidgets {
    private const val PREFS = "home_widgets"
    private const val KEY_JSON = "data"
    private const val ACTION_MIDNIGHT = "com.larreadev.timetablepp.WIDGETS_MIDNIGHT"
    private const val ACTION_OPEN = "com.larreadev.timetablepp.OPEN_ROUTE"
    const val EXTRA_ROUTE = "route"

    // Routes of lib/routes.dart.
    const val ROUTE_WEEK = "/week"
    const val ROUTE_EVENTS = "/events"
    const val ROUTE_NEW_TASK = "/events/new?type=homework"
    fun routeTask(id: Long) = "/events/$id"

    /**
     * Bumped on every data change. The widgets read it in their composition,
     * so bumping it makes a running widget session redraw with the new data.
     */
    val VERSION = intPreferencesKey("data_version")

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    /** Stores the app's latest [json] and redraws every widget. */
    fun save(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY_JSON, json).apply()
        refreshAllAsync(context)
    }

    fun refreshAllAsync(context: Context, onDone: () -> Unit = {}) {
        val app = context.applicationContext
        scope.launch {
            try {
                refresh(app, DayWidget())
                refresh(app, TasksWidget())
                scheduleMidnight(app)
            } finally {
                onDone()
            }
        }
    }

    private suspend fun refresh(context: Context, widget: GlanceAppWidget) {
        val ids = GlanceAppWidgetManager(context).getGlanceIds(widget.javaClass)
        for (id in ids) {
            updateAppWidgetState(context, id) { it[VERSION] = (it[VERSION] ?: 0) + 1 }
            widget.update(context, id)
        }
    }

    /**
     * Arms a (non-waking) alarm just after the next midnight, so the widgets
     * move on to the new day. Delivered when the phone next wakes up, which is
     * when someone could look at them anyway.
     */
    fun scheduleMidnight(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val at = LocalDate.now().plusDays(1).atStartOfDay(ZoneId.systemDefault())
            .plusSeconds(5).toInstant().toEpochMilli()
        alarms.set(AlarmManager.RTC, at, midnightIntent(context))
    }

    fun isMidnightAction(action: String?) = action == ACTION_MIDNIGHT

    private fun midnightIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, HomeWidgetsReceiver::class.java).setAction(ACTION_MIDNIGHT),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /**
     * Opens the app at [route]. The action differs per route because
     * PendingIntents that only differ in extras would be treated as one.
     */
    fun openIntent(context: Context, route: String): Intent =
        Intent(context, MainActivity::class.java)
            .setAction("$ACTION_OPEN:$route")
            .putExtra(EXTRA_ROUTE, route)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)

    /** The app's latest data, or null before it has run once. */
    fun load(context: Context): WidgetData? {
        val json = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_JSON, null) ?: return null
        return try {
            parse(JSONObject(json))
        } catch (e: Exception) {
            null
        }
    }

    private fun parse(root: JSONObject): WidgetData {
        val days = root.getJSONArray("days").objects().map { day ->
            WidgetDay(
                date = LocalDate.parse(day.getString("date")),
                weekday = day.getString("weekday"),
                next = day.optStringOrNull("next")?.let(LocalDate::parse),
                note = day.optStringOrNull("note"),
                lessons = day.getJSONArray("lessons").objects().map { lesson ->
                    WidgetLesson(
                        subject = lesson.getString("subject"),
                        start = lesson.getString("start"),
                        end = lesson.getString("end"),
                        place = lesson.getString("place"),
                        color = lesson.optColor(),
                    )
                },
            )
        }
        val tasks = root.getJSONArray("tasks").objects().map { task ->
            WidgetTask(
                id = task.getLong("id"),
                name = task.getString("name"),
                isExam = task.getString("type") == "exam",
                subject = task.getString("subject"),
                date = LocalDate.parse(task.getString("date")),
                color = task.optColor(),
            )
        }
        return WidgetData(days.associateBy { it.date }, tasks)
    }

    private fun JSONArray.objects(): List<JSONObject> = (0 until length()).map(::getJSONObject)

    private fun JSONObject.optStringOrNull(key: String): String? =
        if (isNull(key)) null else optString(key)

    private fun JSONObject.optColor(): Int? = if (isNull("color")) null else getLong("color").toInt()

    /** "Today", "Tomorrow", or e.g. "Mon 15/12" for later dates. */
    fun relativeDate(date: LocalDate, today: LocalDate = LocalDate.now()): String = when (date) {
        today -> "Today"
        today.plusDays(1) -> "Tomorrow"
        else -> "${date.dayOfWeek.getDisplayName(TextStyle.SHORT, Locale.ENGLISH)} " +
            "${date.dayOfMonth}/${date.monthValue}"
    }
}
