package com.onelinkwallet.qibla

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import android.util.Log

class PrayerWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_layout)

            val prayerName = widgetData.getString("prayer_name", "PRAYER")
            val prayerTime = widgetData.getString("prayer_time", "--:--")
            
            // home_widget stores ints/longs interchangeably based on size.
            // We use getLong to safely read the timestamp.
            var timestamp = widgetData.getLong("prayer_timestamp", 0L)
            
            if (timestamp == 0L) {
                // Check if it was saved generically as INT instead of LONG just in case
                timestamp = widgetData.getInt("prayer_timestamp", 0).toLong()
            }

            views.setTextViewText(R.id.prayer_name_text, prayerName ?: "PRAYER")
            views.setTextViewText(R.id.prayer_time_text, prayerTime ?: "--:--")

            if (timestamp > 0) {
                // Enable countdown chronometer in native XML matching the exact timestamp
                views.setChronometer(R.id.prayer_countdown, timestamp, "In %s", true)
            } else {
                views.setTextViewText(R.id.prayer_countdown, "")
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
