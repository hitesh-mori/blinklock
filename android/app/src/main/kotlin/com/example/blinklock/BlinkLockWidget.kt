package com.example.blinklock

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class BlinkLockWidget : HomeWidgetProvider() {

    companion object {
        private const val TAG = "BlinkLockWidget"
        const val ACTION_START_MONITORING = "com.example.blinklock.START_MONITORING"
        const val ACTION_STOP_MONITORING = "com.example.blinklock.STOP_MONITORING"
        
        // Public method for service to update widget
        fun updateWidgetFromService(context: Context) {
            try {
                val widgetData = es.antonborri.home_widget.HomeWidgetPlugin.getData(context)
                val appWidgetManager = AppWidgetManager.getInstance(context)
                val componentName = ComponentName(context, BlinkLockWidget::class.java)
                val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
                
                val widget = BlinkLockWidget()
                widget.onUpdate(context, appWidgetManager, appWidgetIds, widgetData)
                Log.d(TAG, "Widget updated from service")
            } catch (e: Exception) {
                Log.e(TAG, "Error updating widget from service", e)
            }
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            try {
                Log.d(TAG, "Updating widget $widgetId")
                val views = RemoteViews(context.packageName, R.layout.widget_layout)
                
                // Safe data access
                val isMonitoring = try { 
                    widgetData.getBoolean("isMonitoring", false) 
                } catch (e: Exception) { 
                    Log.e(TAG, "Error reading isMonitoring", e)
                    false 
                }
                
                val mode = try { 
                    widgetData.getString("mode", "--") ?: "--"
                } catch (e: Exception) { "--" }
                
                val threshold = try { 
                    widgetData.getString("threshold", "--") ?: "--"
                } catch (e: Exception) { "--" }
                
                val alarm = try { 
                    widgetData.getString("alarm", "Default") ?: "Default"
                } catch (e: Exception) { "Default" }
                
                // Status
                try {
                    views.setTextViewText(R.id.widget_status, if (isMonitoring) "ACTIVE" else "INACTIVE")
                    val statusColor = if (isMonitoring) Color.parseColor("#4CAF50") else Color.parseColor("#9E9E9E")
                    views.setTextColor(R.id.widget_status, statusColor)
                } catch (e: Exception) {
                    Log.e(TAG, "Error setting status", e)
                }
                
                // Fields
                try {
                    views.setTextViewText(R.id.widget_mode, mode)
                    views.setTextViewText(R.id.widget_threshold, threshold)
                    views.setTextViewText(R.id.widget_alarm, alarm)
                } catch (e: Exception) {
                    Log.e(TAG, "Error setting fields", e)
                }
                
                // Timer
                try {
                    val sessionStart = try {
                        widgetData.getLong("session_start", 0L)
                    } catch (e1: Exception) {
                        try {
                            widgetData.getInt("session_start", 0).toLong()
                        } catch (e2: Exception) { 0L }
                    }

                    if (isMonitoring && sessionStart > 0L) {
                        val durationMinutes = (System.currentTimeMillis() - sessionStart) / 60000
                        views.setTextViewText(R.id.widget_timer, "${durationMinutes}m")
                    } else {
                        views.setTextViewText(R.id.widget_timer, "--")
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "Error setting timer", e)
                    views.setTextViewText(R.id.widget_timer, "--")
                }
                
                // Button - different actions based on state
                try {
                    if (isMonitoring) {
                        // STOP - can be done directly
                        views.setTextViewText(R.id.widget_button, "STOP MONITORING")
                        val stopIntent = Intent(context, BlinkLockWidget::class.java).apply {
                            action = ACTION_STOP_MONITORING
                        }
                        val stopPendingIntent = PendingIntent.getBroadcast(
                            context, 1, stopIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        views.setOnClickPendingIntent(R.id.widget_button, stopPendingIntent)
                    } else {
                        // START - open app with auto-start flag
                        views.setTextViewText(R.id.widget_button, "START MONITORING")
                        val startIntent = Intent(context, MainActivity::class.java).apply {
                            action = ACTION_START_MONITORING
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                        }
                        val startPendingIntent = PendingIntent.getActivity(
                            context, 2, startIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        views.setOnClickPendingIntent(R.id.widget_button, startPendingIntent)
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "Error setting button", e)
                }
                
                appWidgetManager.updateAppWidget(widgetId, views)
                Log.d(TAG, "Widget $widgetId updated (isMonitoring: $isMonitoring)")
                
            } catch (e: Exception) {
                Log.e(TAG, "Critical error updating widget $widgetId", e)
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        
        when (intent.action) {
            ACTION_STOP_MONITORING -> {
                try {
                    Log.d(TAG, "Received ACTION_STOP_MONITORING")
                    
                    // Stop the service
                    val stopIntent = Intent(context, EyeGuardService::class.java).apply {
                        action = EyeGuardService.ACTION_STOP
                    }
                    context.startService(stopIntent)
                    
                    // Update widget data
                    val widgetData = try {
                        es.antonborri.home_widget.HomeWidgetPlugin.getData(context)
                    } catch (e: Exception) {
                        context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
                    }
                    
                    widgetData.edit().apply {
                        putBoolean("isMonitoring", false)
                        putLong("session_start", 0L)
                        apply()
                    }
                    
                    // Refresh widget immediately
                    val appWidgetManager = AppWidgetManager.getInstance(context)
                    val componentName = ComponentName(context, BlinkLockWidget::class.java)
                    val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)
                    onUpdate(context, appWidgetManager, appWidgetIds, widgetData)
                    
                    Log.d(TAG, "Service stopped from widget")
                    
                } catch (e: Exception) {
                    Log.e(TAG, "Error stopping from widget", e)
                }
            }
        }
    }
}
