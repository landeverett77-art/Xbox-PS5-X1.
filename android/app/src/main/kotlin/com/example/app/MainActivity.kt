package com.example.app

import android.content.Intent
import android.net.Uri
import android.view.InputDevice
import android.view.KeyEvent
import android.view.MotionEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink
import io.flutter.plugin.common.EventChannel.StreamHandler

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.app/engine_platform"
    private val engineBridge = EngineBridge()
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

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val source = event.source
        val isController =
            source and InputDevice.SOURCE_GAMEPAD == InputDevice.SOURCE_GAMEPAD ||
            source and InputDevice.SOURCE_JOYSTICK == InputDevice.SOURCE_JOYSTICK
        if (isController && event.action == KeyEvent.ACTION_DOWN) {
            controllerEventSink?.success(
                mapOf(
                    "type" to "button",
                    "deviceId" to event.deviceId,
                    "deviceName" to event.device?.name.orEmpty(),
                    "keyCode" to event.keyCode,
                    "keyName" to KeyEvent.keyCodeToString(event.keyCode),
                    "pressed" to true,
                    "repeat" to event.repeatCount
                )
            )
        }
        return super.dispatchKeyEvent(event)
    }

    override fun dispatchGenericMotionEvent(event: MotionEvent): Boolean {
        val source = event.source
        val isController =
            source and InputDevice.SOURCE_JOYSTICK == InputDevice.SOURCE_JOYSTICK ||
            source and InputDevice.SOURCE_GAMEPAD == InputDevice.SOURCE_GAMEPAD
        if (isController && event.action == MotionEvent.ACTION_MOVE) {
            val device = event.device
            controllerEventSink?.success(
                mapOf(
                    "type" to "axes",
                    "deviceId" to event.deviceId,
                    "deviceName" to device?.name.orEmpty(),
                    "x" to event.getAxisValue(MotionEvent.AXIS_X),
                    "y" to event.getAxisValue(MotionEvent.AXIS_Y),
                    "z" to event.getAxisValue(MotionEvent.AXIS_Z),
                    "rz" to event.getAxisValue(MotionEvent.AXIS_RZ),
                    "hatX" to event.getAxisValue(MotionEvent.AXIS_HAT_X),
                    "hatY" to event.getAxisValue(MotionEvent.AXIS_HAT_Y),
                    "leftTrigger" to event.getAxisValue(MotionEvent.AXIS_LTRIGGER),
                    "rightTrigger" to event.getAxisValue(MotionEvent.AXIS_RTRIGGER)
                )
            )
        }
        return super.dispatchGenericMotionEvent(event)
    }

    override fun onDestroy() {
        controllerEventSink = null
        engineBridge.destroy()
        super.onDestroy()
    }
}
