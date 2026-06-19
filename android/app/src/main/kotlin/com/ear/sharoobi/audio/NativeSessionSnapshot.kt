package com.ear.sharoobi.audio

data class NativeSessionSnapshot(
    val serviceRunning: Boolean = false,
    val serviceInitialized: Boolean = false,
    val role: String = "receiver",
    val connectionMode: String = "local_wifi",
    val audioRoute: String = "phone_speaker",
    val latencyLabel: String = "Adaptive",
    val statusMessage: String = "Service idle",
    val masterGainDb: Double = 0.0,
    val voiceFocusEnabled: Boolean = true,
    val quickProfileKey: String = "speech_boost",
    val eqBandSummary: String = "0,2,4,3,1",
    val diagnostics: Map<String, String> = mapOf(
        "engine" to "Not initialized",
        "transport" to "Not connected",
        "route" to "Phone speaker",
        "session" to "Waiting",
    ),
) {
    fun toMap(): Map<String, Any> {
        return mapOf(
            "serviceRunning" to serviceRunning,
            "serviceInitialized" to serviceInitialized,
            "role" to role,
            "connectionMode" to connectionMode,
            "audioRoute" to audioRoute,
            "latencyLabel" to latencyLabel,
            "statusMessage" to statusMessage,
            "masterGainDb" to masterGainDb,
            "voiceFocusEnabled" to voiceFocusEnabled,
            "quickProfileKey" to quickProfileKey,
            "eqBandSummary" to eqBandSummary,
            "diagnostics" to diagnostics,
        )
    }
}
