package com.example.app

import android.view.KeyEvent
import android.view.MotionEvent
import kotlin.math.abs
import kotlin.math.roundToInt

/**
 * Android-side PSPad input adapter.
 *
 * Produces a platform-neutral Xbox-360-style logical state. It does not create
 * a USB gadget, Bluetooth HID peripheral, or PSP kernel-driver connection.
 */
internal class PspadControllerMapper(
    deadzonePercent: Int = 12,
    invertLeftY: Boolean = true
) {
    private var deadzone = deadzonePercent.coerceIn(0, 64) / 100f
    private var invertLy = invertLeftY
    private var buttons = 0

    @Synchronized
    fun updateConfig(deadzonePercent: Int, invertLeftY: Boolean) {
        deadzone = deadzonePercent.coerceIn(0, 64) / 100f
        invertLy = invertLeftY
    }

    @Synchronized
    fun onKeyEvent(event: KeyEvent): Map<String, Any>? {
        val mask = buttonMask(event.keyCode) ?: return null
        when (event.action) {
            KeyEvent.ACTION_DOWN -> buttons = buttons or mask
            KeyEvent.ACTION_UP -> buttons = buttons and mask.inv()
            else -> return null
        }
        return state(
            leftX = 0f, leftY = 0f, rightX = 0f, rightY = 0f,
            leftTrigger = 0f, rightTrigger = 0f,
            eventType = "button",
            deviceId = event.deviceId,
            deviceName = event.device?.name.orEmpty(),
            keyCode = event.keyCode,
            pressed = event.action == KeyEvent.ACTION_DOWN
        )
    }

    @Synchronized
    fun onMotionEvent(event: MotionEvent): Map<String, Any>? {
        if (event.action != MotionEvent.ACTION_MOVE) return null
        val device = event.device
        val ranges = device?.motionRanges.orEmpty()
        fun axis(primary: Int, fallback: Int? = null): Float {
            val supported = ranges.any { it.axis == primary }
            val selected = if (supported || fallback == null) primary else fallback
            return event.getAxisValue(selected).coerceIn(-1f, 1f)
        }
        return state(
            leftX = axis(MotionEvent.AXIS_X),
            leftY = axis(MotionEvent.AXIS_Y),
            rightX = axis(MotionEvent.AXIS_Z, MotionEvent.AXIS_RX),
            rightY = axis(MotionEvent.AXIS_RZ, MotionEvent.AXIS_RY),
            leftTrigger = trigger(event, MotionEvent.AXIS_LTRIGGER, MotionEvent.AXIS_BRAKE),
            rightTrigger = trigger(event, MotionEvent.AXIS_RTRIGGER, MotionEvent.AXIS_GAS),
            eventType = "axes",
            deviceId = event.deviceId,
            deviceName = device?.name.orEmpty()
        )
    }

    private fun trigger(event: MotionEvent, primary: Int, fallback: Int): Float {
        val ranges = event.device?.motionRanges.orEmpty()
        val axis = if (ranges.any { it.axis == primary }) primary else fallback
        return event.getAxisValue(axis).coerceIn(0f, 1f)
    }

    private fun state(
        leftX: Float,
        leftY: Float,
        rightX: Float,
        rightY: Float,
        leftTrigger: Float,
        rightTrigger: Float,
        eventType: String,
        deviceId: Int,
        deviceName: String,
        keyCode: Int? = null,
        pressed: Boolean? = null
    ): Map<String, Any> {
        val y = if (invertLy) -leftY else leftY
        val lx = normalizeAxis(leftX)
        val ly = normalizeAxis(y)
        val rx = normalizeAxis(rightX)
        val ry = normalizeAxis(rightY)
        val lt = (leftTrigger * 255f).roundToInt()
        val rt = (rightTrigger * 255f).roundToInt()
        val payload = mutableMapOf<String, Any>(
            "type" to eventType,
            "deviceId" to deviceId,
            "deviceName" to deviceName,
            "buttons" to buttons,
            "leftTrigger" to lt,
            "rightTrigger" to rt,
            "leftX" to lx,
            "leftY" to ly,
            "rightX" to rx,
            "rightY" to ry
        )
        if (keyCode != null) payload["keyCode"] = keyCode
        if (pressed != null) payload["pressed"] = pressed
        return payload
    }

    private fun normalizeAxis(value: Float): Int {
        val bounded = value.coerceIn(-1f, 1f)
        if (abs(bounded) <= deadzone) return 0
        val adjusted = if (bounded > 0f) {
            (bounded - deadzone) / (1f - deadzone)
        } else {
            (bounded + deadzone) / (1f - deadzone)
        }
        return (adjusted * 32767f).roundToInt().coerceIn(-32768, 32767)
    }

    private fun buttonMask(keyCode: Int): Int? = when (keyCode) {
        KeyEvent.KEYCODE_DPAD_UP -> 0x0001
        KeyEvent.KEYCODE_DPAD_DOWN -> 0x0002
        KeyEvent.KEYCODE_DPAD_LEFT -> 0x0004
        KeyEvent.KEYCODE_DPAD_RIGHT -> 0x0008
        KeyEvent.KEYCODE_BUTTON_START -> 0x0010
        KeyEvent.KEYCODE_BUTTON_SELECT, KeyEvent.KEYCODE_BACK -> 0x0020
        KeyEvent.KEYCODE_BUTTON_THUMBL -> 0x0040
        KeyEvent.KEYCODE_BUTTON_THUMBR -> 0x0080
        KeyEvent.KEYCODE_BUTTON_L1 -> 0x0100
        KeyEvent.KEYCODE_BUTTON_R1 -> 0x0200
        KeyEvent.KEYCODE_BUTTON_MODE -> 0x0400
        KeyEvent.KEYCODE_BUTTON_A -> 0x1000
        KeyEvent.KEYCODE_BUTTON_B -> 0x2000
        KeyEvent.KEYCODE_BUTTON_X -> 0x4000
        KeyEvent.KEYCODE_BUTTON_Y -> 0x8000
        else -> null
    }
}
