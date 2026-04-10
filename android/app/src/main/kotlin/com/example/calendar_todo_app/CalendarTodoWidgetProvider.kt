package com.example.calendar_todo_app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import android.app.PendingIntent
import android.content.Intent
import android.view.View
import org.json.JSONArray
import com.example.calendar_todo_app.R
import java.text.SimpleDateFormat
import java.util.*

class CalendarTodoWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onEnabled(context: Context) {
    }

    override fun onDisabled(context: Context) {
    }

    companion object {
        private const val PREFS_NAME = "FlutterSharedPreferences"
        private const val KEY_EVENTS = "flutter.events"
        private const val KEY_TASKS = "flutter.tasks"
        private const val KEY_SELECTED_DATE = "flutter.selectedDate"

        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs: SharedPreferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            val eventsJson = prefs.getString(KEY_EVENTS, "[]") ?: "[]"
            val tasksJson = prefs.getString(KEY_TASKS, "[]") ?: "[]"
            val selectedDate = prefs.getString(KEY_SELECTED_DATE, getCurrentDateString()) ?: getCurrentDateString()

            val views = RemoteViews(context.packageName, R.layout.widget_calendar_todo)

            views.setTextViewText(R.id.selected_date, selectedDate)

            val events = parseEvents(eventsJson)
            val eventsText = if (events.isEmpty()) {
                "No events"
            } else {
                events.take(3).joinToString("\n") { it.title }
            }
            views.setTextViewText(R.id.events_list, eventsText)

            val tasks = parseTasks(tasksJson)
            updateTaskViews(views, tasks)

            val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.calendar_section, pendingIntent)
            views.setOnClickPendingIntent(R.id.tasks_section, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun updateTaskViews(views: RemoteViews, tasks: List<TaskData>) {
            val task1Container = R.id.task_1
            val task1Checkbox = R.id.task_1_checkbox
            val task1Title = R.id.task_1_title
            
            val task2Container = R.id.task_2
            val task2Checkbox = R.id.task_2_checkbox
            val task2Title = R.id.task_2_title
            
            val task3Container = R.id.task_3
            val task3Checkbox = R.id.task_3_checkbox
            val task3Title = R.id.task_3_title

            if (tasks.isNotEmpty()) {
                val task = tasks[0]
                views.setViewVisibility(task1Container, View.VISIBLE)
                views.setTextViewText(task1Title, if (task.isCompleted) "✓ ${task.title}" else task.title)
            } else {
                views.setViewVisibility(task1Container, View.GONE)
            }

            if (tasks.size > 1) {
                val task = tasks[1]
                views.setViewVisibility(task2Container, View.VISIBLE)
                views.setTextViewText(task2Title, if (task.isCompleted) "✓ ${task.title}" else task.title)
            } else {
                views.setViewVisibility(task2Container, View.GONE)
            }

            if (tasks.size > 2) {
                val task = tasks[2]
                views.setViewVisibility(task3Container, View.VISIBLE)
                views.setTextViewText(task3Title, if (task.isCompleted) "✓ ${task.title}" else task.title)
            } else {
                views.setViewVisibility(task3Container, View.GONE)
            }
        }

        private fun parseEvents(json: String): List<EventData> {
            return try {
                val array = JSONArray(json)
                (0 until array.length()).map { i ->
                    val obj = array.getJSONObject(i)
                    EventData(
                        title = obj.optString("title", ""),
                        date = obj.optString("date", "")
                    )
                }
            } catch (e: Exception) {
                emptyList()
            }
        }

        private fun parseTasks(json: String): List<TaskData> {
            return try {
                val array = JSONArray(json)
                (0 until array.length()).map { i ->
                    val obj = array.getJSONObject(i)
                    TaskData(
                        id = obj.optString("id", ""),
                        title = obj.optString("title", ""),
                        isCompleted = obj.optBoolean("isCompleted", false)
                    )
                }
            } catch (e: Exception) {
                emptyList()
            }
        }

        private fun getCurrentDateString(): String {
            val sdf = SimpleDateFormat("MMM dd, yyyy", Locale.getDefault())
            return sdf.format(Date())
        }
    }
}

data class EventData(val title: String, val date: String)
data class TaskData(val id: String, val title: String, val isCompleted: Boolean)
