package com.example.chart_my_cash

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent

class DashboardWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        appWidgetIds.forEach { widgetId ->
            try {
                val views = RemoteViews(context.packageName, R.layout.widget_layout).apply {
                    
                    // Group 1
                    val name1 = widgetData.getString("group_1_name", "--") ?: "--"
                    val progress1 = widgetData.getInt("group_1_progress", 0)
                    val value1 = widgetData.getString("group_1_value", "--") ?: "--"
                    setTextViewText(R.id.tv_group_1_name, name1)
                    setTextViewText(R.id.tv_group_1_value, value1)
                    setProgressBar(R.id.progress_1, 100, progress1.coerceIn(0, 100), false)
                    
                    // Group 2
                    val name2 = widgetData.getString("group_2_name", "--") ?: "--"
                    val progress2 = widgetData.getInt("group_2_progress", 0)
                    val value2 = widgetData.getString("group_2_value", "--") ?: "--"
                    setTextViewText(R.id.tv_group_2_name, name2)
                    setTextViewText(R.id.tv_group_2_value, value2)
                    setProgressBar(R.id.progress_2, 100, progress2.coerceIn(0, 100), false)
                    
                    // Group 3
                    val name3 = widgetData.getString("group_3_name", "--") ?: "--"
                    val progress3 = widgetData.getInt("group_3_progress", 0)
                    val value3 = widgetData.getString("group_3_value", "--") ?: "--"
                    setTextViewText(R.id.tv_group_3_name, name3)
                    setTextViewText(R.id.tv_group_3_value, value3)
                    setProgressBar(R.id.progress_3, 100, progress3.coerceIn(0, 100), false)
                    
                    // Group 4
                    val name4 = widgetData.getString("group_4_name", "--") ?: "--"
                    val progress4 = widgetData.getInt("group_4_progress", 0)
                    val value4 = widgetData.getString("group_4_value", "--") ?: "--"
                    setTextViewText(R.id.tv_group_4_name, name4)
                    setTextViewText(R.id.tv_group_4_value, value4)
                    setProgressBar(R.id.progress_4, 100, progress4.coerceIn(0, 100), false)
                    
                    // Pending Intent for Click (Opens App)
                    val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java
                    )
                    setOnClickPendingIntent(R.id.group_1_container, pendingIntent)
                    setOnClickPendingIntent(R.id.group_2_container, pendingIntent)
                    setOnClickPendingIntent(R.id.group_3_container, pendingIntent)
                    setOnClickPendingIntent(R.id.group_4_container, pendingIntent)
                }
                appWidgetManager.updateAppWidget(widgetId, views)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
}
