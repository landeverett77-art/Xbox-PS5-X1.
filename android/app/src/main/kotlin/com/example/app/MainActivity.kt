package com.example.app

import android.content.Intent
import android.net.Uri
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
                    "openPlayStationSignIn" -> {
                        try {
                            val signInIntent = Intent(
                                Intent.ACTION_VIEW,
                                Uri.parse("https://id.sonyentertainmentnetwork.com/id/management_ca/")
                            )
                            startActivity(signInIntent)
                            result.success(null)
                        } catch (error: Exception) {
                            result.error("PLAYSTATION_SIGN_IN_UNAVAILABLE", error.message, null)
                        }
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
