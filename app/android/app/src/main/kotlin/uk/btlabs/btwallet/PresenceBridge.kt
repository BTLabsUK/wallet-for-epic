// SPDX-License-Identifier: Apache-2.0
package uk.btlabs.btwallet

import android.app.Activity
import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The platform side of lib/src/presence/: network state and the background holds, on
 * `epic_wallet/presence` (methods) and `epic_wallet/presence/events` (events).
 *
 * One per process. The network callback is registered once and never removed, so it survives
 * activity and engine recreation. Everything runs on the main thread: network callbacks
 * arrive on a system thread and are posted here.
 *
 * MainActivity calls [attach] with each engine, [detach] when it goes, and [onPause] /
 * [onResume]. The hold or linger starts in onPause because Android 12+ allows a foreground
 * service start only while the app is visible or within 5 s of leaving.
 */
object PresenceBridge {
    private const val TAG = "Presence"
    private val main = Handler(Looper.getMainLooper())

    private var activity: Activity? = null
    private var methods: MethodChannel? = null
    private var events: EventChannel? = null
    private var sink: EventChannel.EventSink? = null

    // --- wants, set by Dart ---
    private var lingerWanted = false
    private var lingerCap = 0L
    private var holdWant: Want? = null

    /** A hold Dart wants; [deadline] on the elapsedRealtime clock, so sleep counts. */
    private class Want(
        val reason: String,
        val title: String,
        val text: String,
        val stop: String,
        val channel: String,
        val deadline: Long,
    ) {
        fun args(leftMs: Long) = HoldService.HoldArgs(reason, title, text, stop, channel, leftMs)
    }

    /** One start per pause: onPause may run again before onResume. */
    private var leftThisPause = false

    // --- network ---
    private var watching = false
    private var current: Network? = null
    private var currentKind = "unknown"
    private var blocked = false
    private var sentLink = ""
    private var sentKind = ""
    private var sentNetwork = ""

    fun attach(activity: Activity, messenger: BinaryMessenger) {
        leave()
        this.activity = activity
        watch(activity.applicationContext)
        methods = MethodChannel(messenger, "epic_wallet/presence").also {
            it.setMethodCallHandler { call, result -> handle(call, result) }
        }
        events = EventChannel(messenger, "epic_wallet/presence/events").also {
            it.setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    sink = events
                    // Lines written while Dart was not listening (the engine starting, or gone).
                    val waiting = backlog.toList()
                    backlog.clear()
                    waiting.forEach { events.success(it) }
                }

                override fun onCancel(arguments: Any?) {
                    sink = null
                }
            })
        }
    }

    /**
     * Leaves the channels when [owner] is the attached activity: a recreated activity may have
     * attached already. The network callback and the service stay. Safe more than once.
     */
    fun detach(owner: Activity) {
        if (activity === owner) leave()
    }

    private fun leave() {
        methods?.setMethodCallHandler(null)
        methods = null
        events?.setStreamHandler(null)
        events = null
        sink = null
        activity = null
    }

    fun onPause(context: Context) {
        if (leftThisPause) return
        leftThisPause = true
        val want = holdWant
        val left = want?.let { it.deadline - SystemClock.elapsedRealtime() } ?: 0L
        if (want != null && left > 0L) {
            log("activity paused: hold ${want.reason} asked, ${left / 1000} s left")
            startHold(context, want, left)
        } else if (lingerWanted && lingerCap > 0L) {
            log("activity paused: linger ${lingerCap / 1000} s asked")
            HoldService.linger(context, lingerCap)
        } else {
            log("activity paused: no hold, no linger")
        }
    }

    fun onResume(context: Context) {
        leftThisPause = false
        val mode = HoldService.mode
        if (mode == HoldService.Mode.NONE) return
        val reason = HoldService.holdReason()
        log("activity resumed: service ${mode.wire} stopped")
        HoldService.stop(context)
        if (mode == HoldService.Mode.HOLD) holdEvent("ended", reason, "front")
    }

    /** The activity ends: its engine goes, and the process with it (MainActivity.onDestroy). */
    fun onFinish(context: Context) {
        HoldService.stop(context)
    }

    internal fun lingerCapMs(): Long = if (lingerWanted) lingerCap else 0L

    internal fun inFront(): Boolean =
        (activity as? LifecycleOwner)?.lifecycle?.currentState?.isAtLeast(Lifecycle.State.RESUMED) == true

    internal fun holdEvent(state: String, reason: String?, why: String?) {
        val event = mutableMapOf<String, Any>("event" to "hold", "state" to state)
        if (reason != null) event["reason"] = reason
        if (why != null) event["why"] = why
        send(event)
    }

    /** Lines kept while no Dart listens, oldest dropped past [BACKLOG]. */
    private val backlog = ArrayDeque<Map<String, Any>>()
    private const val BACKLOG = 20

    /**
     * A line for the app's log (`{event: log, text, atMs}`): the service's and the activity's
     * steps, which logcat alone would hold. [atMs] is the wall clock when it happened.
     */
    internal fun log(text: String) {
        val event = mapOf<String, Any>("event" to "log", "text" to text, "atMs" to System.currentTimeMillis())
        if (Looper.myLooper() == Looper.getMainLooper()) {
            keep(event)
        } else {
            main.post { keep(event) }
        }
    }

    private fun keep(event: Map<String, Any>) {
        val live = sink
        if (live != null) {
            live.success(event)
        } else {
            if (backlog.size >= BACKLOG) backlog.removeFirst()
            backlog.addLast(event)
        }
    }

    private fun send(event: Map<String, Any>) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            sink?.success(event)
        } else {
            main.post { sink?.success(event) }
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setLinger" -> {
                val args = call.arguments as? Map<*, *>
                lingerWanted = args?.get("wanted") == true
                lingerCap = (args?.get("capMs") as? Number)?.toLong() ?: 0L
                if (!lingerWanted) HoldService.release()
                result.success(null)
            }
            "setHold" -> {
                setHold(call.arguments as? Map<*, *>)
                result.success(null)
            }
            "release" -> {
                HoldService.release()
                result.success(null)
            }
            "state" -> result.success(state())
            else -> result.notImplemented()
        }
    }

    private fun setHold(args: Map<*, *>?) {
        val reason = args?.get("reason") as? String
        if (reason == null) {
            holdWant = null
            // In the background a running hold drops to the linger.
            if (!inFront()) HoldService.dropHold()
            return
        }
        val capMs = (args["capMs"] as? Number)?.toLong() ?: 0L
        val want = Want(
            reason,
            args["title"] as? String ?: "",
            args["text"] as? String ?: "",
            args["stop"] as? String ?: "",
            args["channel"] as? String ?: "",
            SystemClock.elapsedRealtime() + capMs,
        )
        holdWant = want
        val context = activity ?: return
        // No permission check: Android 13+ runs a foreground service without the notification
        // permission and lists it in the Task Manager instead of the drawer.
        // Dart heard of the send or the share after the app left the screen: inside Android's
        // 5 s window the start works, after it the refusal is reported.
        if (!inFront() && capMs > 0L) startHold(context.applicationContext, want, capMs)
    }

    private fun startHold(context: Context, want: Want, leftMs: Long) {
        if (!HoldService.hold(context, want.args(leftMs))) holdEvent("refused", want.reason, "error")
    }

    private fun state(): Map<String, String> {
        val (link, kind, network) = snapshot()
        return mapOf("link" to link, "kind" to kind, "network" to network, "hold" to HoldService.mode.wire)
    }

    // --- network ---

    private fun watch(context: Context) {
        if (watching) return
        val manager = context.getSystemService(ConnectivityManager::class.java) ?: return
        // Seed from the current default network; the callback then keeps it.
        manager.activeNetwork?.let { network ->
            current = network
            currentKind = kindOf(manager.getNetworkCapabilities(network))
        }
        val (link, kind, id) = snapshot()
        sentLink = link
        sentKind = kind
        sentNetwork = id
        val callback = object : ConnectivityManager.NetworkCallback() {
            // Synchronous ConnectivityManager calls are not allowed in these callbacks; each
            // carries what it needs. They are queued while the app is frozen and arrive in a burst.
            override fun onAvailable(network: Network) {
                main.post {
                    if (network != current) {
                        current = network
                        currentKind = "unknown"
                        blocked = false
                    }
                    // From API 26 onCapabilitiesChanged always follows at once and gives the kind.
                    if (Build.VERSION.SDK_INT < 26) update()
                }
            }

            override fun onCapabilitiesChanged(network: Network, caps: NetworkCapabilities) {
                val kind = kindOf(caps)
                main.post {
                    if (network == current) {
                        currentKind = kind
                        update()
                    }
                }
            }

            // API 29+: Android 15+ blocks the app's network about 5 s after it leaves the screen.
            override fun onBlockedStatusChanged(network: Network, isBlocked: Boolean) {
                main.post {
                    if (network == current) {
                        blocked = isBlocked
                        update()
                    }
                }
            }

            override fun onLost(network: Network) {
                main.post {
                    if (network == current) {
                        current = null
                        currentKind = "unknown"
                        blocked = false
                        update()
                    }
                }
            }
        }
        try {
            manager.registerDefaultNetworkCallback(callback)
            watching = true
        } catch (e: RuntimeException) {
            // Too many callbacks for the app: state() keeps the seed, Dart still recovers on return.
            Log.w(TAG, "network callback refused: ${e.javaClass.simpleName}")
        }
    }

    private fun snapshot(): Triple<String, String, String> {
        val network = current ?: return Triple("lost", "unknown", "")
        val link = if (blocked) "blocked" else "up"
        return Triple(link, currentKind, network.networkHandle.toString())
    }

    /** Sends a link event when link, kind or network id changed. */
    private fun update() {
        val (link, kind, network) = snapshot()
        if (link == sentLink && kind == sentKind && network == sentNetwork) return
        sentLink = link
        sentKind = kind
        sentNetwork = network
        send(mapOf("event" to "link", "state" to link, "kind" to kind, "network" to network))
    }

    private fun kindOf(caps: NetworkCapabilities?): String = when {
        caps == null -> "unknown"
        caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> "vpn"
        caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
        caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
        caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
        else -> "other"
    }
}
