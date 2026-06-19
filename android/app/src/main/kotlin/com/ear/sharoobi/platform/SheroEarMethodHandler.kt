package com.ear.sharoobi.platform

import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.os.Build
import com.ear.sharoobi.audio.NativeAudioEngine
import com.ear.sharoobi.audio.NativeSessionRegistry
import com.ear.sharoobi.audio.SheroEarForegroundService
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class SheroEarMethodHandler(
    private val context: Context,
) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> {
                result.success(NativeSessionRegistry.initialize().toMap())
            }
            "startSession" -> {
                val arguments = call.arguments<Map<String, Any?>>() ?: emptyMap()
                val intent = SheroEarForegroundService.buildStartIntent(context, arguments)
                startForegroundServiceCompat(intent)
                result.success(NativeSessionRegistry.snapshot.toMap())
            }
            "stopSession" -> {
                context.startService(SheroEarForegroundService.buildStopIntent(context))
                result.success(NativeSessionRegistry.snapshot.toMap())
            }
            "swapRole" -> {
                val role = call.argument<String>("role") ?: "receiver"
                context.startService(SheroEarForegroundService.buildSwapRoleIntent(context, role))
                result.success(NativeSessionRegistry.snapshot.toMap())
            }
            "setAudioRoute" -> {
                val route = call.argument<String>("audioRoute") ?: "phone_speaker"
                context.startService(SheroEarForegroundService.buildSetRouteIntent(context, route))
                result.success(NativeSessionRegistry.snapshot.toMap())
            }
            "setHearingEnhancement" -> {
                val masterGainDb = call.argument<Number>("masterGainDb")?.toDouble() ?: 0.0
                val voiceFocusEnabled = call.argument<Boolean>("voiceFocusEnabled") ?: true
                val quickProfileKey = call.argument<String>("quickProfileKey") ?: "speech_boost"
                val eqBandSummary = (call.argument<List<Number>>("eqBandGains") ?: emptyList())
                    .joinToString(",") { it.toDouble().toString() }
                context.startService(
                    SheroEarForegroundService.buildSetHearingEnhancementIntent(
                        context = context,
                        masterGainDb = masterGainDb,
                        voiceFocusEnabled = voiceFocusEnabled,
                        quickProfileKey = quickProfileKey,
                        eqBandSummary = eqBandSummary,
                    ),
                )
                result.success(NativeSessionRegistry.snapshot.toMap())
            }
            "getSnapshot" -> {
                result.success(NativeSessionRegistry.snapshot.toMap())
            }
            "getAvailableRoutes" -> {
                result.success(NativeAudioEngine.getAvailableRouteKeys(context))
            }
            "getRouteDevices" -> {
                result.success(NativeAudioEngine.getRouteDevices(context))
            }
            "getBluetoothDevices" -> {
                result.success(NativeAudioEngine.getBondedBluetoothDevices(context))
            }
            "openBluetoothSettings" -> {
                val intent = Intent(Settings.ACTION_BLUETOOTH_SETTINGS).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                context.startActivity(intent)
                result.success(null)
            }
            "getAndroidSdkInt" -> {
                result.success(Build.VERSION.SDK_INT)
            }
            else -> result.notImplemented()
        }
    }

    private fun startForegroundServiceCompat(intent: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(intent)
        } else {
            context.startService(intent)
        }
    }
}
