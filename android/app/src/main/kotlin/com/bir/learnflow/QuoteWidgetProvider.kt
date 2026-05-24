package com.bir.learnflow

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.util.Log
import android.widget.RemoteViews

class QuoteWidgetProvider : AppWidgetProvider() {

    companion object {
        private const val PREFS_NAME = "HomeWidgetPreferences"
    }

    override fun onUpdate(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { widgetId -> updateWidget(context, appWidgetManager, widgetId) }
    }

    private fun updateWidget(context: Context, appWidgetManager: AppWidgetManager, widgetId: Int) {
        try {
            val views =
                    RemoteViews("com.bir.learnflow", R.layout.quote_widget_layout).apply {

                        // Get widget data
                        val widgetData =
                                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        
                        val quoteText = widgetData.getString("quote", "The expert in anything was once a beginner.") ?: "The expert in anything was once a beginner."
                        val quoteAuthor = widgetData.getString("quote_author", "HELEN HAYES") ?: "HELEN HAYES"

                        // Set texts
                        setTextViewText(R.id.quote_text, quoteText)
                        setTextViewText(R.id.quote_author, quoteAuthor.uppercase())

                        // Set up click listener to open app
                        val openAppIntent = Intent(context, MainActivity::class.java).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                        }
                        val openAppPendingIntent = PendingIntent.getActivity(
                                context,
                                3,
                                openAppIntent,
                                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        setOnClickPendingIntent(R.id.widget_root, openAppPendingIntent)
                    }

            appWidgetManager.updateAppWidget(widgetId, views)
            Log.d("QuoteWidget", "Widget $widgetId updated successfully")
        } catch (e: Exception) {
            Log.e("QuoteWidget", "Error updating widget $widgetId: ${e.message}")
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val appWidgetManager = AppWidgetManager.getInstance(context)
        val component = ComponentName(context, QuoteWidgetProvider::class.java)
        val ids = appWidgetManager.getAppWidgetIds(component)
        onUpdate(context, appWidgetManager, ids)
    }

    override fun onAppWidgetOptionsChanged(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
            newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        updateWidget(context, appWidgetManager, appWidgetId)
    }
}
