// SPDX-License-Identifier: Apache-2.0
package uk.btlabs.btwallet

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log

/**
 * Keeps the app running in the background while a send waits for the recipient's answer
 * (lib/src/send_wait.dart): a foreground service of type dataSync with the notification
 * "Waiting for payment answer". It does no work of its own: the wallet's collect loop in Dart
 * carries on because the process stays in the foreground.
 *
 * MainActivity starts it as the app leaves the front (onPause, while the activity is still
 * visible: Android 12+ refuses a start from the background) and stops it when the app comes
 * back, when Dart says nothing waits, when the task is swiped away, at its cap, and at the
 * Android 15 dataSync time limit (onTimeout).
 */
class SendWaitService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val cap = Runnable {
        Log.i(TAG, "cap reached, stopping")
        stopSelf()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val title = intent?.getStringExtra(EXTRA_TITLE) ?: "Waiting for payment answer"
        val text = intent?.getStringExtra(EXTRA_TEXT) ?: ""
        val channelName = intent?.getStringExtra(EXTRA_CHANNEL) ?: title
        val capMs = intent?.getLongExtra(EXTRA_CAP_MS, DEFAULT_CAP_MS) ?: DEFAULT_CAP_MS
        try {
            val notification = notification(title, text, channelName)
            if (Build.VERSION.SDK_INT >= 29) {
                startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: Exception) {
            // Android 12+ refuses a start from the background, Android 15 one past the
            // dataSync time limit: the app falls back to the time the system gives it.
            Log.w(TAG, "startForeground refused: ${e.javaClass.simpleName}")
            stopSelf()
            return START_NOT_STICKY
        }
        running = true
        handler.removeCallbacks(cap)
        handler.postDelayed(cap, capMs.coerceIn(60_000L, DEFAULT_CAP_MS))
        Log.i(TAG, "started")
        return START_NOT_STICKY
    }

    /** Android 15+: the dataSync time limit is reached. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        Log.i(TAG, "time limit reached, stopping")
        stopSelf()
    }

    /** The app was swiped away: its Flutter engine is gone, nothing collects any more. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        stopSelf()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        handler.removeCallbacks(cap)
        running = false
        Log.i(TAG, "stopped")
        super.onDestroy()
    }

    private fun notification(title: String, text: String, channelName: String): Notification {
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            val manager = getSystemService(NotificationManager::class.java)
            val channel = NotificationChannel(CHANNEL_ID, channelName, NotificationManager.IMPORTANCE_LOW)
            channel.setShowBadge(false)
            manager?.createNotificationChannel(channel)
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_LOW)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_wallet)
            .setContentTitle(title)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setContentIntent(open)
        if (text.isNotEmpty()) builder.setContentText(text)
        if (Build.VERSION.SDK_INT >= 31) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.build()
    }

    companion object {
        private const val TAG = "SendWait"
        private const val CHANNEL_ID = "send_wait"
        private const val NOTIFICATION_ID = 4101
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_TEXT = "text"
        private const val EXTRA_CHANNEL = "channel"
        private const val EXTRA_CAP_MS = "capMs"
        private const val DEFAULT_CAP_MS = 30L * 60 * 1000

        /** The service holds the app in the foreground now. */
        @Volatile
        var running = false
            private set

        /** Starts it; false when Android refused (the app is already in the background). */
        fun start(context: Context, title: String?, text: String?, channel: String?, capMs: Long?): Boolean {
            val intent = Intent(context, SendWaitService::class.java)
                .putExtra(EXTRA_TITLE, title)
                .putExtra(EXTRA_TEXT, text)
                .putExtra(EXTRA_CHANNEL, channel)
                .putExtra(EXTRA_CAP_MS, capMs ?: DEFAULT_CAP_MS)
            return try {
                if (Build.VERSION.SDK_INT >= 26) context.startForegroundService(intent) else context.startService(intent)
                true
            } catch (e: Exception) {
                Log.w(TAG, "start refused: ${e.javaClass.simpleName}")
                false
            }
        }

        fun stop(context: Context) {
            try {
                context.stopService(Intent(context, SendWaitService::class.java))
            } catch (e: Exception) {
                Log.w(TAG, "stop failed: ${e.javaClass.simpleName}")
            }
        }
    }
}
