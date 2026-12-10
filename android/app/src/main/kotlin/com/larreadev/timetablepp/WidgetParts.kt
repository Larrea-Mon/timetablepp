package com.larreadev.timetablepp

import android.content.Intent
import androidx.annotation.DrawableRes
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.action.Action
import androidx.glance.action.clickable
import androidx.glance.appwidget.action.actionStartActivity
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.background
import androidx.glance.color.ColorProvider
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ColumnScope
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle

// Building blocks shared by DayWidget and TasksWidget, so both look alike:
// a rounded frame, a header row, then rows with a hint of the subject colour.

@Composable
fun WidgetFrame(content: @Composable ColumnScope.() -> Unit) {
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .appWidgetBackground()
            .cornerRadius(24.dp)
            .background(GlanceTheme.colors.widgetBackground)
            .padding(horizontal = 12.dp, vertical = 8.dp),
        content = content,
    )
}

/** The top row: a title (with an optional subtitle) and an optional icon button. */
@Composable
fun WidgetHeader(
    title: String,
    subtitle: String?,
    @DrawableRes icon: Int?,
    iconDescription: String,
    onTitle: Intent,
    onIcon: Action,
) {
    Row(
        modifier = GlanceModifier.fillMaxWidth().padding(start = 4.dp, bottom = 4.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Row(
            modifier = GlanceModifier.defaultWeight().clickable(actionStartActivity(onTitle)),
            verticalAlignment = Alignment.Bottom,
        ) {
            Text(
                title,
                maxLines = 1,
                style = TextStyle(
                    color = GlanceTheme.colors.onSurface,
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Medium,
                ),
            )
            if (subtitle != null) {
                Spacer(GlanceModifier.width(8.dp))
                Text(
                    subtitle,
                    maxLines = 1,
                    modifier = GlanceModifier.padding(bottom = 2.dp),
                    style = TextStyle(color = GlanceTheme.colors.onSurfaceVariant, fontSize = 13.sp),
                )
            }
        }
        if (icon != null) {
            Box(
                modifier = GlanceModifier
                    .size(40.dp)
                    .cornerRadius(20.dp)
                    .background(GlanceTheme.colors.secondaryContainer)
                    .clickable(onIcon),
                contentAlignment = Alignment.Center,
            ) {
                Image(
                    provider = ImageProvider(icon),
                    contentDescription = iconDescription,
                    modifier = GlanceModifier.size(24.dp),
                    colorFilter = ColorFilter.tint(GlanceTheme.colors.onSecondaryContainer),
                )
            }
        }
    }
}

/** A list row: a strip of [color] on the left, then [content] stacked. */
@Composable
fun WidgetRow(color: Int?, open: Intent, content: @Composable ColumnScope.() -> Unit) {
    Column(modifier = GlanceModifier.fillMaxWidth().padding(vertical = 3.dp)) {
        Row(
            modifier = GlanceModifier
                .fillMaxWidth()
                .cornerRadius(12.dp)
                .background(GlanceTheme.colors.surface)
                .clickable(actionStartActivity(open))
                .padding(end = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            val strip = if (color == null) GlanceTheme.colors.outline else ColorProvider(Color(color), Color(color))
            Box(GlanceModifier.width(6.dp).height(44.dp).background(strip)) {}
            Spacer(GlanceModifier.width(10.dp))
            Column(
                modifier = GlanceModifier.defaultWeight().padding(vertical = 6.dp),
                content = content,
            )
        }
    }
}

/** A centred note in place of the list, e.g. "No lessons". */
@Composable
fun WidgetMessage(text: String, open: Intent) {
    Box(
        modifier = GlanceModifier.fillMaxSize().clickable(actionStartActivity(open)),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text,
            style = TextStyle(color = GlanceTheme.colors.onSurfaceVariant, fontSize = 14.sp),
        )
    }
}
