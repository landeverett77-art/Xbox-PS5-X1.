package com.example.app

import android.content.Intent
import android.net.Uri
import android.view.InputDevice
import android.view.KeyEvent
import android.view.MotionEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink
import io.flutter.plugin.common.EventChannel.StreamHandler
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.app/engine_platform"
    private val engineBridge = EngineBridge()
    private val pspadMapper = PspadControllerMapper()
    private var controllerEventSink: EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.app/pspad_controller_events"
        ).setStreamHandler(object : StreamHandler {
            override fun onListen(arguments: Any?, events: EventSink?) {
                controllerEventSink = events
            }

            override fun onCancel(arguments: Any?) {
                controllerEventSink = null
            }
        })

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
                        val deadzone = prefs.getInt("deadzone", 12)
                        val invertLy = prefs.getInt("invert_ly", 1)
                        pspadMapper.updateConfig(deadzone, invertLy == 1)
                        result.success(
                            mapOf("deadzone" to deadzone, "invert_ly" to invertLy)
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
                            if (saved) {
                                pspadMapper.updateConfig(deadzone, invertLy == 1)
                                result.success(null)
                            } else {
                                result.error(
                                    "PSPAD_CONFIG_SAVE_FAILED",
                                    "Android could not persist PSPad settings",
                                    null
                                )
                            }
                        }
                    }
                    "listPspadControllers" -> {
                        val controllers = InputDevice.getDeviceIds()
                            .map { id -> InputDevice.getDevice(id) }
                            .filterNotNull()
                            .filter { device ->
                                val source = device.sources
                                source and InputDevice.SOURCE_GAMEPAD ==
                                    InputDevice.SOURCE_GAMEPAD ||
                                    source and InputDevice.SOURCE_JOYSTICK ==
                                    InputDevice.SOURCE_JOYSTICK
                            }
                            .map { device ->
                                mapOf(
                                    "deviceId" to device.id,
                                    "name" to device.name,
                                    "vendorId" to device.vendorId,
                                    "productId" to device.productId,
                                    "sources" to device.sources
                                )
                            }
                        result.success(controllers)
                    }
                    "launchPsBox" -> {
                        try {
                            val launchIntent = Intent().setClassName(
                                "com.rafaelngp.psbox",
                                "com.rafaelngp.psbox.LauncherActivity"
                            )
                            startActivity(launchIntent)
                            result.success(null)
                        } catch (_: android.content.ActivityNotFoundException) {
                            result.error(
                                "PSBOX_NOT_INSTALLED",
                                "Install the official PSBox Android app first",
                                null
                            )
                        } catch (error: Exception) {
                            result.error("PSBOX_LAUNCH_FAILED", error.message, null)
                        }
                    }
                    "openPsBoxRelease" -> {
                        try {
                            val releaseIntent = Intent(
                                Intent.ACTION_VIEW,
                                Uri.parse(
                                    "https://github.com/RafaelNGP/psbox-cloud-gaming/releases/latest"
                                )
                            )
                            startActivity(releaseIntent)
                            result.success(null)
                        } catch (error: Exception) {
                            result.error("PSBOX_RELEASE_UNAVAILABLE", error.message, null)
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

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val source = event.source
        val isController =
            source and InputDevice.SOURCE_GAMEPAD == InputDevice.SOURCE_GAMEPAD ||
                source and InputDevice.SOURCE_JOYSTICK == InputDevice.SOURCE_JOYSTICK
        if (isController &&
            (event.action == KeyEvent.ACTION_DOWN || event.action == KeyEvent.ACTION_UP)
        ) {
            pspadMapper.onKeyEvent(event)?.let { controllerEventSink?.success(it) }
        }
        return super.dispatchKeyEvent(event)
    }

    override fun dispatchGenericMotionEvent(event: MotionEvent): Boolean {
        val source = event.source
        val isController =
            source and InputDevice.SOURCE_JOYSTICK == InputDevice.SOURCE_JOYSTICK ||
                source and InputDevice.SOURCE_GAMEPAD == InputDevice.SOURCE_GAMEPAD
        if (isController && event.action == MotionEvent.ACTION_MOVE) {
            pspadMapper.onMotionEvent(event)?.let { controllerEventSink?.success(it) }
        }
        return super.dispatchGenericMotionEvent(event)
    }

    override fun onDestroy() {
        controllerEventSink = null
        engineBridge.destroy()
        super.onDestroy()
    }
}
