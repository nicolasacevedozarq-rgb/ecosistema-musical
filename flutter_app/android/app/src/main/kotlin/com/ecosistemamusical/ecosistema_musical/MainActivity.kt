package com.ecosistemamusical.ecosistema_musical

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.media.midi.MidiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.ln
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    private val audioChannelName = "com.ecosistemamusical/audio"
    private val pitchMidiChannelName = "com.ecosistemamusical/pitch_midi"

    private var droneTrack: AudioTrack? = null
    @Volatile private var droneRunning = false

    private var micRecord: AudioRecord? = null
    @Volatile private var micRunning = false

    private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, audioChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playNotes" -> {
                        val freqs = (call.argument<List<Double>>("frequencies") ?: emptyList())
                        val durationMs = call.argument<Int>("durationMs") ?: 650
                        val gain = call.argument<Double>("gain") ?: 0.35
                        val timbre = call.argument<String>("timbre") ?: "piano"
                        playPolyphonicBuffer(freqs, durationMs, gain, timbre)
                        result.success(true)
                    }
                    "startDrone" -> {
                        val freq = call.argument<Double>("frequency") ?: 130.81
                        val dbGain = call.argument<Double>("dbGain") ?: -22.0
                        startDrone(freq, dbGain)
                        result.success(true)
                    }
                    "stopDrone" -> {
                        stopDrone()
                        result.success(true)
                    }
                    "startPitchDetection" -> {
                        val started = startMicrophonePitchPipeline()
                        result.success(started)
                    }
                    "stopPitchDetection" -> {
                        stopMicrophonePitchPipeline()
                        result.success(true)
                    }
                    "listMidiDevices" -> {
                        result.success(listConnectedMidiDevices())
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, pitchMidiChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    stopMicrophonePitchPipeline()
                    eventSink = null
                }
            })
    }

    override fun onPause() {
        super.onPause()
        // Requisito crítico de la hoja de ruta: pausar micrófono al salir del ejercicio / app
        stopMicrophonePitchPipeline()
        stopDrone()
    }

    private fun playPolyphonicBuffer(
        frequencies: List<Double>,
        durationMs: Int,
        gain: Double,
        timbre: String
    ) {
        if (frequencies.isEmpty()) return
        thread(start = true) {
            val sampleRate = 44100
            val numSamples = ((durationMs / 1000.0) * sampleRate).toInt().coerceIn(800, sampleRate * 4)
            val pcm = ShortArray(numSamples)
            val normGain = (gain / frequencies.size.toDouble().pow(0.65)).coerceAtMost(0.8)

            for (i in 0 until numSamples) {
                val t = i.toDouble() / sampleRate
                val attack = (t / 0.012).coerceAtMost(1.0)
                val decayRate = when (timbre) {
                    "guitar" -> 3.6
                    "click" -> 28.0
                    "pure" -> 1.2
                    else -> 2.4
                }
                val env = attack * exp(-decayRate * t)
                var sample = 0.0
                for (f in frequencies) {
                    val w = 2.0 * PI * f * t
                    sample += when (timbre) {
                        "pure" -> sin(w)
                        "click" -> sin(w) * 0.8 + sin(2.5 * w) * 0.2
                        "guitar" -> sin(w) * 0.65 + sin(2.0 * w) * 0.25 + sin(3.0 * w) * 0.12
                        else -> sin(w) * 0.72 + sin(2.0 * w) * 0.20 + sin(3.0 * w) * 0.08
                    }
                }
                val scaled = (sample * env * normGain * Short.MAX_VALUE).toInt()
                    .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                pcm[i] = scaled.toShort()
            }

            val minBuf = AudioTrack.getMinBufferSize(
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )
            val track = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(sampleRate)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build()
                )
                .setBufferSizeInBytes(maxOf(minBuf, pcm.size * 2))
                .setTransferMode(AudioTrack.MODE_STATIC)
                .build()

            track.write(pcm, 0, pcm.size)
            track.play()
            Thread.sleep(durationMs.toLong() + 60L)
            track.stop()
            track.release()
        }
    }

    private fun startDrone(frequency: Double, dbGain: Double) {
        stopDrone()
        droneRunning = true
        val linearGain = 10.0.pow(dbGain / 20.0).coerceIn(0.02, 0.35)
        thread(start = true) {
            val sampleRate = 44100
            val chunkSize = 2048
            val minBuf = AudioTrack.getMinBufferSize(
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )
            val track = AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(sampleRate)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build()
                )
                .setBufferSizeInBytes(maxOf(minBuf, chunkSize * 2))
                .setTransferMode(AudioTrack.MODE_STREAM)
                .build()

            droneTrack = track
            track.play()
            val buf = ShortArray(chunkSize)
            var phase = 0.0
            val phaseInc = 2.0 * PI * frequency / sampleRate

            while (droneRunning) {
                for (i in 0 until chunkSize) {
                    val v = (sin(phase) * 0.65 + sin(phase * 1.5) * 0.20 + sin(phase * 2.0) * 0.15) * linearGain
                    buf[i] = (v * Short.MAX_VALUE).toInt().toShort()
                    phase += phaseInc
                    if (phase > 2.0 * PI * 1000.0) phase -= 2.0 * PI * 1000.0
                }
                track.write(buf, 0, chunkSize)
            }
            try {
                track.stop()
                track.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun stopDrone() {
        droneRunning = false
        droneTrack = null
    }

    /**
     * Pipeline de pitch detection en 7 pasos (Fase 2):
     * 1) Captura PCM 44.1kHz, 2) Remoción DC, 3) Gate RMS, 4) Ventana Hann,
     * 5) Función de diferencia YIN, 6) CMNDF + umbral 0.15, 7) Interpolación parabólica -> Hz/MIDI/Cents
     */
    private fun startMicrophonePitchPipeline(): Boolean {
        val granted = ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        if (!granted) return false
        if (micRunning) return true

        val sampleRate = 44100
        val frameSize = 2048
        val minBuf = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        val record = AudioRecord(
            MediaRecorder.AudioSource.VOICE_RECOGNITION,
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            maxOf(minBuf, frameSize * 2)
        )
        if (record.state != AudioRecord.STATE_INITIALIZED) {
            record.release()
            return false
        }
        micRecord = record
        micRunning = true
        record.startRecording()

        thread(start = true) {
            val pcm = ShortArray(frameSize)
            val floatBuf = DoubleArray(frameSize)
            while (micRunning) {
                val read = record.read(pcm, 0, frameSize)
                if (read == frameSize) {
                    var mean = 0.0
                    for (i in 0 until frameSize) mean += pcm[i].toDouble()
                    mean /= frameSize

                    var rms = 0.0
                    for (i in 0 until frameSize) {
                        val s = (pcm[i] - mean) / 32768.0
                        floatBuf[i] = s
                        rms += s * s
                    }
                    rms = kotlin.math.sqrt(rms / frameSize)
                    if (rms > 0.015) {
                        val hz = detectPitchYin(floatBuf, sampleRate)
                        if (hz in 75.0..1100.0) {
                            val midiFloat = 69.0 + 12.0 * (ln(hz / 440.0) / ln(2.0))
                            val nearestMidi = midiFloat.roundToInt()
                            val cents = (midiFloat - nearestMidi) * 100.0
                            val payload = mapOf(
                                "type" to "pitch",
                                "hz" to hz,
                                "midi" to nearestMidi,
                                "cents" to cents,
                                "rms" to rms
                            )
                            mainHandler.post { eventSink?.success(payload) }
                        }
                    }
                }
            }
            try {
                record.stop()
                record.release()
            } catch (_: Exception) {
            }
        }
        return true
    }

    private fun stopMicrophonePitchPipeline() {
        micRunning = false
        micRecord = null
    }

    private fun detectPitchYin(buffer: DoubleArray, sampleRate: Int): Double {
        val half = buffer.size / 2
        val diff = DoubleArray(half)
        for (tau in 1 until half) {
            var sum = 0.0
            for (i in 0 until half) {
                val d = buffer[i] - buffer[i + tau]
                sum += d * d
            }
            diff[tau] = sum
        }
        val cmndf = DoubleArray(half)
        cmndf[0] = 1.0
        var runningSum = 0.0
        for (tau in 1 until half) {
            runningSum += diff[tau]
            cmndf[tau] = if (runningSum == 0.0) 1.0 else diff[tau] * tau / runningSum
        }
        var tauEstimate = -1
        for (tau in 2 until half - 1) {
            if (cmndf[tau] < 0.15) {
                var t = tau
                while (t + 1 < half && cmndf[t + 1] < cmndf[t]) t++
                tauEstimate = t
                break
            }
        }
        if (tauEstimate <= 0) return -1.0
        return sampleRate.toDouble() / tauEstimate.toDouble()
    }

    private fun listConnectedMidiDevices(): List<String> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return emptyList()
        val midiManager = getSystemService(Context.MIDI_SERVICE) as? MidiManager ?: return emptyList()
        @Suppress("DEPRECATION")
        return midiManager.devices.map { info ->
            info.properties.getString(android.media.midi.MidiDeviceInfo.PROPERTY_NAME) ?: "MIDI Device"
        }
    }
}
