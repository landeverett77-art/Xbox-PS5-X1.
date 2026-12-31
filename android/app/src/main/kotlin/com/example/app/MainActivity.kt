package com.example.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.app/engine_platform"
    private val engineBridge = EngineBridge()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initEngine" -> {
                        try {
                            result.success(engineBridge.init())
                        } catch (error: Exception) {
                            result.error("ENGINE_INIT_FAILED", error.message, null)
                        }
                    }
                    "destroyEngine" -> {
                        engineBridge.destroy()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        engineBridge.destroy()
        super.onDestroy()
    }
}
