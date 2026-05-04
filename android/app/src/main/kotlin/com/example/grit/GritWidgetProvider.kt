package com.example.grit

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

class GritWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            val completed = prefs.getInt("completed_count", 0)
            val total = prefs.getInt("total_count", 0)
            val dateLabel = prefs.getString("date_label", "") ?: ""

            val views = RemoteViews(context.packageName, R.layout.grit_widget)
            views.setTextViewText(
                R.id.widget_date,
                dateLabel,
            )
            views.setTextViewText(
                R.id.widget_progress_text,
                if (total == 0) "—" else "$completed / $total",
            )
            views.setTextViewText(
                R.id.widget_label,
                if (total == 0) "Open app to add habits" else "habits today",
            )
            val progress = if (total == 0) 0 else (completed * 100 / total)
            views.setProgressBar(R.id.widget_progress_bar, 100, progress, false)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
