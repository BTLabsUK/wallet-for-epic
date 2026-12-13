// SPDX-License-Identifier: Apache-2.0
package uk.btlabs.btwallet

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** The channel's methods: the first payment's sound, the shorter one of later ones, the sent one. */
private val ASSETS = mapOf(
    "play" to "assets/sounds/payment_received.wav",
    "playLater" to "assets/sounds/payment_later.wav",
    "playSent" to "assets/sounds/payment_sent.wav",
)
private const val RATE = 44100

/** The WAV header tool/payment_sound.py writes; 16-bit mono samples follow it. */
private const val HEADER_BYTES = 44

/**
 * The payment sounds (lib/src/ui/first_payment/moment_feedback.dart). It plays only
 * while the phone rings (not on vibrate or silent), at the notification volume, and takes no
 * audio focus, so music goes on under it. Needs no permission.
 */
object MomentSound {
    private val main = Handler(Looper.getMainLooper())

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "epic_wallet/moment_sound").setMethodCallHandler { call, result ->
            val asset = ASSETS[call.method] ?: return@setMethodCallHandler result.notImplemented()
            val audio = context.getSystemService(AudioManager::class.java)
            if (audio?.ringerMode != AudioManager.RINGER_MODE_NORMAL) {
                return@setMethodCallHandler result.success(null)
            }
            try {
                play(context, asset)
                result.success(null)
            } catch (e: Exception) {
                result.error(e.javaClass.simpleName, null, null)
            }
        }
    }

    /** Reads the asset (57 KB at most) and hands it to the mixer in one piece. */
    private fun play(context: Context, asset: String) {
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        val wav = context.assets.open(key).use { it.readBytes() }
        val bytes = wav.size - HEADER_BYTES
        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setSampleRate(RATE)
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(bytes)
            .build()
        try {
            track.write(wav, HEADER_BYTES, bytes)
            track.play()
        } catch (e: Exception) {
            track.release()
            throw e
        }
        // Well after the sound's end, so a slow output (Bluetooth) is not cut off.
        main.postDelayed({ track.release() }, 2000)
    }
}
