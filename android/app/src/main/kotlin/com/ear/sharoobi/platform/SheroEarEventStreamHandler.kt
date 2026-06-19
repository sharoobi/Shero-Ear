package com.ear.sharoobi.platform

import com.ear.sharoobi.audio.NativeSessionRegistry
import io.flutter.plugin.common.EventChannel

class SheroEarEventStreamHandler : EventChannel.StreamHandler {
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        NativeSessionRegistry.attachSink(events)
    }

    override fun onCancel(arguments: Any?) {
        NativeSessionRegistry.attachSink(null)
    }
}
