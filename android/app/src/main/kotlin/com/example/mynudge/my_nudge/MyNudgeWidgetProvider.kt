package com.example.mynudge.my_nudge

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Paint
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MyNudgeWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        updateAppWidget(context, appWidgetManager, appWidgetId)
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == "com.example.mynudge.my_nudge.CHECKBOX_CLICK") {
            val appWidgetId = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
            val reminderId = intent.getStringExtra("REMINDER_ID")
            val viewId = intent.getIntExtra("VIEW_ID", -1)
            val titleViewId = intent.getIntExtra("TITLE_VIEW_ID", -1)
            val layoutId = intent.getIntExtra("LAYOUT_ID", R.layout.widget_large)

            if (appWidgetId != AppWidgetManager.INVALID_APPWIDGET_ID && reminderId != null && viewId != -1) {
                // Instantly update the UI to show checked
                val appWidgetManager = AppWidgetManager.getInstance(context)
                val views = RemoteViews(context.packageName, layoutId)
                views.setImageViewResource(viewId, android.R.drawable.checkbox_on_background)
                if (titleViewId != -1) {
                    views.setInt(titleViewId, "setPaintFlags", Paint.STRIKE_THRU_TEXT_FLAG or Paint.ANTI_ALIAS_FLAG)
                }
                appWidgetManager.partiallyUpdateAppWidget(appWidgetId, views)

                // Wait 300ms then fire the Dart callback
                Handler(Looper.getMainLooper()).postDelayed({
                    val backgroundIntent = HomeWidgetBackgroundIntent.getBroadcast(
                        context,
                        Uri.parse("widget://widget/complete?id=$reminderId")
                    )
                    context.sendBroadcast(backgroundIntent)
                }, 300)
            }
        }
    }

    companion object {
        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)

            // Determine layout based on dimensions
            val layoutId = when {
                height < 150 -> R.layout.widget_small
                height < 250 -> R.layout.widget_medium
                else -> R.layout.widget_large
            }

            val views = RemoteViews(context.packageName, layoutId)

            // Setup Theme and Transparency
            val transparency = WidgetConfigureActivity.loadWidgetPref(context, appWidgetId, "transparency", 0)
            val bgColor = when (transparency) {
                1 -> "#80000000" // Semi
                2 -> "#00000000" // Fully Transparent
                else -> "?android:attr/colorBackground"
            }
            // For true dynamic colors, we typically let the XML handle it, but for transparency we can set background tint if supported.
            // A simpler approach is to set the alpha of the root view.
            if (transparency == 1) {
                views.setInt(R.id.widget_root, "setBackgroundColor", Color.parseColor("#B3000000")) // Semi
            } else if (transparency == 2) {
                views.setInt(R.id.widget_root, "setBackgroundColor", Color.TRANSPARENT)
            }

            // Get Data from HomeWidget
            val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            val jsonString = prefs.getString("all_reminders_json", "[]")
            val todayTotal = prefs.getInt("today_total", 0)
            val todayCompleted = prefs.getInt("today_completed", 0)
            val progress = prefs.getFloat("today_progress", 0f)

            // Update Header
            if (layoutId == R.layout.widget_small) {
                val percentage = (progress * 100).toInt()
                views.setTextViewText(R.id.widget_progress_text, "● $percentage%")
            } else {
                val left = todayTotal - todayCompleted
                views.setTextViewText(R.id.widget_progress_text, "● $left Nudges Left")
                
                val percent = (progress * 100).toInt()
                val greeting = getGreeting()
                views.setTextViewText(R.id.widget_title, "$greeting ($percent%)")
            }

            // Parse Reminders
            val jsonArray = JSONArray(jsonString)
            val activeReminders = mutableListOf<JSONObject>()
            for (i in 0 until jsonArray.length()) {
                activeReminders.add(jsonArray.getJSONObject(i))
            }

            val maxItems = when (layoutId) {
                R.layout.widget_small -> 1
                R.layout.widget_medium -> 3
                else -> 6
            }

            if (activeReminders.isEmpty()) {
                views.setViewVisibility(R.id.widget_content, View.GONE)
                views.setViewVisibility(R.id.widget_empty_state, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_content, View.VISIBLE)
                views.setViewVisibility(R.id.widget_empty_state, View.GONE)

                views.removeAllViews(R.id.widget_content)

                for (i in 0 until activeReminders.size) {
                    if (i >= maxItems) break
                    
                    val reminder = activeReminders[i]
                    val reminderId = reminder.getString("id")
                    val title = reminder.getString("title")
                    val status = reminder.optJSONObject("status")?.optString("name") ?: "pending"
                    
                    var timeStr = ""
                    if (reminder.has("date") && !reminder.isNull("date")) {
                        timeStr = "Today"
                    }
                    if (reminder.has("hour") && !reminder.isNull("hour")) {
                        val h = reminder.getInt("hour")
                        val m = reminder.getInt("minute")
                        val ampm = if (h >= 12) "PM" else "AM"
                        val hr12 = if (h % 12 == 0) 12 else h % 12
                        val hrDisplay = if (hr12 == 0) 12 else hr12
                        val minStr = if (m < 10) "0$m" else "$m"
                        timeStr += if (timeStr.isEmpty()) "$hrDisplay:$minStr $ampm" else " • $hrDisplay:$minStr $ampm"
                    }

                    val itemView = RemoteViews(context.packageName, R.layout.widget_list_item)
                    itemView.setTextViewText(R.id.item_title, title)
                    if (timeStr.isEmpty()) {
                        itemView.setViewVisibility(R.id.item_time, View.GONE)
                    } else {
                        itemView.setViewVisibility(R.id.item_time, View.VISIBLE)
                        itemView.setTextViewText(R.id.item_time, timeStr)
                    }

                    if (status == "completed") {
                        itemView.setImageViewResource(R.id.item_checkbox, android.R.drawable.checkbox_on_background)
                        itemView.setInt(R.id.item_title, "setPaintFlags", Paint.STRIKE_THRU_TEXT_FLAG or Paint.ANTI_ALIAS_FLAG)
                    } else {
                        itemView.setImageViewResource(R.id.item_checkbox, android.R.drawable.checkbox_off_background)
                        itemView.setInt(R.id.item_title, "setPaintFlags", Paint.ANTI_ALIAS_FLAG)
                    }

                    // Checkbox Action
                    val checkIntent = Intent(context, MyNudgeWidgetProvider::class.java).apply {
                        action = "com.example.mynudge.my_nudge.CHECKBOX_CLICK"
                        putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                        putExtra("REMINDER_ID", reminderId)
                    }
                    val checkPendingIntent = PendingIntent.getBroadcast(
                        context,
                        reminderId.hashCode(), // Unique ID per reminder
                        checkIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                    )
                    itemView.setOnClickPendingIntent(R.id.item_checkbox, checkPendingIntent)

                    views.addView(R.id.widget_content, itemView)
                }
            }

            // Deep Links
            val dashboardIntent = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("widget://widget/dashboard"))
            views.setOnClickPendingIntent(R.id.widget_progress_text, dashboardIntent)

            val addIntent = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("widget://widget/add"))
            if (layoutId == R.layout.widget_large) {
                views.setOnClickPendingIntent(R.id.widget_add_button, addIntent)
            }
            views.setOnClickPendingIntent(R.id.widget_empty_state, addIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun getGreeting(): String {
            val hour = java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY)
            return when {
                hour < 12 -> "Good Morning ☀️"
                hour < 17 -> "Good Afternoon 🌤️"
                else -> "Good Evening 🌙"
            }
        }
    }
}
