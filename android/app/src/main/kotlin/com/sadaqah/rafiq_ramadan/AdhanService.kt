package com.sadaqah.rafiq_ramadan

import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.ServiceCompat

/** Plays the adhan to its end, whatever other notifications arrive. */
class AdhanService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null
    private var focus: AudioFocusRequest? = null
    private var adhan: Adhan? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null || intent.action == STOP) {
            finish(keepNotification = false)
            return START_NOT_STICKY
        }
        release()
        val adhan = Adhan.from(intent).also { this.adhan = it }
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
        } else {
            0
        }
        ServiceCompat.startForeground(this, adhan.id, AdhanNotifications.playing(this, adhan), type)
        if (runCatching { play() }.isFailure) finish(keepNotification = true)
        return START_NOT_STICKY
    }

    private fun play() {
        // Android 17 silences sound that starts in the background, except alarms.
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            // Speech is not turned down by Android while another notification sounds.
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()
        val player = MediaPlayer().also { this.player = it }
        player.setAudioAttributes(attributes)
        player.setWakeMode(this, PowerManager.PARTIAL_WAKE_LOCK)
        resources.openRawResourceFd(R.raw.adhan).use { player.setDataSource(it.fileDescriptor, it.startOffset, it.length) }
        player.setOnCompletionListener { finish(keepNotification = true) }
        player.setOnErrorListener { _, _, _ ->
            finish(keepNotification = true)
            true
        }
        player.prepare()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attributes)
                .setOnAudioFocusChangeListener(::onFocusChange, handler)
                .build()
                .also { getSystemService(AudioManager::class.java).requestAudioFocus(it) }
        }
        player.start()
    }

    private fun onFocusChange(change: Int) {
        when (change) {
            // The user started something else to listen to.
            AudioManager.AUDIOFOCUS_LOSS -> finish(keepNotification = true)
            // A phone call, or a notification that needs no stop.
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                stopForCall()
                handler.postDelayed(::stopForCall, 1000)
            }
        }
    }

    private fun stopForCall() {
        if (inCall(this)) finish(keepNotification = true)
    }

    private fun finish(keepNotification: Boolean) {
        release()
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        // Shown again without its Stop button.
        if (keepNotification) adhan?.let { AdhanNotifications.show(this, it) }
        adhan = null
        stopSelf()
    }

    private fun release() {
        handler.removeCallbacksAndMessages(null)
        player?.release()
        player = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { getSystemService(AudioManager::class.java).abandonAudioFocusRequest(it) }
        }
        focus = null
    }

    override fun onDestroy() {
        release()
        super.onDestroy()
    }

    companion object {
        const val STOP = "com.sadaqah.rafiq_ramadan.STOP_ADHAN"

        /** Alarms sound even on silent, so silent, vibrate and Do Not Disturb are checked here. */
        fun mayPlay(context: Context): Boolean {
            val audio = context.getSystemService(AudioManager::class.java)
            val filter = context.getSystemService(NotificationManager::class.java).currentInterruptionFilter
            return audio.ringerMode == AudioManager.RINGER_MODE_NORMAL &&
                filter <= NotificationManager.INTERRUPTION_FILTER_ALL &&
                !inCall(context)
        }

        private fun inCall(context: Context) =
            context.getSystemService(AudioManager::class.java).mode != AudioManager.MODE_NORMAL
    }
}
