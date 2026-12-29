package com.sadaqah.rafiq_ramadan

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject

/**
 * The coming adhans, as planned by the app. Android plays one notification sound at a
 * time, so an adhan that is a notification's sound stops when any other notification
 * arrives. [AdhanService] plays it instead.
 */
object AdhanSchedule {

    private const val PREFS = "adhan_schedule"
    private const val ITEMS = "items"

    /** Replaces the schedule with [json]: a list of {id, at, title, body, payload, channel, stop}. */
    fun save(context: Context, json: String) {
        prefs(context).edit().putString(ITEMS, json).apply()
        arm(context)
    }

    /** Takes out everything due by now, returning the latest of it, and sets the next alarm. */
    fun takeDue(context: Context): JSONObject? {
        val now = System.currentTimeMillis()
        val (due, coming) = items(context).partition { it.getLong("at") <= now }
        save(context, JSONArray(coming).toString())
        return due.maxByOrNull { it.getLong("at") }
    }

    private fun arm(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val alarm = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, AdhanReceiver::class.java).setAction(AdhanReceiver.PLAY),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val next = items(context).minOfOrNull { it.getLong("at") }
        if (next == null) {
            alarms.cancel(alarm)
        } else if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, alarm)
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, alarm)
        }
    }

    private fun items(context: Context): List<JSONObject> {
        val list = runCatching { JSONArray(prefs(context).getString(ITEMS, "[]")) }.getOrDefault(JSONArray())
        return List(list.length()) { list.getJSONObject(it) }
    }

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}

class AdhanReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        // After a restart or an update only the alarm has to be set again; what was missed stays missed.
        val item = AdhanSchedule.takeDue(context)
        if (intent.action != PLAY || item == null) return
        val adhan = Adhan.from(item)
        if (!AdhanNotifications.allowed(context, adhan)) return
        if (!AdhanService.mayPlay(context)) {
            AdhanNotifications.show(context, adhan)
            return
        }
        try {
            ContextCompat.startForegroundService(context, adhan.toIntent(context))
        } catch (_: IllegalStateException) {
            // Without the exact alarm permission Android may refuse to start the service.
            AdhanNotifications.showWithSound(context, adhan)
        }
    }

    companion object {
        const val PLAY = "com.sadaqah.rafiq_ramadan.PLAY_ADHAN"
    }
}
