package com.ear.sharoobi.audio

import io.flutter.plugin.common.EventChannel

object NativeSessionRegistry {
    private var eventSink: EventChannel.EventSink? = null

    var snapshot: NativeSessionSnapshot = NativeSessionSnapshot()
        private set

    fun attachSink(sink: EventChannel.EventSink?) {
        eventSink = sink
        sink?.success(snapshot.toMap())
    }

    fun initialize(): NativeSessionSnapshot {
        snapshot = snapshot.copy(
            serviceInitialized = true,
            statusMessage = "Native service scaffold ready",
            diagnostics = snapshot.diagnostics + mapOf(
                "engine" to "Android native bridge ready",
                "transport" to "Scaffold only",
            ),
        )
        emit()
        return snapshot
    }

    fun updateSnapshot(newSnapshot: NativeSessionSnapshot): NativeSessionSnapshot {
        snapshot = newSnapshot
        emit()
        return snapshot
    }

    private fun emit() {
        eventSink?.success(snapshot.toMap())
    }
}
