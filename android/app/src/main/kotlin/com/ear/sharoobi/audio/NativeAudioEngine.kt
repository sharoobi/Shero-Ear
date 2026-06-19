package com.ear.sharoobi.audio

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothClass
import android.bluetooth.BluetoothDevice
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioFocusRequest
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.media.audiofx.AcousticEchoCanceler
import android.media.audiofx.AutomaticGainControl
import android.media.audiofx.Equalizer
import android.media.audiofx.LoudnessEnhancer
import android.media.audiofx.NoiseSuppressor
import android.os.Build
import androidx.core.content.ContextCompat
import kotlin.concurrent.thread
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow

object NativeAudioEngine {
    private var focusRequest: AudioFocusRequest? = null

    private var audioRecord: AudioRecord? = null
    private var audioTrack: AudioTrack? = null
    private var loopbackThread: Thread? = null
    @Volatile private var loopbackRunning = false

    private var acousticEchoCanceler: AcousticEchoCanceler? = null
    private var noiseSuppressor: NoiseSuppressor? = null
    private var automaticGainControl: AutomaticGainControl? = null
    private var equalizer: Equalizer? = null
    private var loudnessEnhancer: LoudnessEnhancer? = null

    private var currentMasterGainDb: Double = 0.0
    private var currentVoiceFocusEnabled: Boolean = true
    private var currentQuickProfileKey: String = "speech_boost"
    private var currentEqBandGains: List<Double> = listOf(0.0, 2.0, 4.0, 3.0, 1.0)
    private var lastEngineStatus = "Idle"

    fun start(context: Context, arguments: Map<String, Any?> = emptyMap()) {
        val audioManager = context.getSystemService(AudioManager::class.java)
        audioManager.mode = AudioManager.MODE_IN_COMMUNICATION
        requestFocus(audioManager)

        val connectionMode = arguments["connectionMode"] as? String ?: "local_wifi"
        val latencyProfile = arguments["latencyProfile"] as? String ?: "adaptive"
        val enableNoiseReduction = arguments["enableNoiseReduction"] as? Boolean ?: true
        val hearingEnhancement = arguments["hearingEnhancement"] as? Map<*, *>

        currentMasterGainDb =
            (hearingEnhancement?.get("masterGainDb") as? Number)?.toDouble() ?: 0.0
        currentVoiceFocusEnabled =
            hearingEnhancement?.get("voiceFocusEnabled") as? Boolean ?: true
        currentQuickProfileKey =
            hearingEnhancement?.get("quickProfileKey") as? String ?: "speech_boost"
        currentEqBandGains =
            (hearingEnhancement?.get("eqBandGains") as? List<*>)
                ?.mapNotNull { (it as? Number)?.toDouble() }
                ?.takeIf { it.isNotEmpty() }
                ?: listOf(0.0, 2.0, 4.0, 3.0, 1.0)

        stopLoopback()
        if (connectionMode == "bluetooth_assist") {
            startLoopback(latencyProfile, enableNoiseReduction)
        } else {
            lastEngineStatus = "Communication mode armed without local loopback"
        }
    }

    fun stop(context: Context) {
        val audioManager = context.getSystemService(AudioManager::class.java)
        stopLoopback()
        clearRoute(audioManager)
        abandonFocus(audioManager)
        audioManager.mode = AudioManager.MODE_NORMAL
        lastEngineStatus = "Stopped"
    }

    fun setRoute(context: Context, routeKey: String): String {
        val audioManager = context.getSystemService(AudioManager::class.java)
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val targetDevice = resolveDevice(audioManager, routeKey)
            if (targetDevice != null && audioManager.setCommunicationDevice(targetDevice)) {
                routeKey
            } else {
                fallbackRoute(audioManager, routeKey)
            }
        } else {
            fallbackRoute(audioManager, routeKey)
        }
    }

    fun updateHearingEnhancement(
        masterGainDb: Double,
        voiceFocusEnabled: Boolean,
        quickProfileKey: String,
        eqBandGains: List<Double>,
    ) {
        currentMasterGainDb = masterGainDb
        currentVoiceFocusEnabled = voiceFocusEnabled
        currentQuickProfileKey = quickProfileKey
        currentEqBandGains = if (eqBandGains.isEmpty()) currentEqBandGains else eqBandGains
        applyPlaybackEffects()
        lastEngineStatus =
            "Enhancement active: gain ${masterGainDb.toInt()} dB, preset $quickProfileKey"
    }

    fun engineStatus(): String = lastEngineStatus

    fun getAvailableRouteKeys(context: Context): List<String> {
        return getRouteDevices(context).map { it["routeKey"].toString() }.distinct()
    }

    fun getRouteDevices(context: Context): List<Map<String, Any>> {
        val audioManager = context.getSystemService(AudioManager::class.java)
        val devices = mutableListOf<Map<String, Any>>()
        val seen = mutableSetOf<String>()

        for (device in audioManager.getDevices(AudioManager.GET_DEVICES_OUTPUTS)) {
            val routeKey = routeKeyForType(device.type) ?: continue
            val id = "${routeKey}_${device.id}"
            if (!seen.add(id)) continue
            devices += mapOf(
                "id" to id,
                "routeKey" to routeKey,
                "name" to friendlyName(device),
                "typeLabel" to typeLabel(device.type),
                "isAvailable" to true,
            )
        }

        if (devices.none { it["routeKey"] == "phone_earpiece" }) {
            devices += mapOf(
                "id" to "fallback_earpiece",
                "routeKey" to "phone_earpiece",
                "name" to "Phone earpiece",
                "typeLabel" to "Built-in",
                "isAvailable" to true,
            )
        }
        if (devices.none { it["routeKey"] == "phone_speaker" }) {
            devices += mapOf(
                "id" to "fallback_speaker",
                "routeKey" to "phone_speaker",
                "name" to "Phone speaker",
                "typeLabel" to "Built-in",
                "isAvailable" to true,
            )
        }

        return devices
    }

    fun getBondedBluetoothDevices(context: Context): List<Map<String, Any>> {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.BLUETOOTH_CONNECT,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            return emptyList()
        }

        val adapter = BluetoothAdapter.getDefaultAdapter() ?: return emptyList()
        return try {
            adapter.bondedDevices
                .sortedBy { device -> device.name ?: device.address }
                .map { device ->
                    mapOf(
                        "id" to device.address,
                        "name" to (device.name ?: "Bluetooth device"),
                        "address" to device.address,
                        "typeLabel" to bluetoothTypeLabel(device),
                        "isConnected" to isBluetoothConnected(device),
                        "supportsAudio" to supportsAudio(device),
                    )
                }
        } catch (_: SecurityException) {
            emptyList()
        }
    }

    private fun startLoopback(latencyProfile: String, enableNoiseReduction: Boolean) {
        val sampleRate = when (latencyProfile) {
            "ultra_low" -> 16000
            "resilient" -> 24000
            else -> 16000
        }
        val minInputBuffer = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        )
        val minOutputBuffer = AudioTrack.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_OUT_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        )
        if (minInputBuffer <= 0 || minOutputBuffer <= 0) {
            lastEngineStatus = "Loopback unavailable on this device"
            return
        }

        val inputBufferSize = max(minInputBuffer * 2, sampleRate / 5)
        val outputBufferSize = max(minOutputBuffer * 2, sampleRate / 5)

        val record = AudioRecord(
            MediaRecorder.AudioSource.VOICE_COMMUNICATION,
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            inputBufferSize,
        )
        if (record.state != AudioRecord.STATE_INITIALIZED) {
            lastEngineStatus = "AudioRecord initialization failed"
            record.release()
            return
        }

        val track = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            AudioTrack.Builder()
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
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
                .setBufferSizeInBytes(outputBufferSize)
                .build()
        } else {
            @Suppress("DEPRECATION")
            AudioTrack(
                AudioManager.STREAM_VOICE_CALL,
                sampleRate,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                outputBufferSize,
                AudioTrack.MODE_STREAM,
            )
        }
        if (track.state != AudioTrack.STATE_INITIALIZED) {
            record.release()
            track.release()
            lastEngineStatus = "AudioTrack initialization failed"
            return
        }

        audioRecord = record
        audioTrack = track

        acousticEchoCanceler = AcousticEchoCanceler.create(record.audioSessionId)?.apply {
            enabled = currentVoiceFocusEnabled
        }
        noiseSuppressor = NoiseSuppressor.create(record.audioSessionId)?.apply {
            enabled = enableNoiseReduction
        }
        automaticGainControl = AutomaticGainControl.create(record.audioSessionId)?.apply {
            enabled = true
        }

        try {
            track.play()
            record.startRecording()
        } catch (_: Throwable) {
            stopLoopback()
            lastEngineStatus = "Loopback start failed"
            return
        }

        applyPlaybackEffects()

        loopbackRunning = true
        loopbackThread = thread(
            start = true,
            isDaemon = true,
            name = "shero-ear-loopback",
        ) {
            val buffer = ShortArray(inputBufferSize / 2)
            while (loopbackRunning) {
                val read = record.read(buffer, 0, buffer.size)
                if (read <= 0) {
                    continue
                }

                applySoftwareGain(buffer, read)
                track.write(buffer, 0, read)
            }
        }

        lastEngineStatus = "Low-latency loopback active at ${sampleRate} Hz"
    }

    private fun stopLoopback() {
        loopbackRunning = false
        loopbackThread?.join(200)
        loopbackThread = null

        try {
            audioRecord?.stop()
        } catch (_: Throwable) {
        }
        try {
            audioTrack?.pause()
            audioTrack?.flush()
            audioTrack?.stop()
        } catch (_: Throwable) {
        }

        acousticEchoCanceler?.release()
        acousticEchoCanceler = null
        noiseSuppressor?.release()
        noiseSuppressor = null
        automaticGainControl?.release()
        automaticGainControl = null
        equalizer?.release()
        equalizer = null
        loudnessEnhancer?.release()
        loudnessEnhancer = null

        audioRecord?.release()
        audioRecord = null
        audioTrack?.release()
        audioTrack = null
    }

    private fun applySoftwareGain(buffer: ShortArray, read: Int) {
        val gainMultiplier = 10.0.pow(currentMasterGainDb / 20.0).toFloat()
        for (i in 0 until read) {
            val sample = buffer[i] * gainMultiplier
            val clipped = min(Short.MAX_VALUE.toFloat(), max(Short.MIN_VALUE.toFloat(), sample))
            buffer[i] = clipped.toInt().toShort()
        }
    }

    private fun applyPlaybackEffects() {
        val track = audioTrack ?: return
        try {
            if (loudnessEnhancer == null) {
                loudnessEnhancer = LoudnessEnhancer(track.audioSessionId)
            }
            loudnessEnhancer?.enabled = true
            loudnessEnhancer?.setTargetGain((currentMasterGainDb * 100).toInt())
        } catch (_: Throwable) {
        }

        try {
            if (equalizer == null) {
                equalizer = Equalizer(0, track.audioSessionId)
            }
            equalizer?.enabled = true
            val bandCount = equalizer?.numberOfBands?.toInt() ?: 0
            val levelRange = equalizer?.bandLevelRange
            if (bandCount > 0 && levelRange != null) {
                val minLevel = levelRange[0].toInt()
                val maxLevel = levelRange[1].toInt()
                for (band in 0 until bandCount) {
                    val sourceIndex = when (bandCount) {
                        1 -> 2
                        2 -> if (band == 0) 1 else 3
                        3 -> band + 1
                        4 -> band
                        else -> band.coerceIn(0, currentEqBandGains.lastIndex)
                    }
                    val gainDb = currentEqBandGains[sourceIndex.coerceIn(0, currentEqBandGains.lastIndex)]
                    val level = (gainDb * 100).toInt().coerceIn(minLevel, maxLevel)
                    equalizer?.setBandLevel(band.toShort(), level.toShort())
                }
            }
        } catch (_: Throwable) {
        }
    }

    private fun requestFocus(audioManager: AudioManager) {
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()

        focusRequest = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE)
            .setAudioAttributes(attributes)
            .setAcceptsDelayedFocusGain(false)
            .setOnAudioFocusChangeListener { }
            .build()

        audioManager.requestAudioFocus(focusRequest!!)
    }

    private fun abandonFocus(audioManager: AudioManager) {
        focusRequest?.let { audioManager.abandonAudioFocusRequest(it) }
        focusRequest = null
    }

    private fun resolveDevice(
        audioManager: AudioManager,
        routeKey: String,
    ): AudioDeviceInfo? {
        val preferredTypes = when (routeKey) {
            "bluetooth_headset" -> listOf(
                AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
                AudioDeviceInfo.TYPE_BLE_HEADSET,
            )
            "wired_headset" -> listOf(
                AudioDeviceInfo.TYPE_WIRED_HEADSET,
                AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
                AudioDeviceInfo.TYPE_USB_HEADSET,
                AudioDeviceInfo.TYPE_USB_DEVICE,
                AudioDeviceInfo.TYPE_USB_ACCESSORY,
            )
            "phone_earpiece" -> listOf(AudioDeviceInfo.TYPE_BUILTIN_EARPIECE)
            else -> listOf(AudioDeviceInfo.TYPE_BUILTIN_SPEAKER)
        }

        return audioManager.availableCommunicationDevices.firstOrNull { device ->
            preferredTypes.contains(device.type)
        }
    }

    private fun routeKeyForType(type: Int): String? {
        return when (type) {
            AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
            AudioDeviceInfo.TYPE_BLE_HEADSET -> "bluetooth_headset"
            AudioDeviceInfo.TYPE_WIRED_HEADSET,
            AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
            AudioDeviceInfo.TYPE_USB_HEADSET,
            AudioDeviceInfo.TYPE_USB_DEVICE,
            AudioDeviceInfo.TYPE_USB_ACCESSORY -> "wired_headset"
            AudioDeviceInfo.TYPE_BUILTIN_EARPIECE -> "phone_earpiece"
            AudioDeviceInfo.TYPE_BUILTIN_SPEAKER -> "phone_speaker"
            else -> null
        }
    }

    private fun friendlyName(device: AudioDeviceInfo): String {
        val product = device.productName?.toString()?.trim().orEmpty()
        if (product.isNotBlank()) return product
        return when (routeKeyForType(device.type)) {
            "bluetooth_headset" -> "Bluetooth headset"
            "wired_headset" -> "Wired headset"
            "phone_earpiece" -> "Phone earpiece"
            else -> "Phone speaker"
        }
    }

    private fun typeLabel(type: Int): String {
        return when (routeKeyForType(type)) {
            "bluetooth_headset" -> "Bluetooth"
            "wired_headset" -> "Wired"
            else -> "Built-in"
        }
    }

    private fun bluetoothTypeLabel(device: BluetoothDevice): String {
        val majorClass = device.bluetoothClass?.majorDeviceClass
        return when (majorClass) {
            BluetoothClass.Device.Major.AUDIO_VIDEO -> "Audio / Speaker"
            BluetoothClass.Device.Major.PHONE -> "Phone / Mobile"
            BluetoothClass.Device.Major.COMPUTER -> "Computer"
            BluetoothClass.Device.Major.WEARABLE -> "Wearable"
            else -> "Bluetooth"
        }
    }

    private fun isBluetoothConnected(device: BluetoothDevice): Boolean {
        return try {
            val method = BluetoothDevice::class.java.getMethod("isConnected")
            method.invoke(device) as? Boolean ?: false
        } catch (_: Throwable) {
            false
        }
    }

    private fun supportsAudio(device: BluetoothDevice): Boolean {
        val uuids = device.uuids?.map { it.uuid.toString().lowercase() }.orEmpty()
        if (uuids.any { uuid ->
                uuid.startsWith("00001108") ||
                    uuid.startsWith("0000110b") ||
                    uuid.startsWith("0000111e") ||
                    uuid.startsWith("00001112") ||
                    uuid.startsWith("0000111f")
            }
        ) {
            return true
        }

        return device.bluetoothClass?.majorDeviceClass ==
            BluetoothClass.Device.Major.AUDIO_VIDEO
    }

    @Suppress("DEPRECATION")
    private fun fallbackRoute(audioManager: AudioManager, routeKey: String): String {
        return when (routeKey) {
            "bluetooth_headset" -> {
                audioManager.startBluetoothSco()
                audioManager.isBluetoothScoOn = true
                "bluetooth_headset"
            }
            "wired_headset", "phone_earpiece" -> {
                audioManager.isSpeakerphoneOn = false
                "phone_earpiece"
            }
            else -> {
                audioManager.isSpeakerphoneOn = true
                "phone_speaker"
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun clearRoute(audioManager: AudioManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            audioManager.clearCommunicationDevice()
        } else {
            audioManager.stopBluetoothSco()
            audioManager.isBluetoothScoOn = false
            audioManager.isSpeakerphoneOn = false
        }
    }
}
