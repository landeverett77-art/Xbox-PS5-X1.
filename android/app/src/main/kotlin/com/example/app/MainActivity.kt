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
                    "getPspadConfig" -> {
                        val prefs = getSharedPreferences("pspad_local_config", MODE_PRIVATE)
                        result.success(
                            mapOf(
                                "deadzone" to prefs.getInt("deadzone", 12),
                                "invert_ly" to prefs.getInt("invert_ly", 1)
                            )
                        )
                    }
                    "savePspadConfig" -> {
                        val deadzone = call.argument<Int>("deadzone")
                        val invertLy = call.argument<Int>("invert_ly")
                        if (deadzone == null || deadzone !in 0..64 ||
                            invertLy == null || invertLy !in 0..1
                        ) {
                            result.error(
                                "INVALID_PSPAD_CONFIG",
                                "deadzone must be 0..64 and invert_ly must be 0 or 1",
                                null
                            )
                        } else {
                            val saved = getSharedPreferences(
                                "pspad_local_config",
                                MODE_PRIVATE
                            ).edit()
                                .putInt("deadzone", deadzone)
                                .putInt("invert_ly", invertLy)
                                .commit()
                            if (saved) result.success(null)
                            else result.error(
                                "PSPAD_CONFIG_SAVE_FAILED",
                                "Android could not persist PSPad settings",
                                null
                            )
                        }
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
