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
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log

/**
 * Keeps the app running in the background (lib/src/presence/, PresenceBridge.kt). It does no
 * work of its own: the Dart side carries on because the process stays above the levels where
 * Android blocks its network and freezes it.
 *
 * Two modes:
 * - hold: a foreground service of type dataSync with a notification and a Stop action, while a
 *   send waits for its answer or a receive address was just shared. Capped at the hold's
 *   deadline. When it ends in the background it drops to the linger.
 * - linger: a plain started service, no notification, for the previous-app window.
 *
 * Always started with startService, never startForegroundService: a refused startForeground
 * then leaves no "did not call startForeground" debt, and the service can stay as linger.
 * Runs on the main thread only; PresenceBridge reads [mode].
 */
class HoldService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val capReached = Runnable { onCap() }
    private var holdReason: String? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // A start asked for in onPause can arrive after onResume (a new intent pauses and
        // resumes within milliseconds); taken in front, it would block the next real leave.
        val action = intent?.action
        if ((action == ACTION_HOLD || action == ACTION_LINGER) && PresenceBridge.inFront()) {
            note("start dropped (in front)")
            stopSelf()
            return START_NOT_STICKY
        }
        current = this
        when (action) {
            ACTION_HOLD -> startHold(HoldArgs.from(intent))
            ACTION_STOP -> if (mode == Mode.HOLD) endHold("user") else stopSelf()
            ACTION_LINGER -> startLinger(intent.getLongExtra(EXTRA_CAP_MS, 0L))
            // No intent: a restart the system made; START_NOT_STICKY should prevent it.
            else -> stopSelf()
        }
        return START_NOT_STICKY
    }

    /** Takes or updates the hold; reports started, or refused when Android says no. */
    internal fun startHold(args: HoldArgs) {
        try {
            val notification = notification(args)
            // Types on startForeground exist from API 29; dataSync is the one declared.
            if (Build.VERSION.SDK_INT >= 29) {
                startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: Exception) {
            // Android 12+ refuses a start more than 5 s after the app left the screen; Android 15
            // one past the dataSync time budget.
            note("startForeground refused: ${e.javaClass.simpleName}", warn = true)
            PresenceBridge.holdEvent("refused", args.reason, "error")
            when (mode) {
                Mode.HOLD -> dropToLinger()
                Mode.LINGER -> {} // the running linger keeps its own cap
                Mode.NONE -> lingerOrStop()
            }
            return
        }
        mode = Mode.HOLD
        holdReason = args.reason
        schedule(args.capMs)
        note("hold started (${args.reason})")
        PresenceBridge.holdEvent("started", args.reason, null)
    }

    /** Dart no longer wants the hold, in the background: no event, Dart asked for it. */
    internal fun dropHold() {
        if (mode == Mode.HOLD) dropToLinger()
    }

    /** Dart has paused: only the linger ends; a hold stays until its own end. */
    internal fun release() {
        if (mode == Mode.LINGER) stopSelf()
    }

    private fun endHold(why: String) {
        if (mode != Mode.HOLD) return
        note("hold ended ($why)")
        PresenceBridge.holdEvent("ended", holdReason, why)
        dropToLinger()
    }

    private fun dropToLinger() {
        stopForeground(STOP_FOREGROUND_REMOVE)
        holdReason = null
        mode = Mode.NONE
        lingerOrStop()
    }

    private fun onCap() {
        if (current !== this) return
        when (mode) {
            Mode.HOLD -> endHold("cap")
            else -> stopSelf()
        }
    }

    private fun schedule(capMs: Long) {
        handler.removeCallbacks(capReached)
        handler.postDelayed(capReached, capMs.coerceAtLeast(1_000L))
    }

    /**
     * Android 15+: the dataSync time budget is spent. The service must stop within seconds or
     * the system raises an exception, so this ends fully, with no linger.
     */
    override fun onTimeout(startId: Int, fgsType: Int) {
        if (mode == Mode.HOLD) {
            note("hold ended (limit)")
            PresenceBridge.holdEvent("ended", holdReason, "limit")
        }
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    /**
     * The app was swiped away from Recents. Android ends a process with its task unless it runs
     * a foreground service, and the Flutter engine is gone either way. LEPIC lives in the
     * process and would keep the wallet open with nothing to close it, so the next start could
     * not unlock. The process ends here, in both modes, so a swipe always ends the app.
     */
    override fun onTaskRemoved(rootIntent: Intent?) {
        note("task removed (swiped away), process ends")
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
        super.onTaskRemoved(rootIntent)
        android.os.Process.killProcess(android.os.Process.myPid())
    }

    override fun onDestroy() {
        handler.removeCallbacks(capReached)
        if (current === this) {
            current = null
            mode = Mode.NONE
        }
        note("stopped")
        super.onDestroy()
    }

    private fun notification(args: HoldArgs): Notification {
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val stop = PendingIntent.getService(
            this,
            1,
            Intent(this, HoldService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        // Notification channels exist from API 26; the name follows Dart's words on every start.
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            val manager = getSystemService(NotificationManager::class.java)
            val name = args.channel.ifEmpty { args.title }.ifEmpty { CHANNEL_ID }
            val channel = NotificationChannel(CHANNEL_ID, name, NotificationManager.IMPORTANCE_LOW)
            channel.setShowBadge(false)
            manager?.createNotificationChannel(channel)
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_LOW)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_wallet)
            // Follows the system's light or dark mode at the time the notification is built.
            .setColor(getColor(R.color.notification_accent))
            .setContentTitle(args.title)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setContentIntent(open)
        if (args.text.isNotEmpty()) builder.setContentText(args.text)
        if (args.stop.isNotEmpty()) {
            val icon = Icon.createWithResource(this, R.drawable.ic_stat_wallet)
            builder.addAction(Notification.Action.Builder(icon, args.stop, stop).build())
        }
        // API 31+ delays a foreground service's notification by up to 10 s unless asked not to.
        if (Build.VERSION.SDK_INT >= 31) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.build()
    }

    // --- linger (experiment) ---
    // A plain started service lifts the process to the SERVICE state, above the level where
    // Android 15+ blocks the network 5 s after the app leaves the screen. It does not stop the
    // freezer. A device test keeps or drops this part; to drop it, make lingerOrStop() call
    // stopSelf() and delete the rest of this block and PresenceBridge's linger start.

    private fun startLinger(capMs: Long) {
        if (capMs <= 0L) {
            stopSelf()
            return
        }
        mode = Mode.LINGER
        holdReason = null
        schedule(capMs)
        note("linger started")
    }

    /** After a hold, or instead of a refused one: linger when Dart wants it and the app is away. */
    private fun lingerOrStop() {
        val capMs = PresenceBridge.lingerCapMs()
        if (capMs > 0L && !PresenceBridge.inFront()) startLinger(capMs) else stopSelf()
    }
    // --- end linger ---

    internal enum class Mode(val wire: String) { NONE("none"), LINGER("linger"), HOLD("hold") }

    /** One hold's words and time left, from Dart's setHold. */
    internal class HoldArgs(
        val reason: String,
        val title: String,
        val text: String,
        val stop: String,
        val channel: String,
        val capMs: Long,
    ) {
        fun into(intent: Intent): Intent = intent
            .putExtra(EXTRA_REASON, reason)
            .putExtra(EXTRA_TITLE, title)
            .putExtra(EXTRA_TEXT, text)
            .putExtra(EXTRA_STOP, stop)
            .putExtra(EXTRA_CHANNEL, channel)
            .putExtra(EXTRA_CAP_MS, capMs)

        companion object {
            fun from(intent: Intent) = HoldArgs(
                intent.getStringExtra(EXTRA_REASON) ?: "",
                intent.getStringExtra(EXTRA_TITLE) ?: "",
                intent.getStringExtra(EXTRA_TEXT) ?: "",
                intent.getStringExtra(EXTRA_STOP) ?: "",
                intent.getStringExtra(EXTRA_CHANNEL) ?: "",
                intent.getLongExtra(EXTRA_CAP_MS, 0L),
            )
        }
    }

    companion object {
        private const val TAG = "HoldService"
        private const val CHANNEL_ID = "send_wait"
        private const val NOTIFICATION_ID = 4101
        private const val ACTION_HOLD = "uk.btlabs.btwallet.HOLD"
        private const val ACTION_LINGER = "uk.btlabs.btwallet.LINGER"
        private const val ACTION_STOP = "uk.btlabs.btwallet.HOLD_STOP"
        private const val EXTRA_REASON = "reason"
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_TEXT = "text"
        private const val EXTRA_STOP = "stop"
        private const val EXTRA_CHANNEL = "channel"
        private const val EXTRA_CAP_MS = "capMs"

        /** The running instance; null once it is told to stop. Main thread only. */
        private var current: HoldService? = null

        internal var mode = Mode.NONE
            private set

        /** Starts or updates the hold. False when Android refused before the service ran. */
        internal fun hold(context: Context, args: HoldArgs): Boolean {
            current?.let {
                it.startHold(args)
                return true
            }
            return start(context, args.into(Intent(context, HoldService::class.java).setAction(ACTION_HOLD)))
        }

        internal fun linger(context: Context, capMs: Long) {
            if (current != null) return
            start(context, Intent(context, HoldService::class.java).setAction(ACTION_LINGER).putExtra(EXTRA_CAP_MS, capMs))
        }

        /** A line for logcat and, through the bridge, for the app's log (the support report). */
        internal fun note(text: String, warn: Boolean = false) {
            if (warn) Log.w(TAG, text) else Log.i(TAG, text)
            PresenceBridge.log("service: $text")
        }

        /** The running hold's reason, or null. */
        internal fun holdReason(): String? = current?.holdReason

        internal fun dropHold() {
            current?.dropHold()
        }

        internal fun release() {
            current?.release()
        }

        /** Stops it whatever it does. The caller sends any event. */
        internal fun stop(context: Context) {
            val running = current
            current = null
            mode = Mode.NONE
            running?.handler?.removeCallbacks(running.capReached)
            try {
                context.stopService(Intent(context, HoldService::class.java))
            } catch (e: Exception) {
                note("stop failed: ${e.javaClass.simpleName}", warn = true)
            }
        }

        // Android 8+ refuses startService for an app that is idle in the background.
        private fun start(context: Context, intent: Intent): Boolean = try {
            context.startService(intent)
            true
        } catch (e: Exception) {
            note("start refused: ${e.javaClass.simpleName}", warn = true)
            false
        }
    }
}
