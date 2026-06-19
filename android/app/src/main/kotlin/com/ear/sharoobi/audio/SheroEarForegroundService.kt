package com.ear.sharoobi.audio

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import com.ear.sharoobi.R

class SheroEarForegroundService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> handleStart(intent)
            ACTION_STOP -> handleStop()
            ACTION_SWAP_ROLE -> handleSwapRole(intent)
            ACTION_SET_ROUTE -> handleSetRoute(intent)
            ACTION_SET_HEARING_ENHANCEMENT -> handleSetHearingEnhancement(intent)
        }
        return START_STICKY
    }

    private fun handleStart(intent: Intent) {
        ensureChannel()
        val sessionName = intent.getStringExtra(EXTRA_SESSION_NAME).orEmpty()
        val role = intent.getStringExtra(EXTRA_ROLE) ?: "receiver"
        val mode = intent.getStringExtra(EXTRA_CONNECTION_MODE) ?: "local_wifi"
        val requestedRoute = intent.getStringExtra(EXTRA_AUDIO_ROUTE) ?: "phone_speaker"
        val latency = humanize(intent.getStringExtra(EXTRA_LATENCY_LABEL) ?: "adaptive")
        val masterGainDb = intent.getDoubleExtra(EXTRA_MASTER_GAIN_DB, 0.0)
        val voiceFocusEnabled = intent.getBooleanExtra(EXTRA_VOICE_FOCUS_ENABLED, true)
        val quickProfileKey = intent.getStringExtra(EXTRA_QUICK_PROFILE_KEY) ?: "speech_boost"
        val eqBandSummary = intent.getStringExtra(EXTRA_EQ_BAND_SUMMARY) ?: "0,2,4,3,1"

        NativeAudioEngine.start(
            this,
            mapOf(
                "connectionMode" to mode,
                "latencyProfile" to (intent.getStringExtra(EXTRA_LATENCY_LABEL) ?: "adaptive"),
                "enableNoiseReduction" to true,
                "hearingEnhancement" to mapOf(
                    "masterGainDb" to masterGainDb,
                    "voiceFocusEnabled" to voiceFocusEnabled,
                    "quickProfileKey" to quickProfileKey,
                    "eqBandGains" to eqBandSummary.split(",")
                        .mapNotNull { token -> token.toDoubleOrNull() },
                ),
            ),
        )
        val resolvedRoute = NativeAudioEngine.setRoute(this, requestedRoute)
        val availableRoutes = NativeAudioEngine.getAvailableRouteKeys(this)
            .joinToString(", ") { humanize(it) }

        startForeground(
            NOTIFICATION_ID,
            buildNotification(sessionName, role, resolvedRoute),
        )

        NativeSessionRegistry.updateSnapshot(
            NativeSessionRegistry.snapshot.copy(
                serviceRunning = true,
                serviceInitialized = true,
                role = role,
                connectionMode = mode,
                audioRoute = resolvedRoute,
                latencyLabel = latency,
                masterGainDb = masterGainDb,
                voiceFocusEnabled = voiceFocusEnabled,
                quickProfileKey = quickProfileKey,
                eqBandSummary = eqBandSummary,
                statusMessage = "Foreground audio scaffold running",
                diagnostics = mapOf(
                    "engine" to "Foreground service active with communication mode",
                    "audio_runtime" to NativeAudioEngine.engineStatus(),
                    "transport" to "Awaiting WebRTC integration",
                    "route" to humanize(resolvedRoute),
                    "gain" to "${masterGainDb.toInt()} dB",
                    "voice_focus" to if (voiceFocusEnabled) "Enabled" else "Disabled",
                    "preset" to humanize(quickProfileKey),
                    "eq" to eqBandSummary,
                    "available_routes" to availableRoutes,
                    "session" to if (sessionName.isBlank()) "Unnamed" else sessionName,
                ),
            ),
        )
    }

    private fun handleStop() {
        NativeAudioEngine.stop(this)
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
        NativeSessionRegistry.updateSnapshot(
            NativeSessionRegistry.snapshot.copy(
                serviceRunning = false,
                statusMessage = "Service stopped",
                diagnostics = NativeSessionRegistry.snapshot.diagnostics + mapOf(
                    "engine" to "Foreground service stopped",
                    "transport" to "Disconnected",
                ),
            ),
        )
    }

    private fun handleSwapRole(intent: Intent) {
        val role = intent.getStringExtra(EXTRA_ROLE) ?: "receiver"
        NativeSessionRegistry.updateSnapshot(
            NativeSessionRegistry.snapshot.copy(
                role = role,
                statusMessage = "Role switched to ${humanize(role)}",
            ),
        )
        notificationManager.notify(
            NOTIFICATION_ID,
            buildNotification(
                NativeSessionRegistry.snapshot.diagnostics["session"].orEmpty(),
                role,
                NativeSessionRegistry.snapshot.audioRoute,
            ),
        )
    }

    private fun handleSetRoute(intent: Intent) {
        val requestedRoute = intent.getStringExtra(EXTRA_AUDIO_ROUTE) ?: "phone_speaker"
        val resolvedRoute = NativeAudioEngine.setRoute(this, requestedRoute)
        NativeSessionRegistry.updateSnapshot(
            NativeSessionRegistry.snapshot.copy(
                audioRoute = resolvedRoute,
                statusMessage = "Audio route updated",
                diagnostics = NativeSessionRegistry.snapshot.diagnostics + mapOf(
                    "route" to humanize(resolvedRoute),
                    "audio_runtime" to NativeAudioEngine.engineStatus(),
                ),
            ),
        )
        notificationManager.notify(
            NOTIFICATION_ID,
            buildNotification(
                NativeSessionRegistry.snapshot.diagnostics["session"].orEmpty(),
                NativeSessionRegistry.snapshot.role,
                resolvedRoute,
            ),
        )
    }

    private fun handleSetHearingEnhancement(intent: Intent) {
        val masterGainDb = intent.getDoubleExtra(EXTRA_MASTER_GAIN_DB, NativeSessionRegistry.snapshot.masterGainDb)
        val voiceFocusEnabled = intent.getBooleanExtra(EXTRA_VOICE_FOCUS_ENABLED, NativeSessionRegistry.snapshot.voiceFocusEnabled)
        val quickProfileKey = intent.getStringExtra(EXTRA_QUICK_PROFILE_KEY) ?: NativeSessionRegistry.snapshot.quickProfileKey
        val eqBandSummary = intent.getStringExtra(EXTRA_EQ_BAND_SUMMARY) ?: NativeSessionRegistry.snapshot.eqBandSummary

        NativeAudioEngine.updateHearingEnhancement(
            masterGainDb = masterGainDb,
            voiceFocusEnabled = voiceFocusEnabled,
            quickProfileKey = quickProfileKey,
            eqBandGains = eqBandSummary.split(",")
                .mapNotNull { token -> token.toDoubleOrNull() },
        )
        NativeSessionRegistry.updateSnapshot(
            NativeSessionRegistry.snapshot.copy(
                masterGainDb = masterGainDb,
                voiceFocusEnabled = voiceFocusEnabled,
                quickProfileKey = quickProfileKey,
                eqBandSummary = eqBandSummary,
                statusMessage = "Hearing enhancement updated",
                diagnostics = NativeSessionRegistry.snapshot.diagnostics + mapOf(
                    "gain" to "${masterGainDb.toInt()} dB",
                    "voice_focus" to if (voiceFocusEnabled) "Enabled" else "Disabled",
                    "preset" to humanize(quickProfileKey),
                    "eq" to eqBandSummary,
                    "audio_runtime" to NativeAudioEngine.engineStatus(),
                ),
            ),
        )
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Shero Ear Live Audio",
            NotificationManager.IMPORTANCE_LOW,
        )
        notificationManager.createNotificationChannel(channel)
    }

    private fun buildNotification(
        sessionName: String,
        role: String,
        route: String,
    ): Notification {
        val contentTitle = if (sessionName.isBlank()) "Shero Ear session" else sessionName
        val contentText = "Role: ${humanize(role)} | Route: ${humanize(route)}"
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(contentTitle)
            .setContentText(contentText)
            .setOngoing(true)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    private val notificationManager: NotificationManager
        get() = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private fun humanize(value: String): String {
        return value
            .replace('_', ' ')
            .split(' ')
            .filter { it.isNotBlank() }
            .joinToString(" ") { token ->
                token.replaceFirstChar { first ->
                    if (first.isLowerCase()) first.titlecase() else first.toString()
                }
            }
    }

    companion object {
        private const val CHANNEL_ID = "shero_ear_audio"
        private const val NOTIFICATION_ID = 4401

        private const val EXTRA_SESSION_NAME = "session_name"
        private const val EXTRA_ROLE = "role"
        private const val EXTRA_CONNECTION_MODE = "connection_mode"
        private const val EXTRA_AUDIO_ROUTE = "audio_route"
        private const val EXTRA_LATENCY_LABEL = "latency_label"
        private const val EXTRA_MASTER_GAIN_DB = "master_gain_db"
        private const val EXTRA_VOICE_FOCUS_ENABLED = "voice_focus_enabled"
        private const val EXTRA_QUICK_PROFILE_KEY = "quick_profile_key"
        private const val EXTRA_EQ_BAND_SUMMARY = "eq_band_summary"

        const val ACTION_START = "com.ear.sharoobi.audio.START"
        const val ACTION_STOP = "com.ear.sharoobi.audio.STOP"
        const val ACTION_SWAP_ROLE = "com.ear.sharoobi.audio.SWAP_ROLE"
        const val ACTION_SET_ROUTE = "com.ear.sharoobi.audio.SET_ROUTE"
        const val ACTION_SET_HEARING_ENHANCEMENT = "com.ear.sharoobi.audio.SET_HEARING_ENHANCEMENT"

        fun buildStartIntent(
            context: Context,
            arguments: Map<String, Any?>,
        ): Intent {
            return Intent(context, SheroEarForegroundService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_SESSION_NAME, arguments["sessionName"] as? String)
                putExtra(EXTRA_ROLE, arguments["role"] as? String)
                putExtra(EXTRA_CONNECTION_MODE, arguments["connectionMode"] as? String)
                putExtra(EXTRA_AUDIO_ROUTE, arguments["audioRoute"] as? String)
                putExtra(EXTRA_LATENCY_LABEL, arguments["latencyProfile"] as? String ?: "adaptive")
                val hearingEnhancement = arguments["hearingEnhancement"] as? Map<*, *>
                putExtra(EXTRA_MASTER_GAIN_DB, (hearingEnhancement?.get("masterGainDb") as? Number)?.toDouble() ?: 0.0)
                putExtra(EXTRA_VOICE_FOCUS_ENABLED, hearingEnhancement?.get("voiceFocusEnabled") as? Boolean ?: true)
                putExtra(EXTRA_QUICK_PROFILE_KEY, hearingEnhancement?.get("quickProfileKey") as? String ?: "speech_boost")
                val eqBands = (hearingEnhancement?.get("eqBandGains") as? List<*>)?.joinToString(",") ?: "0,2,4,3,1"
                putExtra(EXTRA_EQ_BAND_SUMMARY, eqBands)
            }
        }

        fun buildStopIntent(context: Context): Intent {
            return Intent(context, SheroEarForegroundService::class.java).apply {
                action = ACTION_STOP
            }
        }

        fun buildSwapRoleIntent(context: Context, role: String): Intent {
            return Intent(context, SheroEarForegroundService::class.java).apply {
                action = ACTION_SWAP_ROLE
                putExtra(EXTRA_ROLE, role)
            }
        }

        fun buildSetRouteIntent(context: Context, route: String): Intent {
            return Intent(context, SheroEarForegroundService::class.java).apply {
                action = ACTION_SET_ROUTE
                putExtra(EXTRA_AUDIO_ROUTE, route)
            }
        }

        fun buildSetHearingEnhancementIntent(
            context: Context,
            masterGainDb: Double,
            voiceFocusEnabled: Boolean,
            quickProfileKey: String,
            eqBandSummary: String,
        ): Intent {
            return Intent(context, SheroEarForegroundService::class.java).apply {
                action = ACTION_SET_HEARING_ENHANCEMENT
                putExtra(EXTRA_MASTER_GAIN_DB, masterGainDb)
                putExtra(EXTRA_VOICE_FOCUS_ENABLED, voiceFocusEnabled)
                putExtra(EXTRA_QUICK_PROFILE_KEY, quickProfileKey)
                putExtra(EXTRA_EQ_BAND_SUMMARY, eqBandSummary)
            }
        }
    }
}
