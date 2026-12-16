package com.example.studysprint

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import kotlin.concurrent.thread
import kotlin.math.PI
import kotlin.math.sin
import kotlin.random.Random

/**
 * Lightweight offline ambient study soundscape synthesizer for Android APK.
 * Plays soothing Lofi Chords, Soft Rain, Forest Wind, Binaural 40Hz, or White Noise.
 */
object FocusAudioEngine {
    @Volatile
    private var playing = false
    @Volatile
    private var volume = 0.6f
    private var audioThread: Thread? = null

    fun setVolume(v: Float) {
        volume = v.coerceIn(0.05f, 1.0f)
    }

    fun start(track: String, initialVolume: Float = 0.6f) {
        stop()
        if (track.isBlank() || track == "No Music") return
        volume = initialVolume.coerceIn(0.05f, 1.0f)
        playing = true

        audioThread = thread(start = true, isDaemon = true, name = "FocusAudioThread") {
            val sampleRate = 22050
            val bufSamples = 2048
            val minBuf = AudioTrack.getMinBufferSize(
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
            ).coerceAtLeast(bufSamples * 2)

            val trackOut = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build(),
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(sampleRate)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build(),
                )
                .setTransferMode(AudioTrack.MODE_STREAM)
                .setBufferSizeInBytes(minBuf)
                .build()

            val pcm = ShortArray(bufSamples)
            var t = 0L
            var lpState = 0.0
            var lpState2 = 0.0
            val rng = Random(42)

            try {
                trackOut.play()
                while (playing) {
                    val vol = volume.toDouble()
                    for (i in 0 until bufSamples) {
                        val sec = t.toDouble() / sampleRate
                        val rawSample = when (track) {
                            "Soft Rain" -> {
                                val white = rng.nextDouble(-1.0, 1.0)
                                lpState = lpState * 0.86 + white * 0.14
                                lpState2 = lpState2 * 0.72 + lpState * 0.28
                                lpState2 * 1.45
                            }
                            "Forest Wind" -> {
                                val white = rng.nextDouble(-1.0, 1.0)
                                lpState = lpState * 0.94 + white * 0.06
                                val breeze = 0.55 + 0.45 * sin(2.0 * PI * 0.14 * sec)
                                lpState * breeze * 1.65
                            }
                            "White Noise" -> {
                                val white = rng.nextDouble(-1.0, 1.0)
                                lpState = lpState * 0.65 + white * 0.35
                                lpState * 0.95
                            }
                            "Deep Focus 40Hz" -> {
                                val left = sin(2.0 * PI * 180.0 * sec)
                                val right = sin(2.0 * PI * 220.0 * sec)
                                val sub = sin(2.0 * PI * 90.0 * sec)
                                (left * 0.4 + right * 0.4 + sub * 0.2) * 0.35
                            }
                            else -> { // Lofi Chords (warm gentle progression)
                                val chordIdx = ((sec / 4.0).toInt()) % 4
                                val freqs = when (chordIdx) {
                                    0 -> doubleArrayOf(174.61, 220.00, 261.63, 329.63) // Fmaj7
                                    1 -> doubleArrayOf(196.00, 246.94, 293.66, 329.63) // G6
                                    2 -> doubleArrayOf(164.81, 196.00, 246.94, 293.66) // Em7
                                    else -> doubleArrayOf(220.00, 261.63, 329.63, 392.00) // Am7
                                }
                                var sum = 0.0
                                for (f in freqs) {
                                    sum += sin(2.0 * PI * f * sec)
                                }
                                val pulse = 0.75 + 0.25 * sin(2.0 * PI * 0.25 * sec)
                                (sum / 4.0) * pulse * 0.32
                            }
                        }
                        val scaled = (rawSample * vol * 16000.0).toInt().coerceIn(-32767, 32767)
                        pcm[i] = scaled.toShort()
                        t++
                    }
                    trackOut.write(pcm, 0, bufSamples)
                }
            } catch (_: Throwable) {
            } finally {
                try {
                    trackOut.stop()
                    trackOut.release()
                } catch (_: Throwable) {
                }
            }
        }
    }

    fun stop() {
        playing = false
        audioThread?.interrupt()
        audioThread = null
    }
}
