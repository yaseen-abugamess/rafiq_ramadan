package com.sadaqah.rafiq_ramadan

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import androidx.core.app.NotificationChannelCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONObject

data class Adhan(
    val id: Int,
    val title: String,
    val body: String,
    val payload: String,
    val channel: String,
    val stop: String,
) {
    fun toIntent(context: Context): Intent = Intent(context, AdhanService::class.java)
        .putExtra("id", id)
        .putExtra("title", title)
        .putExtra("body", body)
        .putExtra("payload", payload)
        .putExtra("channel", channel)
        .putExtra("stop", stop)

    companion object {
        fun from(item: JSONObject) = Adhan(
            id = item.getInt("id"),
            title = item.getString("title"),
            body = item.getString("body"),
            payload = item.getString("payload"),
            channel = item.getString("channel"),
            stop = item.getString("stop"),
        )

        fun from(intent: Intent) = Adhan(
            id = intent.getIntExtra("id", 0),
            title = intent.getStringExtra("title").orEmpty(),
            body = intent.getStringExtra("body").orEmpty(),
            payload = intent.getStringExtra("payload").orEmpty(),
            channel = intent.getStringExtra("channel").orEmpty(),
            stop = intent.getStringExtra("stop").orEmpty(),
        )
    }
}

object AdhanNotifications {

    /** Has no sound of its own: [AdhanService] plays the adhan. */
    private const val CHANNEL = "adhan_player"

    /** Plays the adhan as the notification's sound, for when the service cannot run. */
    private const val SOUND_CHANNEL = "adhan_2"

    /** False when the user turned off the app's notifications, or only the adhan's. */
    fun allowed(context: Context, adhan: Adhan): Boolean {
        val manager = NotificationManagerCompat.from(context)
        manager.createNotificationChannel(channel(CHANNEL, adhan).setSound(null, null).build())
        val importance = manager.getNotificationChannelCompat(CHANNEL)?.importance
        return manager.areNotificationsEnabled() && importance != NotificationManager.IMPORTANCE_NONE
    }

    fun show(context: Context, adhan: Adhan) = post(context, adhan, build(context, adhan))

    fun showWithSound(context: Context, adhan: Adhan) {
        val sound = Uri.parse("${ContentResolver.SCHEME_ANDROID_RESOURCE}://${context.packageName}/raw/adhan")
        val attributes = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION).build()
        NotificationManagerCompat.from(context)
            .createNotificationChannel(channel(SOUND_CHANNEL, adhan).setSound(sound, attributes).build())
        post(context, adhan, build(context, adhan, SOUND_CHANNEL))
    }

    /** The notification shown while the adhan plays, with a button to stop it. */
    fun playing(context: Context, adhan: Adhan): Notification {
        val stop = PendingIntent.getService(
            context,
            0,
            Intent(context, AdhanService::class.java).setAction(AdhanService.STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return builder(context, adhan, CHANNEL)
            .addAction(0, adhan.stop, stop)
            .setDeleteIntent(stop)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    private fun build(context: Context, adhan: Adhan, channel: String = CHANNEL) =
        builder(context, adhan, channel).build()

    private fun builder(context: Context, adhan: Adhan, channel: String): NotificationCompat.Builder {
        // The same intent as flutter_local_notifications sends, so that a tap opens the right page.
        val open = context.packageManager.getLaunchIntentForPackage(context.packageName)!!
            .setAction("SELECT_NOTIFICATION")
            .putExtra("notificationId", adhan.id)
            .putExtra("payload", adhan.payload)
        return NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_stat_notify)
            .setContentTitle(adhan.title)
            .setContentText(adhan.body)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setOnlyAlertOnce(true)
            .setAutoCancel(true)
            .setContentIntent(
                PendingIntent.getActivity(
                    context,
                    adhan.id,
                    open,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
    }

    private fun channel(id: String, adhan: Adhan) =
        NotificationChannelCompat.Builder(id, NotificationManagerCompat.IMPORTANCE_HIGH)
            .setName(adhan.channel)
            .setVibrationEnabled(true)

    private fun post(context: Context, adhan: Adhan, notification: Notification) {
        try {
            NotificationManagerCompat.from(context).notify(adhan.id, notification)
        } catch (_: SecurityException) {
            // The notification permission was taken back.
        }
    }
}
