package com.larreadev.timetablepp

import android.content.Context
import android.content.Intent
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.sp
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.glance.GlanceId
import androidx.glance.GlanceTheme
import androidx.glance.LocalContext
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.state.updateAppWidgetState
import androidx.glance.appwidget.lazy.LazyColumn
import androidx.glance.appwidget.lazy.items
import androidx.glance.currentState
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import java.time.LocalDate

/**
 * Home-screen widget with one day's lessons. The header shows today; its
 * arrow flips to the next school day and back. The flip resets at midnight.
 */
class DayWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { GlanceTheme { Content() } }
    }

    @Composable
    private fun Content() {
        val context = LocalContext.current
        val state = currentState<Preferences>()
        state[HomeWidgets.VERSION] // Read so data changes redraw the widget.
        val today = LocalDate.now()
        val data = HomeWidgets.load(context)
        val todayEntry = data?.days?.get(today)
        val showingNext = state[SHOW_NEXT_FOR] == today.toString()
        val day = if (showingNext) {
            todayEntry?.next?.let { data.days[it] } ?: todayEntry
        } else {
            todayEntry
        }
        val openWeek = HomeWidgets.openIntent(context, HomeWidgets.ROUTE_WEEK)

        WidgetFrame {
            WidgetHeader(
                title = day?.weekday ?: "Timetable++",
                subtitle = day?.let { HomeWidgets.relativeDate(it.date, today) },
                icon = when {
                    day == null -> null
                    showingNext -> R.drawable.ic_widget_arrow_back
                    todayEntry?.next != null -> R.drawable.ic_widget_arrow_forward
                    else -> null
                },
                iconDescription = if (showingNext) "Back to today" else "Next day",
                onTitle = openWeek,
                onIcon = actionRunCallback<ToggleDayAction>(),
            )
            when {
                day == null -> WidgetMessage("Open Timetable++ to load your timetable.", openWeek)
                day.lessons.isEmpty() -> WidgetMessage(day.note ?: "No lessons", openWeek)
                else -> LazyColumn {
                    items(day.lessons) { lesson -> LessonRow(lesson, openWeek) }
                }
            }
        }
    }

    @Composable
    private fun LessonRow(lesson: WidgetLesson, open: Intent) {
        val details = listOf("${lesson.start}–${lesson.end}", lesson.place)
            .filter { it.isNotBlank() }
            .joinToString(" · ")
        WidgetRow(color = lesson.color, open = open) {
            Text(
                lesson.subject,
                maxLines = 1,
                style = TextStyle(
                    color = GlanceTheme.colors.onSurface,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Medium,
                ),
            )
            Text(
                details,
                maxLines = 1,
                style = TextStyle(color = GlanceTheme.colors.onSurfaceVariant, fontSize = 12.sp),
            )
        }
    }

    companion object {
        /** Holds today's date while the widget shows the next day instead. */
        val SHOW_NEXT_FOR = stringPreferencesKey("show_next_for")
    }
}

/** Flips a [DayWidget] between today and the next school day. */
class ToggleDayAction : ActionCallback {
    override suspend fun onAction(context: Context, glanceId: GlanceId, parameters: ActionParameters) {
        val today = LocalDate.now().toString()
        updateAppWidgetState(context, glanceId) { state ->
            if (state[DayWidget.SHOW_NEXT_FOR] == today) {
                state.remove(DayWidget.SHOW_NEXT_FOR)
            } else {
                state[DayWidget.SHOW_NEXT_FOR] = today
            }
        }
        DayWidget().update(context, glanceId)
    }
}
