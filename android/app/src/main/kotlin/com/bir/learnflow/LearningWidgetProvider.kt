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

class LearningWidgetProvider : AppWidgetProvider() {

    companion object {
        private const val ACTION_COMPLETE_TASK = "com.bir.learnflow.COMPLETE_TASK"
        private const val ACTION_OPEN_APP = "com.bir.learnflow.OPEN_APP"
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
            // Use original layout
            val views =
                    RemoteViews("com.bir.learnflow", R.layout.widget_layout).apply {

                        // Get widget data
                        val widgetData =
                                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        val task = widgetData.getString("daily_task", "") ?: ""
                        val isDone = widgetData.getBoolean("daily_task_done", false)
                        val xp = widgetData.getInt("xp", 0)
                        val streak = widgetData.getInt("streak", 1)

                        // Set original text elements
                        try {
                            setTextViewText(R.id.widget_streak, "🔥 $streak")
                            setTextViewText(R.id.widget_xp, "⚡ $xp XP")

                            // Set task information with original status
                            if (task.isNotEmpty()) {
                                setTextViewText(R.id.widget_task, task)
                                setTextViewText(
                                        R.id.widget_status,
                                        if (isDone) "✅ Completed" else "🚀 In Progress"
                                )
                            } else {
                                val quote = widgetData.getString("quote", "Define your focus")
                                setTextViewText(R.id.widget_task, quote)
                                setTextViewText(R.id.widget_status, "Daily Inspiration ✨")
                            }
                        } catch (e: Exception) {
                            Log.w("LearningWidget", "Some views not found in layout: ${e.message}")
                        }

                        // Set up original click listeners
                        setupClickListeners(context, this)
                    }

            appWidgetManager.updateAppWidget(widgetId, views)
            Log.d("LearningWidget", "Widget $widgetId updated successfully")
        } catch (e: Exception) {
            Log.e("LearningWidget", "Error updating widget $widgetId: ${e.message}")
        }
    }

    private fun setupClickListeners(context: Context, views: RemoteViews) {
        try {
            // Open app button
            val openAppIntent =
                    Intent(context, MainActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    }
            val openAppPendingIntent =
                    PendingIntent.getActivity(
                            context,
                            1,
                            openAppIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )

            // Set click on widget root
            views.setOnClickPendingIntent(R.id.widget_root, openAppPendingIntent)
        } catch (e: Exception) {
            Log.e("LearningWidget", "Click listener setup failed: ${e.message}")
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        when (intent.action) {
            ACTION_COMPLETE_TASK -> {
                handleCompleteTask(context)
            }
            ACTION_OPEN_APP -> {
                handleOpenApp(context)
            }
            else -> {
                // Handle standard widget update
                val appWidgetManager = AppWidgetManager.getInstance(context)
                val component = ComponentName(context, LearningWidgetProvider::class.java)
                val ids = appWidgetManager.getAppWidgetIds(component)
                onUpdate(context, appWidgetManager, ids)
            }
        }
    }

    private fun handleCompleteTask(context: Context) {
        try {
            val widgetData = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val isDone = widgetData.getBoolean("daily_task_done", false)

            if (!isDone) {
                // Mark task as completed with XP reward
                widgetData
                        .edit()
                        .putBoolean("daily_task_done", true)
                        .putInt("xp", widgetData.getInt("xp", 0) + 50)
                        .apply()

                Log.i("LearningWidget", "Task completed from widget (+50 XP)")

                // Refresh all widgets
                val appWidgetManager = AppWidgetManager.getInstance(context)
                val component = ComponentName(context, LearningWidgetProvider::class.java)
                val ids = appWidgetManager.getAppWidgetIds(component)
                onUpdate(context, appWidgetManager, ids)
            }
        } catch (e: Exception) {
            Log.e("LearningWidget", "Error completing task: ${e.message}")
        }
    }

    private fun handleOpenApp(context: Context) {
        try {
            val openAppIntent =
                    Intent(context, MainActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    }
            context.startActivity(openAppIntent)
        } catch (e: Exception) {
            Log.e("LearningWidget", "Error opening app: ${e.message}")
        }
    }

    override fun onAppWidgetOptionsChanged(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
            newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)

        // Handle widget resize
        updateWidget(context, appWidgetManager, appWidgetId)
    }
}
