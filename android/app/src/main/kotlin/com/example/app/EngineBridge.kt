package com.example.app

/**
 * Android lifecycle adapter. Flutter uses this bridge only to create/destroy
 * the native handle; high-frequency ticks go directly through Dart FFI.
 */
class EngineBridge {
    @Volatile
    var nativeHandle: Long = 0L
        private set

    init {
        System.loadLibrary("engine")
    }

    @Synchronized
    fun init(): Long {
        if (nativeHandle == 0L) {
            nativeHandle = nativeCreate()
            check(nativeHandle != 0L) { "Native engine allocation failed" }
        }
        return nativeHandle
    }

    @Synchronized
    fun destroy() {
        val handle = nativeHandle
        nativeHandle = 0L
        if (handle != 0L) nativeDestroy(handle)
    }

    private external fun nativeCreate(): Long
    private external fun nativeDestroy(handle: Long)
}
