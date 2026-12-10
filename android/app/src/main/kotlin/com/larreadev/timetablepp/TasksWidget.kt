package com.larreadev.timetablepp

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.sp
import androidx.datastore.preferences.core.Preferences
import androidx.glance.GlanceId
import androidx.glance.GlanceTheme
import androidx.glance.LocalContext
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.lazy.LazyColumn
import androidx.glance.appwidget.lazy.items
import androidx.glance.appwidget.provideContent
import androidx.glance.currentState
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import java.time.LocalDate

/**
 * Home-screen widget listing unfinished exams and homework, soonest first.
 * The header's plus button opens the "new event" screen.
 */
class TasksWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { GlanceTheme { Content() } }
    }

    @Composable
    private fun Content() {
        val context = LocalContext.current
        currentState<Preferences>()[HomeWidgets.VERSION] // Redraw on data changes.
        val today = LocalDate.now()
        val data = HomeWidgets.load(context)
        // The app only sends tasks due from the day it last ran; drop any that
        // have passed since.
        val tasks = data?.tasks?.filter { !it.date.isBefore(today) }.orEmpty()
        val openList = HomeWidgets.openIntent(context, HomeWidgets.ROUTE_EVENTS)

        WidgetFrame {
            WidgetHeader(
                title = "Tasks / Exams",
                subtitle = null,
                icon = R.drawable.ic_widget_add,
                iconDescription = "New homework or exam",
                onTitle = openList,
                onIcon = actionStartActivity(
                    HomeWidgets.openIntent(context, HomeWidgets.ROUTE_NEW_TASK),
                ),
            )
            when {
                data == null -> WidgetMessage("Open Timetable++ to load your tasks.", openList)
                tasks.isEmpty() -> WidgetMessage("Nothing due. Enjoy!", openList)
                else -> LazyColumn {
                    items(tasks, itemId = { it.id }) { task -> TaskRow(context, task, today) }
                }
            }
        }
    }

    @Composable
    private fun TaskRow(context: Context, task: WidgetTask, today: LocalDate) {
        val details = listOf(
            HomeWidgets.relativeDate(task.date, today),
            if (task.isExam) "Exam" else "Homework",
            task.subject,
        ).filter { it.isNotBlank() }.joinToString(" · ")
        WidgetRow(
            color = task.color,
            open = HomeWidgets.openIntent(context, HomeWidgets.routeTask(task.id)),
        ) {
            Text(
                task.name,
                maxLines = 1,
                style = TextStyle(
                    color = GlanceTheme.colors.onSurface,
                    fontSize = 14.sp,
                    fontWeight = if (task.isExam) FontWeight.Bold else FontWeight.Medium,
                ),
            )
            Text(
                details,
                maxLines = 1,
                style = TextStyle(color = GlanceTheme.colors.onSurfaceVariant, fontSize = 12.sp),
            )
        }
    }
}
