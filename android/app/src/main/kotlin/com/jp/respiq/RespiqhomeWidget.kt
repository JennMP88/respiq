package com.jpdev.respiq

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class RespiqHomeWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.respiq_widget).apply {
                val category = widgetData.getString("category", "RespIQ")
                val prompt = widgetData.getString("prompt", "Open RespIQ to sync.")
                setTextViewText(R.id.widget_category, category)
                setTextViewText(R.id.widget_prompt, prompt)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
