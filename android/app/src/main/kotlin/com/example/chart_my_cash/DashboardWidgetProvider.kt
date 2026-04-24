package com.example.chart_my_cash

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.os.Build
import android.widget.RemoteViews
import com.example.biz_wallet.R

/**
 * Home screen widget provider.
 * Reads data from "HomeWidgetPreferences" SharedPreferences, which is the same
 * file written by the home_widget Flutter plugin (HomeWidgetPlugin.PREFERENCES).
 */
class DashboardWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        val widgetData = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)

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

                    // PendingIntent that opens the main activity on widget tap
                    val intent = Intent(context, MainActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    }
                    val piFlags = if (Build.VERSION.SDK_INT >= 23)
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    else
                        PendingIntent.FLAG_UPDATE_CURRENT
                    val pendingIntent = PendingIntent.getActivity(context, 0, intent, piFlags)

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

