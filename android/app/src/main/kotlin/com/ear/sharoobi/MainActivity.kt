package com.ear.sharoobi

import com.ear.sharoobi.platform.SheroEarEventStreamHandler
import com.ear.sharoobi.platform.SheroEarMethodHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "shero_ear/platform",
        ).setMethodCallHandler(SheroEarMethodHandler(this))

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "shero_ear/events",
        ).setStreamHandler(SheroEarEventStreamHandler())
    }
}
