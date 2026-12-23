package com.sadaqah.rafiq_ramadan

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class RamadanWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val now = System.currentTimeMillis()
        var label = context.getString(R.string.widget_open_app)
        var caption = ""
        var target: Long? = null

        val events = runCatching { JSONArray(widgetData.getString("w.events", "[]") ?: "[]") }
            .getOrDefault(JSONArray())
        for (i in 0 until events.length()) {
            val event = events.getJSONObject(i)
            val time = event.getLong("t")
            if (time > now) {
                label = event.getString("l")
                caption = event.getString("c")
                // 0 means no countdown. Data saved by older versions has no "d" and counts to "t".
                target = event.optLong("d", time).takeIf { it > 0 }
                break
            }
        }

        val progress = runCatching { widgetData.getInt("w.progress", -1) }.getOrDefault(-1)
        val launch = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)

        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.ramadan_widget).apply {
                setTextViewText(R.id.widget_hijri, widgetData.getString("w.hijri", ""))
                setTextViewText(R.id.widget_label, label)
                setTextViewText(R.id.widget_caption, caption)
                setTextViewText(R.id.widget_wird, widgetData.getString("w.wird", ""))

                if (target != null) {
                    val base = SystemClock.elapsedRealtime() + (target - now)
                    setChronometer(R.id.widget_countdown, base, null, true)
                    setChronometerCountDown(R.id.widget_countdown, true)
                    setViewVisibility(R.id.widget_countdown, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.widget_countdown, View.GONE)
                }

                if (progress >= 0) {
                    setProgressBar(R.id.widget_progress, 100, progress, false)
                    setViewVisibility(R.id.widget_progress, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.widget_progress, View.GONE)
                }

                setOnClickPendingIntent(R.id.widget_root, launch)
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
